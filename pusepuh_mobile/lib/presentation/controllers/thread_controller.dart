// lib/presentation/controllers/thread_controller.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/api_service.dart';
import 'auth_controller.dart';
import 'home_controller.dart';

class ThreadController extends GetxController {
  final AuthController authC = Get.find<AuthController>();
  final HomeController homeC = Get.find<HomeController>();

  var isLoading = false.obs;
  var currentThreadId = 0.obs;
  var isFollowed = false.obs;

  var allPosts = <Map<String, dynamic>>[].obs;
  var activePostIndex = 0.obs;
  var commentList = <Map<String, dynamic>>[].obs;

  var replyingToUser = RxnString();
  var replyingToCommentId = RxnInt();

  final TextEditingController commentController = TextEditingController();
  final FocusNode commentFocusNode = FocusNode();

  Future<void> inisialisasiDataThread(Map threadInfo) async {
    currentThreadId.value = threadInfo['id'] ?? 0;
    isFollowed.value = threadInfo['isFollowed'] ?? false;
    await fetchThreadPosts();
  }

  // Ambil postingan spesifik untuk thread ini dari server
  Future<void> fetchThreadPosts() async {
    if (currentThreadId.value == 0) return;
    try {
      isLoading.value = true;
      final uid = authC.isLoggedIn.value ? authC.loggedInUserId.value : null;
      final fetched = await ApiService.getPosts(
        userId: uid,
        threadId: currentThreadId.value,
      );

      allPosts.assignAll(fetched);
      if (allPosts.isNotEmpty) {
        if (activePostIndex.value >= allPosts.length) {
          activePostIndex.value = 0;
        }
        _muatKomentarPostAktif();
      } else {
        commentList.clear();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat postingan thread');
    } finally {
      isLoading.value = false;
    }
  }

  void _muatKomentarPostAktif() {
    if (allPosts.isEmpty) {
      commentList.clear();
      return;
    }
    final activeData = allPosts[activePostIndex.value];
    final rawComments = List<Map<String, dynamic>>.from(activeData['comments'] ?? []);

    // Normalisasi struktur user dari Prisma ({user: {username: ...}}) agar cocok dengan UI
    final formatted = rawComments.map((c) {
      final rawReplies = List<Map<String, dynamic>>.from(c['replies'] ?? []);
      return {
        'id': c['id'],
        'userName': c['user']?['username'] ?? c['userName'] ?? 'User',
        'text': c['text'] ?? '',
        'time': 'Baru saja',
        'likes': c['likes'] ?? 0,
        'isLiked': false,
        'replies': rawReplies.map((r) => {
          'id': r['id'],
          'userName': r['user']?['username'] ?? r['userName'] ?? 'User',
          'text': r['text'] ?? '',
          'time': 'Baru saja',
        }).toList(),
      };
    }).toList();

    commentList.assignAll(formatted);
  }

  void pilihPostUntukKomentar(int index) {
    if (allPosts.isEmpty) return;
    activePostIndex.value = index;
    replyingToUser.value = null;
    replyingToCommentId.value = null;
    _muatKomentarPostAktif();
  }

  Future<void> toggleFollowThread(Map<String, dynamic> threadInfo) async {
    if (!authC.isLoggedIn.value) return;
    await homeC.toggleFollow(threadInfo);
    isFollowed.value = !isFollowed.value;
  }

  Future<void> toggleUpvote(Map<String, dynamic> itemPost) async {
    if (!authC.isLoggedIn.value) return;
    await homeC.toggleUpvote(itemPost);
    await fetchThreadPosts();
  }

  Future<void> toggleRepost(Map<String, dynamic> itemPost) async {
    if (!authC.isLoggedIn.value) return;
    await homeC.toggleRepost(itemPost);
    await fetchThreadPosts();
  }

  // Kirim Komentar atau Balasan ke Backend PostgreSQL
  Future<void> kirimKomentar() async {
    if (!authC.isLoggedIn.value) return;
    final text = commentController.text.trim();
    if (text.isEmpty || allPosts.isEmpty) return;

    try {
      final activePostId = allPosts[activePostIndex.value]['id'];

      if (replyingToCommentId.value != null) {
        await ApiService.addReply(replyingToCommentId.value!, text);
      } else {
        await ApiService.addComment(activePostId, text);
      }

      commentController.clear();
      replyingToUser.value = null;
      replyingToCommentId.value = null;

      await fetchThreadPosts();
      await homeC.fetchData(); // Sinkronkan jumlah reply di beranda
    } catch (e) {
      Get.snackbar('Gagal', 'Gagal mengirim komentar ke server');
    }
  }

  void setReplyTo(String user, int id) {
    if (!authC.isLoggedIn.value) return;
    replyingToUser.value = user;
    replyingToCommentId.value = id;
    commentFocusNode.requestFocus();
  }

  void toggleLikeComment(Map comment) {
    if (!authC.isLoggedIn.value) return;
    bool isLiked = comment['isLiked'] ?? false;
    int likes = comment['likes'] ?? 0;
    comment['isLiked'] = !isLiked;
    comment['likes'] = isLiked ? likes - 1 : likes + 1;
    commentList.refresh();
  }

  @override
  void onClose() {
    commentController.dispose();
    commentFocusNode.dispose();
    super.onClose();
  }
}