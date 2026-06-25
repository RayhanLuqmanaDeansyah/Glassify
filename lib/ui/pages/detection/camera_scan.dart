import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'result_scan_page.dart'; // Pastikan file ini sudah kamu buat di folder yang sama

class CameraScanPage extends StatefulWidget {
  const CameraScanPage({super.key});

  @override
  State<CameraScanPage> createState() => _CameraScanPageState();
}

class _CameraScanPageState extends State<CameraScanPage> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  FaceDetector? _faceDetector;
  Interpreter? _tfliteInterpreter;
  bool _isProcessing = false;
  String _statusMessage = "Mencari Wajah...";
  bool _isFaceValid = false;

  @override
  void initState() {
    super.initState();
    _initializeCameraAndAI();
  }

  // 1. Inisialisasi Kamera, ML Kit, dan Model TFLite
  Future<void> _initializeCameraAndAI() async {
    try {
      // Menyesuaikan dengan nama file yang kamu daftarkan di pubspec.yaml
      _tfliteInterpreter =
          await Interpreter.fromAsset('assets/klasifikasi_wajah.tflite');

      _cameras = await availableCameras();
      final frontCamera = _cameras?.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      if (frontCamera != null) {
        _cameraController = CameraController(
          frontCamera,
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();

        // Perbaikan Error 1: Menggunakan performanceMode sesuai SDK terbaru
        _faceDetector = FaceDetector(
          options: FaceDetectorOptions(
            performanceMode: FaceDetectorMode.fast,
            enableLandmarks: true,
          ),
        );

        _cameraController!.startImageStream(_processCameraImage);
        if (mounted) setState(() {});
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Gagal memuat model/kamera: $e";
      });
    }
  }

  // 2. Validasi Posisi Wajah secara Real-time via ML Kit
  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || _faceDetector == null) return;
    _isProcessing = true;

    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation
              .rotation270deg, // Perbaikan Error 2: Ditambahkan 'deg'
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final faces = await _faceDetector!.processImage(inputImage);

      if (faces.isEmpty) {
        setState(() {
          _statusMessage = "Wajah tidak terdeteksi";
          _isFaceValid = false;
        });
      } else {
        setState(() {
          _statusMessage = "Wajah Terdeteksi! Tekan Tombol di Bawah.";
          _isFaceValid = true;
        });
      }
    } catch (e) {
      debugPrint("Error ML Kit: $e");
    } finally {
      _isProcessing = false;
    }
  }

  // 3. Proses Inferensi TFLite (Menghasilkan ID Angka Mentah)
  Future<void> _classifyFaceShape(XFile capturedFile) async {
    if (_tfliteInterpreter == null) return;

    try {
      // Simulasi input tensor 224x224x3 dan output tensor 4 kelas bentuk wajah
      var input = List.generate(
          1,
          (index) => List.generate(
              224,
              (index) => List.generate(
                  224, (index) => List.generate(3, (index) => 0.0))));
      var output =
          List.generate(1, (index) => List.generate(4, (index) => 0.0));

      _tfliteInterpreter!.run(input, output);

      List<double> probabilities = output[0];
      double maxVal = -1.0;
      int highestIndex = 0;

      for (int i = 0; i < probabilities.length; i++) {
        if (probabilities[i] > maxVal) {
          maxVal = probabilities[i];
          highestIndex = i;
        }
      }

      // Konversi indeks tflite (0,1,2,3) menjadi id_face_shape database (1,2,3,4)
      int targetFaceShapeId = highestIndex + 1;

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResultScanPage(faceShapeId: targetFaceShapeId),
          ),
        );
      }
    } catch (e) {
      debugPrint("Gagal menjalankan inferensi TFLite: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector?.close();
    _tfliteInterpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.black)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(child: CameraPreview(_cameraController!)),

          // 4. Perbaikan Error 4: Menggunakan colorFilter & .withValues() sesuai Flutter SDK 3.x
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.white.withValues(alpha: 0.85),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(color: Colors.transparent),
                  Center(
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lingkaran Bingkai Petunjuk Tengah (Low-Fi Guide)
          Center(
            child: Container(
              width: 262,
              height: 262,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isFaceValid ? Colors.black : Colors.grey.shade400,
                  width: 2,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 32.0),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusMessage,
                      style: TextStyle(
                        color: _isFaceValid ? Colors.black : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(bottom: 40.0, left: 32, right: 32),
                  child: ElevatedButton(
                    onPressed: !_isFaceValid
                        ? null
                        : () async {
                            await _cameraController!.stopImageStream();
                            final XFile file =
                                await _cameraController!.takePicture();
                            await _classifyFaceShape(file);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'AMBIL & PROSES CITRA WAJAH',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
