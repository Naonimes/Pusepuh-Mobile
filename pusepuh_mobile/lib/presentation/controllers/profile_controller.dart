// lib/presentation/controllers/profile_controller.dart
import 'package:get/get.dart';
import '../../data/api_service.dart';
import 'auth_controller.dart';
import 'home_controller.dart';

class ProfileController extends GetxController {
  final AuthController authC = Get.find<AuthController>();
  final HomeController homeC = Get.find<HomeController>();

  var selectedProfileTab = 0.obs;
  var isLoading = false.obs;
  final List<String> profileTabs = ['Repost', 'Thread Kamu'];

  // Getter langsung sinkron dengan AuthController
  String get currentUserName => authC.loggedInUser.value;
  String get userBio => authC.userBio.value;
  String get userLink => authC.userPortfolio.value;

  void ubahProfileTab(int index) {
    selectedProfileTab.value = index;
  }

  // Update profil ke PostgreSQL via REST API
  Future<void> saveProfile(String newName, String newBio, String newLink) async {
    try {
      isLoading.value = true;
      final cleanName = newName.trim().isEmpty ? authC.loggedInUser.value : newName.trim().toLowerCase();

      final updated = await ApiService.updateProfile(
        username: cleanName,
        bio: newBio.trim(),
        portfolioLink: newLink.trim(),
      );

      authC.loggedInUser.value = updated['username'] ?? cleanName;
      authC.userBio.value = updated['bio'] ?? '';
      authC.userPortfolio.value = updated['portfolioLink'] ?? '';

      // Perbarui sesi yang tersimpan di HP
      final token = await ApiService.getToken();
      if (token != null) {
        await ApiService.saveSession(token, updated);
      }

      Get.back();
      Get.snackbar('Berhasil', 'Profil berhasil diperbarui');
    } catch (e) {
      Get.snackbar('Gagal', e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await authC.logout();
    homeC.selectedBottomNav.value = 0;
    await homeC.fetchData(); // Refresh feed untuk mode guest
    Get.back();
  }

  // Reaktif (.obs) karena membaca dari homeC.allThreads -> aman di dalam Obx()
  List<Map<String, dynamic>> get followedThreads {
    return homeC.allThreads.where((t) => t['isFollowed'] == true).toList();
  }

  // Daftar postingan yang di-repost user
  List<Map<String, dynamic>> get repostedItems {
    return homeC.allPosts
        .where((p) => p['isReposted'] == true)
        .map((p) {
          final thread = homeC.allThreads.firstWhereOrNull((t) => t['id'] == p['threadId']) ??
              {'id': p['threadId'], 'threadName': p['threadName'] ?? 'p/umum', 'boardType': p['boardType'] ?? 'Gallery'};
          return {'thread': thread, 'post': p};
        })
        .toList();
  }

  // Daftar postingan milik user yang sedang login
  List<Map<String, dynamic>> get myCreatedItems {
    return homeC.allPosts
        .where((p) => p['userName'] == authC.loggedInUser.value)
        .map((p) {
          final thread = homeC.allThreads.firstWhereOrNull((t) => t['id'] == p['threadId']) ??
              {'id': p['threadId'], 'threadName': p['threadName'] ?? 'p/umum', 'boardType': p['boardType'] ?? 'Gallery'};
          return {'thread': thread, 'post': p};
        })
        .toList();
  }
}