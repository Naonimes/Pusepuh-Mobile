// lib/presentation/views/home_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/post_card_widget.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'board_page.dart';
import 'thread_page.dart';
import 'dm_page.dart';
import 'notification_page.dart';
import 'create_post_page.dart';
import 'create_thread_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final AuthController authC = Get.find<AuthController>();
  final HomeController homeC = Get.put(HomeController());

  void tampilkanPopupLogin(BuildContext context) {
    bool dark = homeC.isDarkMode.value;
    Get.dialog(
      AlertDialog(
        backgroundColor: dark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Get Started di Pusepuh!',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, color: dark ? Colors.white : Colors.black87),
        ),
        content: Text(
          'Masuk atau daftar akun dulu untuk mengakses profil, membuat thread, dan berinteraksi dengan seniman lain.',
          style: TextStyle(fontSize: 13, color: dark ? Colors.grey[300] : Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Nanti Saja'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.to(() => LoginPage(isDarkMode: dark));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Login / Daftar'),
          ),
        ],
      ),
    );
  }

  void tampilkanOpsiBuatKonten(BuildContext context) {
    if (!authC.isLoggedIn.value) {
      tampilkanPopupLogin(context);
      return;
    }
    bool dark = homeC.isDarkMode.value;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Mau Buat Apa?',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16, color: dark ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF2563EB), child: Icon(Icons.post_add_rounded, color: Colors.white)),
              title: Text('Buat Postingan Baru', style: TextStyle(fontWeight: FontWeight.bold, color: dark ? Colors.white : Colors.black87)),
              subtitle: Text('Bagikan karya, pertanyaan, atau informasi ke thread', style: TextStyle(fontSize: 12, color: dark ? Colors.grey[400] : Colors.grey[600])),
              onTap: () {
                Get.back();
                Get.to(() => CreatePostPage(isDarkMode: dark, loggedInUser: authC.loggedInUser.value));
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.forum_rounded, color: Colors.white)),
              title: Text('Buat Thread Baru', style: TextStyle(fontWeight: FontWeight.bold, color: dark ? Colors.white : Colors.black87)),
              subtitle: Text('Buka ruang diskusi komunitas baru di Board', style: TextStyle(fontSize: 12, color: dark ? Colors.grey[400] : Colors.grey[600])),
              onTap: () {
                Get.back();
                Get.to(() => CreateThreadPage(isDarkMode: dark, loggedInUser: authC.loggedInUser.value));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardCard(String title, String subtitle, IconData icon, Color color, bool dark) {
    return Expanded(
      child: InkWell(
        onTap: () => Get.to(() => BoardPage(boardType: title, isDarkMode: dark)),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: dark ? 0.18 : 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(title, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 12, color: color)),
              Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: dark ? Colors.grey[300] : Colors.black54)),
            ],
          ),
        ),
      ),
    );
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

      final feedItems = homeC.feedItems;
      final searchResults = homeC.searchResults;

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0.5,
          title: Row(
            children: [
              Icon(Icons.palette_rounded, color: primaryBlue, size: 24),
              const SizedBox(width: 8),
              Text('Pusepuh', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 20, color: primaryBlue)),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: textColor),
              onPressed: () => homeC.toggleTheme(),
            ),
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: textColor),
              onPressed: () {
                if (!authC.isLoggedIn.value) {
                  tampilkanPopupLogin(context);
                } else {
                  Get.to(() => NotificationPage(isDarkMode: dark));
                }
              },
            ),
            IconButton(
              icon: Icon(Icons.mail_outline_rounded, color: textColor),
              onPressed: () {
                if (!authC.isLoggedIn.value) {
                  tampilkanPopupLogin(context);
                } else {
                  Get.to(() => DmPage(isDarkMode: dark));
                }
              },
            ),
            if (!authC.isLoggedIn.value)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: TextButton(
                  onPressed: () => Get.to(() => LoginPage(isDarkMode: dark)),
                  child: Text('Login', style: TextStyle(fontWeight: FontWeight.bold, color: primaryBlue)),
                ),
              ),
          ],
        ),
        body: homeC.selectedBottomNav.value == 2
            ? ProfilePage(
                userName: authC.loggedInUser.value,
                isDarkMode: dark,
                selectedTopics: authC.userTopics,
                onLogout: () => authC.logout(),
              )
            : homeC.selectedBottomNav.value == 1
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('Jelajahi Board', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildBoardCard('Gallery', 'Pamer Karya', Icons.image_rounded, Colors.green, dark),
                          const SizedBox(width: 10),
                          _buildBoardCard('Asking', 'Tanya & Kritik', Icons.help_outline_rounded, Colors.redAccent, dark),
                          const SizedBox(width: 10),
                          _buildBoardCard('Info', 'Tips & Brush', Icons.info_outline_rounded, Colors.amber[700]!, dark),
                        ],
                      ),
                    ],
                  )
                : RefreshIndicator(
                    onRefresh: () => homeC.fetchData(),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      children: [
                        // Kolom Pencarian Thread
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: dark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          child: TextField(
                            controller: homeC.searchController,
                            onChanged: (val) => homeC.updateSearch(val),
                            style: TextStyle(color: textColor, fontSize: 14),
                            decoration: InputDecoration(
                              icon: Icon(Icons.search, color: subTextColor),
                              hintText: 'Cari thread komunitas (misal: p/umamusume)...',
                              hintStyle: TextStyle(color: subTextColor, fontSize: 13),
                              border: InputBorder.none,
                              suffixIcon: homeC.searchQuery.value.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(Icons.clear, size: 18, color: subTextColor),
                                      onPressed: () {
                                        homeC.clearSearch();
                                        FocusScope.of(context).unfocus();
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),

                        // Hasil Pencarian
                        if (homeC.searchQuery.value.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8, bottom: 16),
                            decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text('Hasil Pencarian Thread', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primaryBlue)),
                                ),
                                if (searchResults.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                    child: Text('Thread tidak ditemukan.', style: TextStyle(color: subTextColor, fontSize: 13)),
                                  )
                                else
                                  ...searchResults.map((t) => ListTile(
                                        leading: Icon(Icons.tag, color: primaryBlue),
                                        title: Text(t['threadName'] ?? '', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                        subtitle: Text(t['threadDescription'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: subTextColor, fontSize: 11)),
                                        onTap: () {
                                          homeC.clearSearch();
                                          Get.to(() => ThreadPage(threadInfo: t, isDarkMode: dark));
                                        },
                                      )),
                              ],
                            ),
                          ),

                        const SizedBox(height: 14),

                        // Shortcut 3 Board Utama
                        Row(
                          children: [
                            _buildBoardCard('Gallery', 'Pamer Karya', Icons.image_rounded, Colors.green, dark),
                            const SizedBox(width: 8),
                            _buildBoardCard('Asking', 'Tanya & Kritik', Icons.help_outline_rounded, Colors.redAccent, dark),
                            const SizedBox(width: 8),
                            _buildBoardCard('Info', 'Tips & Brush', Icons.info_outline_rounded, Colors.amber[700]!, dark),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Tab Feed (For You, Following, Trending)
                        Container(
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 1.5))),
                          child: Row(
                            children: List.generate(homeC.feedTabs.length, (index) {
                              bool isSelected = homeC.selectedFeedTab.value == index;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => homeC.ubahFeedTab(index),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      border: Border(bottom: BorderSide(color: isSelected ? primaryBlue : Colors.transparent, width: 3)),
                                    ),
                                    child: Text(
                                      homeC.feedTabs[index],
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

                        // Kondisi Loading / Error / Kosong / Ada Data
                        if (homeC.isLoading.value)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 50),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (homeC.errorMessage.value.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.redAccent)),
                            child: Column(
                              children: [
                                const Icon(Icons.wifi_off_rounded, size: 40, color: Colors.redAccent),
                                const SizedBox(height: 8),
                                Text(homeC.errorMessage.value, textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 13)),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () => homeC.fetchData(),
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          )
                        else if (feedItems.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                            decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                            child: Column(
                              children: [
                                Icon(Icons.inbox_outlined, size: 48, color: subTextColor),
                                const SizedBox(height: 10),
                                Text(
                                  homeC.selectedFeedTab.value == 1
                                      ? 'Belum ada postingan dari thread yang kamu follow.'
                                      : 'Database masih kosong, belum ada postingan!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  homeC.selectedFeedTab.value == 1
                                      ? 'Buka Board dan follow thread favoritmu dulu.'
                                      : 'Tekan tombol + di kanan bawah untuk membuat Thread dan Postingan pertamamu!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, color: subTextColor),
                                ),
                              ],
                            ),
                          )
                        else
                          ...feedItems.map((item) {
                            final threadItem = Map<String, dynamic>.from(item['thread']);
                            final post = Map<String, dynamic>.from(item['post']);

                            return PostCardWidget(
                              threadItem: threadItem,
                              post: post,
                              isDarkMode: dark,
                              onUpvotePressed: () {
                                if (!authC.isLoggedIn.value) {
                                  tampilkanPopupLogin(context);
                                } else {
                                  homeC.toggleUpvote(post);
                                }
                              },
                              onRepostPressed: () {
                                if (!authC.isLoggedIn.value) {
                                  tampilkanPopupLogin(context);
                                } else {
                                  homeC.toggleRepost(post);
                                }
                              },
                              onReplyPressed: () => Get.to(() => ThreadPage(threadInfo: threadItem, isDarkMode: dark)),
                            );
                          }),
                      ],
                    ),
                  ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => tampilkanOpsiBuatKonten(context),
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: homeC.selectedBottomNav.value,
          onTap: (idx) => homeC.ubahBottomNav(idx, onLoginRequired: () => tampilkanPopupLogin(context)),
          backgroundColor: cardColor,
          selectedItemColor: primaryBlue,
          unselectedItemColor: subTextColor,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Boards'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
          ],
        ),
      );
    });
  }
}