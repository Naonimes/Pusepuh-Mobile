// lib/presentation/controllers/creation_controllers.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/api_service.dart';
import 'home_controller.dart';

// --- CONTROLLER UNTUK CREATE POST ---
class CreatePostController extends GetxController {
  final HomeController homeC = Get.find<HomeController>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController captionController = TextEditingController();
  final TextEditingController linkController = TextEditingController();

  var isLoading = false.obs;
  var selectedThreadId = 0.obs;
  var selectedThreadName = ''.obs;
  var selectedMediaType = 'Gambar'.obs;
  final List<String> mediaTypes = ['Teks', 'Gambar', 'Video', 'Lokasi'];

  var currentLink = ''.obs;

  void inisialisasi(String? initialThreadName) {
    if (homeC.allThreads.isNotEmpty) {
      final match = initialThreadName != null && initialThreadName.isNotEmpty
          ? homeC.allThreads.firstWhereOrNull((t) => t['threadName'] == initialThreadName)
          : null;
      final chosen = match ?? homeC.allThreads.first;
      selectedThreadId.value = chosen['id'] ?? 0;
      selectedThreadName.value = (chosen['threadName'] ?? '').toString();
    } else {
      selectedThreadId.value = 0;
      selectedThreadName.value = '';
    }

    linkController.addListener(() {
      currentLink.value = linkController.text.trim();
    });
  }

  void ubahThread(String tName) {
    selectedThreadName.value = tName;
    final match = homeC.allThreads.firstWhereOrNull((t) => t['threadName'] == tName);
    if (match != null) {
      selectedThreadId.value = match['id'] ?? 0;
    }
  }

  void ubahMediaType(String mType) => selectedMediaType.value = mType;

  void clearLink() {
    linkController.clear();
    currentLink.value = '';
  }

  Future<void> publikasikanPostingan(BuildContext context) async {
    final title = titleController.text.trim();
    final cap = captionController.text.trim();
    final link = linkController.text.trim();

    if (selectedThreadId.value == 0) {
      Get.snackbar('Perhatian', 'Belum ada thread! Buat thread terlebih dahulu.');
      return;
    }

    if (title.isEmpty || cap.isEmpty) {
      Get.snackbar('Perhatian', 'Judul dan caption postingan wajib diisi!');
      return;
    }

    try {
      isLoading.value = true;
      final newPost = await ApiService.createPost(
        title: title,
        caption: cap,
        mediaType: selectedMediaType.value,
        mediaUrl: selectedMediaType.value != 'Teks' ? link : '',
        threadId: selectedThreadId.value,
      );

      await homeC.fetchData(); // Refresh feed di Beranda
      Get.back(result: newPost);
    } catch (e) {
      Get.snackbar('Gagal', e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    captionController.dispose();
    linkController.dispose();
    super.onClose();
  }
}

// --- CONTROLLER UNTUK CREATE THREAD ---
class CreateThreadController extends GetxController {
  final HomeController homeC = Get.find<HomeController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController captionController = TextEditingController();

  var isLoading = false.obs;
  var selectedBoard = 'Gallery'.obs;
  final List<String> boards = ['Gallery', 'Asking', 'Info'];

  void inisialisasi(String? initialBoard) {
    selectedBoard.value = initialBoard ?? 'Gallery';
  }

  void ubahBoard(String b) => selectedBoard.value = b;

  Future<void> buatThreadBaru(BuildContext context) async {
    final rawName = nameController.text.trim().replaceAll(' ', '_').toLowerCase();
    final cap = captionController.text.trim();

    if (rawName.isEmpty || cap.isEmpty) {
      Get.snackbar('Perhatian', 'Nama thread dan deskripsi thread wajib diisi!');
      return;
    }

    try {
      isLoading.value = true;
      final newThread = await ApiService.createThread(
        name: rawName,
        boardType: selectedBoard.value,
        description: cap,
      );

      await homeC.fetchData(); // Refresh daftar thread di Beranda
      Get.back(result: newThread);
    } catch (e) {
      Get.snackbar('Gagal', e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    captionController.dispose();
    super.onClose();
  }
}