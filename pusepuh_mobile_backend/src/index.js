require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { PrismaClient } = require('@prisma/client');
const verifyToken = require('./middleware/auth');

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Pastikan folder uploads ada & bisa diakses secara statis
const uploadDir = path.join(__dirname, '../uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });
app.use('/uploads', express.static(uploadDir));

// Konfigurasi Multer untuk File Storage & Camera upload
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const uniqueName = Date.now() + '-' + Math.round(Math.random() * 1e9) + path.extname(file.originalname);
    cb(null, uniqueName);
  },
});
const upload = multer({ storage });

// Helper format post agar seragam untuk Flutter
function formatPost(post, currentUserId = null) {
  return {
    id: post.id,
    title: post.title,
    caption: post.caption,
    mediaType: post.mediaType,
    imageUrl: post.mediaUrl || '',
    hasImage: Boolean(post.mediaUrl && post.mediaUrl.isNotEmpty !== false && post.mediaUrl.length > 0),
    locationLat: post.locationLat,
    locationLng: post.locationLng,
    locationName: post.locationName,
    createdAt: post.createdAt,
    userName: post.user?.username || 'User',
    userId: post.userId,
    threadId: post.threadId,
    threadName: post.thread?.name || 'p/umum',
    boardType: post.thread?.boardType || 'Gallery',
    upvotes: post.upvotes ? post.upvotes.length : 0,
    isUpvoted: currentUserId && post.upvotes ? post.upvotes.some((u) => u.userId === currentUserId) : false,
    isReposted: currentUserId && post.reposts ? post.reposts.some((r) => r.userId === currentUserId) : false,
    replies: post.comments ? post.comments.length : 0,
    comments: post.comments || [],
  };
}

// ==========================================
// 1. AUTHENTICATION (REGISTER & LOGIN)
// ==========================================
app.post('/api/auth/register', async (req, res) => {
  try {
    const { email, username, password, topics } = req.body;
    if (!email || !username || !password) {
      return res.status(400).json({ message: 'Email, username, dan password wajib diisi!' });
    }

    const existing = await prisma.user.findFirst({
      where: { OR: [{ email }, { username }] },
    });
    if (existing) {
      return res.status(409).json({ message: 'Email atau username sudah terdaftar!' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = await prisma.user.create({
      data: {
        email: email.trim(),
        username: username.trim().toLowerCase(),
        password: hashedPassword,
        topics: topics || [],
      },
    });

    const token = jwt.sign({ id: user.id, username: user.username }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.status(201).json({
      message: 'Registrasi berhasil!',
      token,
      user: { id: user.id, username: user.username, email: user.email, topics: user.topics, bio: user.bio, portfolioLink: user.portfolioLink },
    });
  } catch (err) {
    res.status(500).json({ message: 'Gagal registrasi', error: err.message });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { userInput, password } = req.body;
    const user = await prisma.user.findFirst({
      where: { OR: [{ username: userInput }, { email: userInput }] },
    });

    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ message: 'Username/Email atau password salah!' });
    }

    const token = jwt.sign({ id: user.id, username: user.username }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.json({
      message: 'Login berhasil!',
      token,
      user: { id: user.id, username: user.username, email: user.email, topics: user.topics, bio: user.bio, portfolioLink: user.portfolioLink },
    });
  } catch (err) {
    res.status(500).json({ message: 'Gagal login', error: err.message });
  }
});

// ==========================================
// 2. UPLOAD FILE / CAMERA
// ==========================================
app.post('/api/upload', verifyToken, upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ message: 'Tidak ada file yang diunggah!' });
  }
  const fileUrl = `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`;
  res.json({ url: fileUrl });
});

// ==========================================
// 3. THREADS & FOLLOW
// ==========================================
app.get('/api/threads', async (req, res) => {
  try {
    const userId = req.query.userId ? parseInt(req.query.userId) : null;
    const threads = await prisma.thread.findMany({
      include: {
        creator: { select: { id: true, username: true } },
        followers: true,
        _count: { select: { posts: true } },
      },
      orderBy: { createdAt: 'desc' },
    });

    const formatted = threads.map((t) => ({
      id: t.id,
      threadName: t.name,
      boardType: t.boardType,
      threadDescription: t.description,
      threadCreator: t.creator.username,
      isFollowed: userId ? t.followers.some((f) => f.userId === userId) : false,
      followersCount: t.followers.length,
      postsCount: t._count.posts,
    }));

    res.json(formatted);
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengambil threads', error: err.message });
  }
});

