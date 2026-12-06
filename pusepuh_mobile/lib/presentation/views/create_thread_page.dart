// lib/presentation/views/create_thread_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/creation_controllers.dart';

class CreateThreadPage extends StatelessWidget {
  final bool isDarkMode;
  final String loggedInUser;
  final String? initialBoard;

  CreateThreadPage({
    super.key,
    required this.isDarkMode,
    required this.loggedInUser,
    this.initialBoard,
  }) {
    createThreadC.inisialisasi(initialBoard);
  }

  final CreateThreadController createThreadC = Get.put(CreateThreadController());

  Color getBoardColor(String bType) {
    if (bType == 'Asking') return Colors.redAccent;
    if (bType == 'Info') return Colors.amber[700]!;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = isDarkMode ? const Color(0xFF121212) : Colors.white;
    Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[50]!;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;
    Color subTextColor = isDarkMode ? Colors.grey[400]! : Colors.grey[600]!;
    Color borderColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    Color primaryBlue = const Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0.5,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Buat Thread Baru',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 17, color: textColor),
        ),
      ),
      body: SafeArea(
        child: Obx(() => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Pilih Kategori Board', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                const SizedBox(height: 8),
                Row(
                  children: createThreadC.boards.map((b) {
                    bool isSelected = createThreadC.selectedBoard.value == b;
                    Color bColor = getBoardColor(b);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => createThreadC.ubahBoard(b),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? bColor : cardColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isSelected ? bColor : borderColor),
                          ),
                          child: Text(
                            b,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isSelected ? Colors.white : textColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Text('Nama Thread', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                  child: TextField(
                    controller: createThreadC.nameController,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      prefixText: 'p/',
                      prefixStyle: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 14),
                      hintText: 'contoh: umamusume atau kritik_anatomi',
                      hintStyle: TextStyle(color: subTextColor, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Deskripsi Thread', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                  child: TextField(
                    controller: createThreadC.captionController,
                    maxLines: 4,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Jelaskan topik diskusi dan aturan singkat thread ini...',
                      hintStyle: TextStyle(color: subTextColor, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: createThreadC.isLoading.value ? null : () => createThreadC.buatThreadBaru(context),
                    icon: createThreadC.isLoading.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.forum_rounded, size: 20),
                    label: Text(createThreadC.isLoading.value ? 'Menyimpan...' : 'Buat Thread'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            )),
      ),
    );
  }
}