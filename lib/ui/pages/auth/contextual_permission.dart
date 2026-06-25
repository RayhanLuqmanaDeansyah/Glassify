import 'package:flutter/material.dart';
import '../detection/camera_scan.dart'; // Pastikan path-nya sesuai

class ContextualPermissionPage extends StatelessWidget {
  const ContextualPermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Low-Fi Wireframe Illustration Box (Menggantikan Gambar Kompleks)
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200, width: 2),
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // Garis Judul Struktural Low-Fi
              Text(
                'Keamanan Data Wajah Anda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Container(width: 48, height: 3, color: Colors.black),
              ),
              const SizedBox(height: 24),

              // Penjelasan Ringkas Mengenai On-Device Processing ML Kit
              Text(
                'Aplikasi ini membutuhkan akses kamera untuk memindai bentuk wajah secara real-time. Kami menjamin keamanan privasi Anda; seluruh proses pemindaian titik koordinat wajah berjalan sepenuhnya di dalam perangkat (on-device) secara instan tanpa menyimpan gambar mentah di cloud.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Colors.grey.shade600,
                ),
              ),

              const Spacer(),

              // Tombol Aksi Utama: Lanjutkan ke Scan Wajah
              ElevatedButton(
                onPressed: () {
                  // Langsung melompat ke Halaman Kamera Utama
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CameraScanPage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'SAYA MENGERTI, LANJUTKAN',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