app.post('/api/threads', verifyToken, async (req, res) => {
  try {
    const { name, boardType, description } = req.body;
    if (!name || !description) {
      return res.status(400).json({ message: 'Nama thread dan deskripsi wajib diisi!' });
    }
    const cleanName = name.startsWith('p/') ? name.toLowerCase() : `p/${name.toLowerCase()}`;

    const thread = await prisma.thread.create({
      data: {
        name: cleanName,
        boardType: boardType || 'Gallery',
        description,
        creatorId: req.user.id,
        followers: { create: { userId: req.user.id } }, // Otomatis follow thread buatan sendiri
      },
      include: { creator: { select: { username: true } } },
    });

    res.status(201).json({
      id: thread.id,
      threadName: thread.name,
      boardType: thread.boardType,
      threadDescription: thread.description,
      threadCreator: thread.creator.username,
      isFollowed: true,
    });
  } catch (err) {
    res.status(500).json({ message: 'Gagal membuat thread (nama mungkin sudah dipakai)', error: err.message });
  }
});

app.post('/api/threads/:id/follow', verifyToken, async (req, res) => {
  try {
    const threadId = parseInt(req.params.id);
    const existing = await prisma.threadFollow.findUnique({
      where: { userId_threadId: { userId: req.user.id, threadId } },
    });

    if (existing) {
      await prisma.threadFollow.delete({ where: { id: existing.id } });
      return res.json({ isFollowed: false });
    } else {
      await prisma.threadFollow.create({ data: { userId: req.user.id, threadId } });
      return res.json({ isFollowed: true });
    }
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengubah status follow', error: err.message });
  }
});

