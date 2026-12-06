// lib/presentation/controllers/auth_controller.dart
import 'package:get/get.dart';
import '../../data/api_service.dart';

class AuthController extends GetxController {
  // --- State Login ---
  var obscurePassword = true.obs;
  var errorMessage = ''.obs;
  var isLoading = false.obs;

  var isLoggedIn = false.obs;
  var loggedInUserId = 0.obs;
  var loggedInUser = ''.obs;
  var loggedInEmail = ''.obs;
  var userBio = ''.obs;
  var userPortfolio = ''.obs;
  var userTopics = <String>[].obs;

  // --- State Registrasi ---
  var registerStep = 0.obs;
  var obscureConfirm = true.obs;
  var chosenTopics = <String>[].obs;
  var registerError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    cekSesiLogin();
  }

  // Cek apakah user sebelumnya sudah login (token tersimpan di HP)
  Future<void> cekSesiLogin() async {
    final token = await ApiService.getToken();
    final savedUser = await ApiService.getSavedUser();
    if (token != null && savedUser != null) {
      isLoggedIn.value = true;
      loggedInUserId.value = savedUser['id'] ?? 0;
      loggedInUser.value = savedUser['username'] ?? '';
      loggedInEmail.value = savedUser['email'] ?? '';
      userBio.value = savedUser['bio'] ?? '';
      userPortfolio.value = savedUser['portfolioLink'] ?? '';
      userTopics.value = List<String>.from(savedUser['topics'] ?? []);
    }
  }

  void togglePasswordVisibility() => obscurePassword.value = !obscurePassword.value;
  void toggleConfirmVisibility() => obscureConfirm.value = !obscureConfirm.value;

  String? validasiPassword(String pass) {
    if (pass.length < 8) return 'Password kurang dari 8 digit!';
    if (!pass.contains(RegExp(r'[A-Z]'))) return 'Password harus memiliki minimal 1 huruf kapital!';
    if (!pass.contains(RegExp(r'[a-z]'))) return 'Password harus memiliki minimal 1 huruf kecil!';
    if (!pass.contains(RegExp(r'[0-9]'))) return 'Password harus memiliki minimal 1 angka!';
    return null;
  }

  String? validasiUsername(String user) {
    if (user.isEmpty) return 'Username tidak boleh kosong!';
    if (user.contains(' ')) return 'Username tidak boleh mengandung spasi!';
    if (user != user.toLowerCase()) return 'Username tidak boleh memakai huruf kapital!';
    if (!RegExp(r'^[a-z0-9_.]+$').hasMatch(user)) {
      return 'Username hanya boleh berisi huruf kecil, angka, titik, atau underscore!';
    }
    return null;
  }

  // --- LOGIN VIA REST API ---
  Future<void> prosesLogin(String userInput, String passInput) async {
    if (userInput.isEmpty) {
      errorMessage.value = 'Username atau Email tidak boleh kosong!';
      return;
    }

    String? passError = validasiPassword(passInput);
    if (passError != null) {
      errorMessage.value = passError;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final res = await ApiService.login(userInput.trim(), passInput);
      final user = res['user'];
      await ApiService.saveSession(res['token'], user);

      isLoggedIn.value = true;
      loggedInUserId.value = user['id'] ?? 0;
      loggedInUser.value = user['username'] ?? '';
      loggedInEmail.value = user['email'] ?? '';
      userBio.value = user['bio'] ?? '';
      userPortfolio.value = user['portfolioLink'] ?? '';
      userTopics.value = List<String>.from(user['topics'] ?? []);

      Get.back();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // --- STEP REGISTRASI ---
  void lanjutKeTopik(String email, String user, String pass, String confirmPass) {
    if (email.isEmpty || !email.contains('@')) {
      registerError.value = 'Masukkan alamat email yang valid!';
      return;
    }

    String? errorUser = validasiUsername(user);
    if (errorUser != null) {
      registerError.value = errorUser;
      return;
    }

    String? errorPass = validasiPassword(pass);
    if (errorPass != null) {
      registerError.value = errorPass;
      return;
    }

    if (pass != confirmPass) {
      registerError.value = 'Konfirmasi password tidak cocok!';
      return;
    }

    registerError.value = '';
    registerStep.value = 1;
  }

  void toggleTopicSelection(String topic) {
    if (chosenTopics.contains(topic)) {
      chosenTopics.remove(topic);
    } else {
      chosenTopics.add(topic);
    }
  }

  void lanjutKeFotoProfil() {
    if (chosenTopics.isEmpty) {
      registerError.value = 'Pilih minimal 1 topik yang kamu minati!';
      return;
    }
    registerError.value = '';
    registerStep.value = 2;
  }

  // --- REGISTER VIA REST API ---
  Future<void> selesaikanRegistrasi(String email, String user, String pass) async {
    try {
      isLoading.value = true;
      registerError.value = '';

      final res = await ApiService.register(
        email: email.trim(),
        username: user.trim().toLowerCase(),
        password: pass,
        topics: List<String>.from(chosenTopics),
      );

      final userData = res['user'];
      await ApiService.saveSession(res['token'], userData);

      isLoggedIn.value = true;
      loggedInUserId.value = userData['id'] ?? 0;
      loggedInUser.value = userData['username'] ?? '';
      loggedInEmail.value = userData['email'] ?? '';
      userTopics.value = List<String>.from(userData['topics'] ?? []);

      resetRegisterState();
      Get.back(); // Tutup RegisterPage
      Get.back(); // Tutup LoginPage (kembali ke Home)
    } catch (e) {
      registerError.value = e.toString().replaceAll('Exception: ', '');
      registerStep.value = 0; // Kembali ke step 0 agar pesan error terlihat
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await ApiService.clearSession();
    isLoggedIn.value = false;
    loggedInUserId.value = 0;
    loggedInUser.value = '';
    loggedInEmail.value = '';
    userBio.value = '';
    userPortfolio.value = '';
    userTopics.clear();
  }

  void resetRegisterState() {
    registerStep.value = 0;
    chosenTopics.clear();
    registerError.value = '';
    obscureConfirm.value = true;
  }
}