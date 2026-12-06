// lib/presentation/views/thread_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/thread_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/post_card_widget.dart';
import 'create_post_page.dart';
import 'login_page.dart';

class ThreadPage extends StatelessWidget {
  final Map<String, dynamic> threadInfo;
  final bool isDarkMode;
  final Function(Map, bool)? onFollowChanged;

  ThreadPage({
    super.key,
    required this.threadInfo,
    required this.isDarkMode,
    this.onFollowChanged,
  }) {
    threadC.inisialisasiDataThread(threadInfo);
  }

  final ThreadController threadC = Get.put(ThreadController());
  final AuthController authC = Get.find<AuthController>();
  final HomeController homeC = Get.find<HomeController>();

  Color getBoardColor(String? boardType) {
    if (boardType == 'Asking') return Colors.redAccent;
    if (boardType == 'Info') return Colors.amber[700]!;
    return Colors.green;
  }

  void tanganiLoginRequired(BuildContext context) {
    Get.snackbar(
      'Login Diperlukan',
      'Silakan login terlebih dahulu untuk berinteraksi.',
      snackPosition: SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: () => Get.to(() => LoginPage(isDarkMode: homeC.isDarkMode.value)),
        child: const Text('Login'),
      ),
    );
  }

  void bukaFormTambahPostingan(BuildContext context) async {
    if (!authC.isLoggedIn.value) {
      tanganiLoginRequired(context);
      return;
    }

    final hasil = await Get.to(() => CreatePostPage(
          isDarkMode: homeC.isDarkMode.value,
          loggedInUser: authC.loggedInUser.value,
          initialThreadName: (threadInfo['threadName'] ?? '').toString(),
        ));

    if (hasil != null) {
      await threadC.fetchThreadPosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool dark = homeC.isDarkMode.value;
      Color bgColor = dark ? const Color(0xFF121212) : Colors.white;
      Color cardColor = dark ? const Color(0xFF1E1E1E) : Colors.white;
      Color textColor = dark ? Colors.white : Colors.black87;
      Color subTextColor = dark ? Colors.grey[400]! : Colors.grey[600]!;
      Color borderColor = dark ? Colors.grey[800]! : Colors.grey[200]!;
      Color primaryBlue = const Color(0xFF2563EB);

      String bType = (threadInfo['boardType'] ?? 'Gallery').toString();
      Color bColor = getBoardColor(bType);
      String threadName = (threadInfo['threadName'] ?? 'p/thread').toString();
      String threadCreator = (threadInfo['threadCreator'] ?? 'admin_pusepuh').toString();
      String threadDesc = (threadInfo['threadDescription'] ?? 'Ruang diskusi komunitas di board $bType.').toString();
      bool isFollowed = threadC.isFollowed.value;

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0.5,
          iconTheme: IconThemeData(color: textColor),
          title: Text(
            threadName,
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16, color: bColor),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: () => bukaFormTambahPostingan(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Post'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  textStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => threadC.fetchThreadPosts(),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    children: [
                      // Kotak Info Thread
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: dark ? bColor.withValues(alpha: 0.18) : bColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: bColor, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: bColor,
                                  child: const Icon(Icons.tag, color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: bColor, borderRadius: BorderRadius.circular(6)),
                                        child: Text('Board: $bType', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(threadName, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                                      Text('Dibuat oleh @$threadCreator', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: bColor)),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    if (!authC.isLoggedIn.value) {
                                      tanganiLoginRequired(context);
                                      return;
                                    }
                                    threadC.toggleFollowThread(threadInfo);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isFollowed ? Colors.transparent : bColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: bColor),
                                    ),
                                    child: Text(
                                      isFollowed ? 'Following' : '+ Follow',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isFollowed ? bColor : Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Divider(color: bColor.withValues(alpha: 0.3), height: 1),
                            const SizedBox(height: 10),
                            Text('Tentang Thread Ini:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: bColor)),
                            const SizedBox(height: 4),
                            Text(threadDesc, style: TextStyle(fontSize: 13, height: 1.4, color: textColor)),
                          ],
                        ),
                      ),

                      Row(
                        children: [
                          Icon(Icons.dynamic_feed_rounded, size: 18, color: subTextColor),
                          const SizedBox(width: 6),
                          Text('Daftar Postingan (${threadC.allPosts.length})', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (threadC.isLoading.value)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (threadC.allPosts.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                          child: Column(
                            children: [
                              Icon(Icons.post_add_rounded, size: 42, color: subTextColor),
                              const SizedBox(height: 8),
                              Text('Belum ada postingan di thread ini.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor)),
                              const SizedBox(height: 4),
                              Text(
                                'Jadilah yang pertama meramaikan diskusi dengan menekan tombol + Add Post di atas!',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: subTextColor),
                              ),
                            ],
                          ),
                        )
                      else
                        ...List.generate(threadC.allPosts.length, (idx) {
                          final itemPost = threadC.allPosts[idx];
                          bool isSelectedPost = threadC.activePostIndex.value == idx;

                          return GestureDetector(
                            onTap: () => threadC.pilihPostUntukKomentar(idx),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: isSelectedPost && threadC.allPosts.length > 1
                                    ? Border.all(color: primaryBlue, width: 1.5)
                                    : null,
                              ),
                              child: PostCardWidget(
                                threadItem: threadInfo,
                                post: itemPost,
                                isDarkMode: dark,
                                onUpvotePressed: () {
                                  if (!authC.isLoggedIn.value) {
                                    tanganiLoginRequired(context);
                                  } else {
                                    threadC.toggleUpvote(itemPost);
                                  }
                                },
                                onRepostPressed: () {
                                  if (!authC.isLoggedIn.value) {
                                    tanganiLoginRequired(context);
                                  } else {
                                    threadC.toggleRepost(itemPost);
                                  }
                                },
                                onReplyPressed: () {
                                  threadC.pilihPostUntukKomentar(idx);
                                  threadC.commentFocusNode.requestFocus();
                                },
                              ),
                            ),
                          );
                        }),

                      // Daftar Komentar
                      if (threadC.allPosts.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded, size: 16, color: primaryBlue),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                threadC.allPosts.length > 1
                                    ? 'Komentar pada "${threadC.allPosts[threadC.activePostIndex.value]['title'] ?? 'Postingan'}" (${threadC.commentList.length})'
                                    : 'Komentar (${threadC.commentList.length})',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (threadC.commentList.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: Text('Belum ada komentar di postingan ini. Yuk berkomentar!', style: TextStyle(color: subTextColor, fontSize: 13))),
                          )
                        else
                          ...threadC.commentList.map((c) {
                            bool isLiked = c['isLiked'] ?? false;
                            int likes = c['likes'] ?? 0;
                            List subReplies = c['replies'] ?? [];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(radius: 14, backgroundColor: dark ? Colors.grey[800] : Colors.grey[200], child: Icon(Icons.person, size: 16, color: primaryBlue)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Text(c['userName'] ?? 'User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: textColor)),
                                            const SizedBox(width: 6),
                                            Text('• ${c['time'] ?? ''}', style: TextStyle(fontSize: 10, color: subTextColor)),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          if (!authC.isLoggedIn.value) {
                                            tanganiLoginRequired(context);
                                          } else {
                                            threadC.toggleLikeComment(c);
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 16, color: isLiked ? Colors.redAccent : subTextColor),
                                            const SizedBox(width: 4),
                                            Text(likes.toString(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isLiked ? Colors.redAccent : subTextColor)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(c['text'] ?? '', style: TextStyle(fontSize: 12.5, height: 1.4, color: textColor)),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () {
                                      if (!authC.isLoggedIn.value) {
                                        tanganiLoginRequired(context);
                                      } else {
                                        threadC.setReplyTo(c['userName'], c['id']);
                                      }
                                    },
                                    child: Text('Reply', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryBlue)),
                                  ),
                                  if (subReplies.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    ...subReplies.map((r) => Container(
                                          margin: const EdgeInsets.only(top: 6, left: 16),
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(color: dark ? const Color(0xFF262626) : Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(r['userName'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: textColor)),
                                                  const SizedBox(width: 6),
                                                  Text(r['time'] ?? '', style: TextStyle(fontSize: 9, color: subTextColor)),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(r['text'] ?? '', style: TextStyle(fontSize: 11.5, color: textColor)),
                                            ],
                                          ),
                                        )),
                                  ],
                                ],
                              ),
                            );
                          }),
                      ],
                    ],
                  ),
                ),
              ),

              // Banner Membalas Komentar
              if (threadC.allPosts.isNotEmpty && threadC.replyingToUser.value != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: dark ? const Color(0xFF222222) : Colors.grey[200],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Membalas @${threadC.replyingToUser.value}', style: TextStyle(fontSize: 11, color: primaryBlue, fontWeight: FontWeight.w600)),
                      InkWell(
                        onTap: () {
                          threadC.replyingToUser.value = null;
                          threadC.replyingToCommentId.value = null;
                        },
                        child: Icon(Icons.close_rounded, size: 16, color: subTextColor),
                      ),
                    ],
                  ),
                ),

              // Input Komentar
              if (threadC.allPosts.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: cardColor, border: Border(top: BorderSide(color: borderColor))),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: threadC.commentController,
                          focusNode: threadC.commentFocusNode,
                          readOnly: !authC.isLoggedIn.value,
                          onTap: () {
                            if (!authC.isLoggedIn.value) tanganiLoginRequired(context);
                          },
                          style: TextStyle(color: textColor, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: threadC.replyingToUser.value != null ? 'Tulis balasan...' : 'Tulis komentar...',
                            hintStyle: TextStyle(color: subTextColor),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (!authC.isLoggedIn.value) {
                            tanganiLoginRequired(context);
                          } else {
                            threadC.kirimKomentar();
                          }
                        },
                        icon: Icon(Icons.send_rounded, color: primaryBlue),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}