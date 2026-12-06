// lib/presentation/views/profile_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/post_card_widget.dart';
import 'following_page.dart';
import 'edit_profile_page.dart';
import 'thread_page.dart';

class ProfilePage extends StatelessWidget {
  final String userName;
  final bool isDarkMode;
  final List<String> selectedTopics;
  final VoidCallback onLogout;

  ProfilePage({
    super.key,
    required this.userName,
    required this.isDarkMode,
    required this.selectedTopics,
    required this.onLogout,
  });

  final ProfileController profileC = Get.put(ProfileController());
  final HomeController homeC = Get.find<HomeController>();

  void bukaHalamanThread(Map<String, dynamic> threadItem) {
    Get.to(() => ThreadPage(
          threadInfo: threadItem,
          isDarkMode: homeC.isDarkMode.value,
          onFollowChanged: (updatedThread, status) {
            homeC.toggleFollow(Map<String, dynamic>.from(updatedThread));
          },
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool dark = homeC.isDarkMode.value;
      Color cardColor = dark ? const Color(0xFF1E1E1E) : Colors.white;
      Color textColor = dark ? Colors.white : Colors.black87;
      Color subTextColor = dark ? Colors.grey[400]! : Colors.grey[600]!;
      Color borderColor = dark ? Colors.grey[800]! : Colors.grey[200]!;
      Color primaryBlue = const Color(0xFF2563EB);

      final followedThreads = profileC.followedThreads;
      final repostedItems = profileC.repostedItems;
      final myCreatedItems = profileC.myCreatedItems;

      return RefreshIndicator(
        onRefresh: () => homeC.fetchData(),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: dark ? Colors.grey[800] : Colors.grey[200],
                    child: Icon(Icons.person_outline_rounded, size: 42, color: primaryBlue),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profileC.currentUserName.isEmpty ? 'User Pusepuh' : profileC.currentUserName,
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18, color: textColor),
                  ),
                  if (profileC.userBio.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(profileC.userBio, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: subTextColor)),
                  ],
                  if (profileC.userLink.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(profileC.userLink, style: TextStyle(fontSize: 12, color: primaryBlue, fontWeight: FontWeight.w500)),
                  ],
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Get.to(() => FollowingPage(isDarkMode: dark)),
                    child: Column(
                      children: [
                        Text(followedThreads.length.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                        Text('Following Thread', style: TextStyle(fontSize: 12, color: subTextColor)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => Get.to(() => EditProfilePage(isDarkMode: dark)),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryBlue,
                      side: BorderSide(color: primaryBlue),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 1.5))),
              child: Row(
                children: List.generate(profileC.profileTabs.length, (index) {
                  bool isSelected = profileC.selectedProfileTab.value == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => profileC.ubahProfileTab(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: isSelected ? primaryBlue : Colors.transparent, width: 3)),
                        ),
                        child: Text(
                          profileC.profileTabs[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 13,
                            color: isSelected ? primaryBlue : subTextColor,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),

            // TAB 0: REPOST
            if (profileC.selectedProfileTab.value == 0) ...[
              if (repostedItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: Text('Belum ada postingan yang kamu repost.', style: TextStyle(color: subTextColor, fontSize: 13))),
                )
              else
                ...repostedItems.map((item) {
                  final threadItem = Map<String, dynamic>.from(item['thread']);
                  final post = Map<String, dynamic>.from(item['post']);
                  return PostCardWidget(
                    threadItem: threadItem,
                    post: post,
                    isDarkMode: dark,
                    onUpvotePressed: () => homeC.toggleUpvote(post),
                    onRepostPressed: () => homeC.toggleRepost(post),
                    onReplyPressed: () => bukaHalamanThread(threadItem),
                  );
                }),
            ]
            // TAB 1: THREAD / POSTINGAN KAMU
            else ...[
              if (myCreatedItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: Text('Belum ada postingan yang kamu buat.', style: TextStyle(color: subTextColor, fontSize: 13))),
                )
              else
                ...myCreatedItems.map((item) {
                  final threadItem = Map<String, dynamic>.from(item['thread']);
                  final post = Map<String, dynamic>.from(item['post']);
                  return PostCardWidget(
                    threadItem: threadItem,
                    post: post,
                    isDarkMode: dark,
                    onUpvotePressed: () => homeC.toggleUpvote(post),
                    onRepostPressed: () => homeC.toggleRepost(post),
                    onReplyPressed: () => bukaHalamanThread(threadItem),
                  );
                }),
            ],
          ],
        ),
      );
    });
  }
}