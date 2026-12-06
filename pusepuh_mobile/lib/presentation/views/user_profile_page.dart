// lib/presentation/views/user_profile_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/post_card_widget.dart';
import 'chat_room_page.dart';
import 'thread_page.dart';
import 'login_page.dart';

class UserProfilePage extends StatelessWidget {
  final String targetUser;
  final bool isDarkMode;

  UserProfilePage({
    super.key,
    required this.targetUser,
    required this.isDarkMode,
  });

  final HomeController homeC = Get.find<HomeController>();
  final AuthController authC = Get.find<AuthController>();

  void bukaChat() async {
    if (!authC.isLoggedIn.value) {
      Get.snackbar(
        'Login Diperlukan',
        'Silakan login terlebih dahulu untuk mengirim pesan.',
        snackPosition: SnackPosition.BOTTOM,
        mainButton: TextButton(
          onPressed: () => Get.to(() => LoginPage(isDarkMode: homeC.isDarkMode.value)),
          child: const Text('Login'),
        ),
      );
      return;
    }

    Map? existingRoom;
    for (var room in homeC.riwayatDm) {
      if (room['username'] == targetUser) {
        existingRoom = room;
        break;
      }
    }

    List currentMessages = [];
    if (existingRoom != null) {
      currentMessages = List.from(existingRoom['messages'] ?? []);
    }

    final hasilChat = await Get.to(() => ChatRoomPage(
          targetUser: targetUser,
          isDarkMode: homeC.isDarkMode.value,
          existingMessages: currentMessages,
        ));

    if (hasilChat != null && hasilChat is List && hasilChat.isNotEmpty) {
      if (existingRoom != null) {
        existingRoom['messages'] = hasilChat;
        existingRoom['lastMessage'] = hasilChat.last['text'] ?? '';
        existingRoom['time'] = hasilChat.last['time'] ?? '';
      } else {
        homeC.riwayatDm.add({
          'username': targetUser,
          'lastMessage': hasilChat.last['text'] ?? '',
          'time': hasilChat.last['time'] ?? '',
          'messages': hasilChat,
        });
      }
      homeC.riwayatDm.refresh();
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

      // Ambil postingan milik targetUser langsung dari data PostgreSQL di HomeController
      final userPosts = homeC.allPosts.where((p) => p['userName'] == targetUser).toList();

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0.5,
          iconTheme: IconThemeData(color: textColor),
          title: Text(
            '@$targetUser',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: dark ? Colors.grey[800] : Colors.grey[200],
                    child: Icon(Icons.person, size: 45, color: primaryBlue),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    targetUser,
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18, color: textColor),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Seniman komunitas Pusepuh 🎨✨',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: subTextColor),
                  ),
                  if (authC.loggedInUser.value != targetUser) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: bukaChat,
                      icon: const Icon(Icons.mail_outline_rounded, size: 18),
                      label: const Text('Kirim Pesan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Postingan $targetUser (${userPosts.length})',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textColor),
            ),
            const SizedBox(height: 12),
            if (userPosts.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text('Belum ada postingan.', style: TextStyle(color: subTextColor, fontSize: 13)),
                ),
              )
            else
              ...userPosts.map((post) {
                final threadItem = homeC.allThreads.firstWhereOrNull((t) => t['id'] == post['threadId']) ??
                    {
                      'id': post['threadId'],
                      'threadName': post['threadName'] ?? 'p/umum',
                      'boardType': post['boardType'] ?? 'Gallery',
                    };

                return PostCardWidget(
                  threadItem: Map<String, dynamic>.from(threadItem),
                  post: Map<String, dynamic>.from(post),
                  isDarkMode: dark,
                  onUpvotePressed: () {
                    if (!authC.isLoggedIn.value) {
                      Get.to(() => LoginPage(isDarkMode: dark));
                    } else {
                      homeC.toggleUpvote(post);
                    }
                  },
                  onRepostPressed: () {
                    if (!authC.isLoggedIn.value) {
                      Get.to(() => LoginPage(isDarkMode: dark));
                    } else {
                      homeC.toggleRepost(post);
                    }
                  },
                  onReplyPressed: () => Get.to(() => ThreadPage(
                        threadInfo: Map<String, dynamic>.from(threadItem),
                        isDarkMode: dark,
                      )),
                );
              }),
          ],
        ),
      );
    });
  }
}