// ==========================================
// 4. POSTS (FEED, CREATE, UPVOTE, REPOST)
// ==========================================
app.get('/api/posts', async (req, res) => {
  try {
    const userId = req.query.userId ? parseInt(req.query.userId) : null;
    const threadId = req.query.threadId ? parseInt(req.query.threadId) : undefined;

    const posts = await prisma.post.findMany({
      where: threadId ? { threadId } : undefined,
      include: {
        user: { select: { id: true, username: true } },
        thread: { select: { id: true, name: true, boardType: true } },
        upvotes: true,
        reposts: true,
        comments: {
          include: {
            user: { select: { username: true } },
            replies: { include: { user: { select: { username: true } } } },
          },
          orderBy: { likes: 'desc' },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    res.json(posts.map((p) => formatPost(p, userId)));
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengambil postingan', error: err.message });
  }
});

app.post('/api/posts', verifyToken, async (req, res) => {
  try {
    const { title, caption, mediaType, mediaUrl, threadId, locationLat, locationLng, locationName } = req.body;
    if (!title || !caption || !threadId) {
      return res.status(400).json({ message: 'Judul, caption, dan thread wajib diisi!' });
    }

    const post = await prisma.post.create({
      data: {
        title,
        caption,
        mediaType: mediaType || 'Teks',
        mediaUrl: mediaUrl || '',
        locationLat: locationLat ? parseFloat(locationLat) : null,
        locationLng: locationLng ? parseFloat(locationLng) : null,
        locationName: locationName || null,
        userId: req.user.id,
        threadId: parseInt(threadId),
      },
      include: {
        user: { select: { id: true, username: true } },
        thread: { select: { id: true, name: true, boardType: true } },
        upvotes: true,
        reposts: true,
        comments: true,
      },
    });

    res.status(201).json(formatPost(post, req.user.id));
  } catch (err) {
    res.status(500).json({ message: 'Gagal membuat postingan', error: err.message });
  }
});

app.post('/api/posts/:id/upvote', verifyToken, async (req, res) => {
  try {
    const postId = parseInt(req.params.id);
    const existing = await prisma.postUpvote.findUnique({
      where: { userId_postId: { userId: req.user.id, postId } },
    });

    if (existing) {
      await prisma.postUpvote.delete({ where: { id: existing.id } });
    } else {
      await prisma.postUpvote.create({ data: { userId: req.user.id, postId } });
    }
    const count = await prisma.postUpvote.count({ where: { postId } });
    res.json({ isUpvoted: !existing, upvotes: count });
  } catch (err) {
    res.status(500).json({ message: 'Gagal upvote', error: err.message });
  }
});

app.post('/api/posts/:id/repost', verifyToken, async (req, res) => {
  try {
    const postId = parseInt(req.params.id);
    const existing = await prisma.postRepost.findUnique({
      where: { userId_postId: { userId: req.user.id, postId } },
    });

    if (existing) {
      await prisma.postRepost.delete({ where: { id: existing.id } });
    } else {
      await prisma.postRepost.create({ data: { userId: req.user.id, postId } });
    }
    res.json({ isReposted: !existing });
  } catch (err) {
    res.status(500).json({ message: 'Gagal repost', error: err.message });
  }
});

// ==========================================
// 5. COMMENTS & REPLIES
// ==========================================
app.post('/api/posts/:id/comments', verifyToken, async (req, res) => {
  try {
    const postId = parseInt(req.params.id);
    const { text } = req.body;
    const comment = await prisma.comment.create({
      data: { text, userId: req.user.id, postId },
      include: { user: { select: { username: true } }, replies: true },
    });
    res.status(201).json(comment);
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengirim komentar', error: err.message });
  }
});

app.post('/api/comments/:id/replies', verifyToken, async (req, res) => {
  try {
    const commentId = parseInt(req.params.id);
    const { text } = req.body;
    const reply = await prisma.commentReply.create({
      data: { text, userId: req.user.id, commentId },
      include: { user: { select: { username: true } } },
    });
    res.status(201).json(reply);
  } catch (err) {
    res.status(500).json({ message: 'Gagal membalas komentar', error: err.message });
  }
});

// ==========================================
// 6. PROFILE, DM, & NOTIFICATIONS
// ==========================================
app.put('/api/users/profile', verifyToken, async (req, res) => {
  try {
    const { username, bio, portfolioLink } = req.body;
    const updated = await prisma.user.update({
      where: { id: req.user.id },
      data: {
        ...(username && { username: username.trim().toLowerCase() }),
        bio: bio ?? '',
        portfolioLink: portfolioLink ?? '',
      },
      select: { id: true, username: true, email: true, bio: true, portfolioLink: true },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ message: 'Gagal update profil', error: err.message });
  }
});

app.get('/api/users/:username', async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { username: req.params.username },
      select: { id: true, username: true, bio: true, portfolioLink: true, avatarUrl: true, topics: true },
    });
    if (!user) return res.status(404).json({ message: 'User tidak ditemukan' });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengambil profil user', error: err.message });
  }
});

app.get('/api/messages/:targetUsername', verifyToken, async (req, res) => {
  try {
    const target = await prisma.user.findUnique({ where: { username: req.params.targetUsername } });
    if (!target) return res.status(404).json({ message: 'User tujuan tidak ditemukan' });

    const messages = await prisma.directMessage.findMany({
      where: {
        OR: [
          { senderId: req.user.id, receiverId: target.id },
          { senderId: target.id, receiverId: req.user.id },
        ],
      },
      include: { sender: { select: { username: true } } },
      orderBy: { createdAt: 'asc' },
    });
    res.json(messages);
  } catch (err) {
    res.status(500).json({ message: 'Gagal memuat pesan', error: err.message });
  }
});

app.post('/api/messages/:targetUsername', verifyToken, async (req, res) => {
  try {
    const target = await prisma.user.findUnique({ where: { username: req.params.targetUsername } });
    if (!target) return res.status(404).json({ message: 'User tujuan tidak ditemukan' });

    const msg = await prisma.directMessage.create({
      data: { text: req.body.text, senderId: req.user.id, receiverId: target.id },
      include: { sender: { select: { username: true } } },
    });
    res.status(201).json(msg);
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengirim pesan', error: err.message });
  }
});

app.get('/api/notifications', verifyToken, async (req, res) => {
  try {
    const notifs = await prisma.notification.findMany({
      where: { userId: req.user.id },
      orderBy: { createdAt: 'desc' },
    });
    res.json(notifs);
  } catch (err) {
    res.status(500).json({ message: 'Gagal mengambil notifikasi', error: err.message });
  }
});

app.get('/', (req, res) => res.json({ status: 'Pusepuh Backend API Running!' }));

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server Pusepuh berjalan di http://localhost:${PORT}`);
});