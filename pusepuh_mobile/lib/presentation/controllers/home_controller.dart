// lib/presentation/controllers/home_controller.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/api_service.dart';
import 'auth_controller.dart';

class HomeController extends GetxController {
  final AuthController authC = Get.find<AuthController>();

  var isDarkMode = false.obs;
  var selectedFeedTab = 0.obs;
  var selectedBottomNav = 0.obs;
  var searchQuery = ''.obs;

  // Data asli dari PostgreSQL (awalnya kosong)
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var allThreads = <Map<String, dynamic>>[].obs;
  var allPosts = <Map<String, dynamic>>[].obs;
  var riwayatDm = <Map<String, dynamic>>[].obs;

  final TextEditingController searchController = TextEditingController();
  final List<String> feedTabs = ['For You', 'Following', 'Trending'];

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  // Ambil semua thread & post dari server Express.js
  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final uid = authC.isLoggedIn.value ? authC.loggedInUserId.value : null;

      final fetchedThreads = await ApiService.getThreads(userId: uid);
      final fetchedPosts = await ApiService.getPosts(userId: uid);

      allThreads.assignAll(fetchedThreads);
      allPosts.assignAll(fetchedPosts);
    } catch (e) {
      errorMessage.value = 'Gagal terhubung ke server: ${e.toString().replaceAll("Exception: ", "")}';
    } finally {
      isLoading.value = false;
    }
  }

  void toggleTheme() => isDarkMode.value = !isDarkMode.value;
  void ubahFeedTab(int index) => selectedFeedTab.value = index;

  void ubahBottomNav(int index, {VoidCallback? onLoginRequired}) {
    if (index == 2 && !authC.isLoggedIn.value) {
      if (onLoginRequired != null) onLoginRequired();
      return;
    }
    selectedBottomNav.value = index;
  }

  void updateSearch(String query) => searchQuery.value = query;

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  // Filter thread berdasarkan boardType (Gallery, Asking, Info)
  List<Map<String, dynamic>> getThreadsByBoard(String boardType) {
    return allThreads.where((t) => t['boardType'] == boardType).toList();
  }

  // Hasil Pencarian dari data server
  List<Map<String, dynamic>> get searchResults {
    if (searchQuery.value.isEmpty) return [];
    final q = searchQuery.value.toLowerCase();
    return allThreads.where((t) {
      String tName = (t['threadName'] ?? '').toString().toLowerCase();
      String desc = (t['threadDescription'] ?? '').toString().toLowerCase();
      return tName.contains(q) || desc.contains(q);
    }).toList();
  }

  // Feed berdasarkan Tab (For You, Following, Trending)
  List<Map<String, dynamic>> get feedItems {
    List<Map<String, dynamic>> items = [];

    for (var post in allPosts) {
      final thread = allThreads.firstWhereOrNull((t) => t['id'] == post['threadId']) ??
          {
            'id': post['threadId'],
            'threadName': post['threadName'] ?? 'p/umum',
            'boardType': post['boardType'] ?? 'Gallery',
            'isFollowed': false,
          };

      if (selectedFeedTab.value == 1 && thread['isFollowed'] != true) {
        continue;
      }

      items.add({'thread': thread, 'post': post});
    }

    if (selectedFeedTab.value == 2) {
      items.sort((a, b) {
        int upA = a['post']['upvotes'] ?? 0;
        int upB = b['post']['upvotes'] ?? 0;
        return upB.compareTo(upA);
      });
    }

    return items;
  }

  // Toggle Follow Thread ke Backend
  Future<void> toggleFollow(Map<String, dynamic> threadItem) async {
    if (!authC.isLoggedIn.value) return;
    try {
      final int threadId = threadItem['id'];
      final bool newStatus = await ApiService.toggleFollowThread(threadId);

      int idx = allThreads.indexWhere((t) => t['id'] == threadId);
      if (idx != -1) {
        allThreads[idx]['isFollowed'] = newStatus;
        allThreads.refresh();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengubah status follow');
    }
  }

  // Toggle Upvote Post ke Backend
  Future<void> toggleUpvote(Map<String, dynamic> post) async {
    if (!authC.isLoggedIn.value) return;
    try {
      final res = await ApiService.toggleUpvote(post['id']);
      int idx = allPosts.indexWhere((p) => p['id'] == post['id']);
      if (idx != -1) {
        allPosts[idx]['isUpvoted'] = res['isUpvoted'];
        allPosts[idx]['upvotes'] = res['upvotes'];
        allPosts.refresh();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal melakukan upvote');
    }
  }

  // Toggle Repost ke Backend
  Future<void> toggleRepost(Map<String, dynamic> post) async {
    if (!authC.isLoggedIn.value) return;
    try {
      final newStatus = await ApiService.toggleRepost(post['id']);
      int idx = allPosts.indexWhere((p) => p['id'] == post['id']);
      if (idx != -1) {
        allPosts[idx]['isReposted'] = newStatus;
        allPosts.refresh();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal melakukan repost');
    }
  }
}