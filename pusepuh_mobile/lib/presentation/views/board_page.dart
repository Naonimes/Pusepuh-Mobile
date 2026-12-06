// lib/presentation/views/board_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/board_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/auth_controller.dart';
import 'thread_page.dart';
import 'create_thread_page.dart';
import 'login_page.dart';

class BoardPage extends StatelessWidget {
  final String boardType;
  final bool isDarkMode;

  BoardPage({
    super.key,
    required this.boardType,
    required this.isDarkMode,
  });

  final BoardController boardC = Get.put(BoardController());
  final HomeController homeC = Get.find<HomeController>();
  final AuthController authC = Get.find<AuthController>();

  Color getBoardColor() {
    if (boardType == 'Asking') return Colors.redAccent;
    if (boardType == 'Info') return Colors.amber[700]!;
    return Colors.green;
  }

  void mintaLogin() {
    Get.snackbar(
      'Login Diperlukan',
      'Silakan login terlebih dahulu untuk membuat atau mengikuti thread.',
      snackPosition: SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: () => Get.to(() => LoginPage(isDarkMode: homeC.isDarkMode.value)),
        child: const Text('Login'),
      ),
    );
  }

  void bukaFormTambahThread() async {
    if (!authC.isLoggedIn.value) {
      mintaLogin();
      return;
    }

    final hasilThreadBaru = await Get.to(() => CreateThreadPage(
          isDarkMode: homeC.isDarkMode.value,
          loggedInUser: authC.loggedInUser.value,
          initialBoard: boardType,
        ));

    if (hasilThreadBaru != null && hasilThreadBaru is Map<String, dynamic>) {
      bukaHalamanThread(hasilThreadBaru);
    }
  }

  void bukaHalamanThread(Map<String, dynamic> threadItem) {
    Get.to(() => ThreadPage(
          threadInfo: threadItem,
          isDarkMode: homeC.isDarkMode.value,
        ));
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
      Color bColor = getBoardColor();

      final boardThreads = homeC.getThreadsByBoard(boardType);

      List<Map<String, dynamic>> searchResults = [];
      if (boardC.searchQuery.value.isNotEmpty) {
        final query = boardC.searchQuery.value.toLowerCase();
        searchResults = boardThreads.where((t) {
          String tName = (t['threadName'] ?? '').toString().toLowerCase();
          String desc = boardC.ambilDeskripsiThread(t).toLowerCase();
          return tName.contains(query) || desc.contains(query);
        }).toList();
      }

      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0.5,
          iconTheme: IconThemeData(color: textColor),
          title: Text(
            'Board: $boardType',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18, color: bColor),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: bukaFormTambahThread,
                icon: Icon(Icons.add_circle_outline_rounded, size: 18, color: bColor),
                label: Text(
                  'Thread',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 13, color: bColor),
                ),
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => homeC.fetchData(),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: TextField(
                  controller: boardC.searchController,
                  onChanged: (val) => boardC.updateSearch(val),
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    icon: Icon(Icons.search, color: subTextColor),
                    hintText: 'Cari thread di board $boardType...',
                    hintStyle: TextStyle(color: subTextColor, fontSize: 13),
                    border: InputBorder.none,
                    suffixIcon: boardC.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 18, color: subTextColor),
                            onPressed: () {
                              boardC.clearSearch();
                              FocusScope.of(context).unfocus();
                            },
                          )
                        : null,
                  ),
                ),
              ),

              if (boardC.searchQuery.value.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text('Hasil Pencarian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: bColor)),
                      ),
                      if (searchResults.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text('Tidak ada hasil di board ini.', style: TextStyle(color: subTextColor, fontSize: 13)),
                        )
                      else
                        ...searchResults.map((t) => ListTile(
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: bColor.withValues(alpha: 0.15),
                                child: Icon(Icons.tag, size: 16, color: bColor),
                              ),
                              title: Text(t['threadName'] ?? '', style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold)),
                              subtitle: Text(boardC.ambilDeskripsiThread(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: subTextColor, fontSize: 11)),
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                boardC.clearSearch();
                                bukaHalamanThread(t);
                              },
                            )),
                    ],
                  ),
                ),

              if (boardC.searchQuery.value.isEmpty) const SizedBox(height: 16),

              if (boardC.searchQuery.value.isEmpty && boardThreads.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(Icons.forum_outlined, size: 46, color: subTextColor),
                      const SizedBox(height: 10),
                      Text('Belum ada thread di Board $boardType.', style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('Tekan "+ Thread" di pojok kanan atas untuk membuat yang pertama!', style: TextStyle(color: subTextColor, fontSize: 12)),
                    ],
                  ),
                )
              else if (boardC.searchQuery.value.isEmpty)
                ...boardThreads.map((threadItem) {
                  bool isFollowed = threadItem['isFollowed'] ?? false;
                  String threadName = (threadItem['threadName'] ?? 'p/thread').toString();
                  String creator = boardC.ambilPembuatThread(threadItem);
                  String threadDesc = boardC.ambilDeskripsiThread(threadItem);

                  return InkWell(
                    onTap: () => bukaHalamanThread(threadItem),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: bColor.withValues(alpha: 0.15),
                                child: Icon(Icons.tag, color: bColor, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(threadName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textColor)),
                                    const SizedBox(height: 2),
                                    Text('Dibuat oleh @$creator', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: bColor)),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  if (!authC.isLoggedIn.value) {
                                    mintaLogin();
                                    return;
                                  }
                                  homeC.toggleFollow(threadItem);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isFollowed ? Colors.transparent : primaryBlue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: isFollowed ? subTextColor : primaryBlue),
                                  ),
                                  child: Text(
                                    isFollowed ? 'Following' : '+ Follow',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isFollowed ? subTextColor : primaryBlue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Divider(color: borderColor, height: 1),
                          const SizedBox(height: 8),
                          Text(threadDesc, style: TextStyle(fontSize: 12.5, color: subTextColor, height: 1.4)),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      );
    });
  }
}