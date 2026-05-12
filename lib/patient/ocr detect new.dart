import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AutoOCRReaderPage extends StatefulWidget {
  const AutoOCRReaderPage({Key? key}) : super(key: key);

  @override
  State<AutoOCRReaderPage> createState() => _AutoOCRReaderPageState();
}

class _AutoOCRReaderPageState extends State<AutoOCRReaderPage> {
  CameraController? controller;
  late FlutterTts flutterTts;
  Timer? timer;
  bool isProcessing = false;
  String lastText = "";

  @override
  void initState() {
    super.initState();
    flutterTts = FlutterTts();
    initTTS();  // Improved: Initialize TTS properly on startup
    initCamera();
  }

  Future<void> initTTS() async {
    // Set default settings; will override per language as needed
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    // Enable completion callback if needed for sequencing
    await flutterTts.awaitSpeakCompletion(true);
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    controller = CameraController(
      cameras.first,
      ResolutionPreset.veryHigh,  // Improved: Even higher resolution for better OCR accuracy (use 'high' if performance issues)
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,  // Ensure JPEG format
    );
    await controller!.initialize();
    setState(() {});
    startAutoOCR();
  }

  void startAutoOCR() {
    timer = Timer.periodic(const Duration(seconds: 5), (_) {  // Improved: Slower interval to reduce noise and server load
      if (!isProcessing) scanFrame();
    });
  }

  Future<void> scanFrame() async {
    try {
      isProcessing = true;

      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null) return;

      // Fixed: takePicture() has no 'quality', 'maxWidth', or 'maxHeight' parameters; quality controlled via ResolutionPreset
      XFile photo = await controller!.takePicture();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$url/auto_ocr_only_detect/'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('image', photo.path),
      );

      var response = await request.send();
      var body = await response.stream.bytesToString();
      var jsonData = json.decode(body);

      if (jsonData['status'] == 'ok') {
        String text = jsonData['speech'];
        String detectedLang = jsonData['language'] ?? 'en';  // Improved: Use detected language for TTS
        double confidence = jsonData['confidence']?.toDouble() ?? 0;  // Improved: Use confidence from backend

        // Improved: Avoid repeats + skip low-confidence reads
        if (text.isNotEmpty && text != lastText && confidence > 50) {  // Tune threshold as needed
          lastText = text;
          speak(text, detectedLang);
        }
      }
    } catch (e) {
      debugPrint(e.toString());
      // Optional: Add retry logic here if needed
    } finally {
      isProcessing = false;
    }
  }

  Future<void> speak(String text, String langCode) async {
    // Improved: Dynamically set language based on detection (e.g., 'en' -> 'en-IN', 'hi' -> 'hi-IN')
    String ttsLang = '$langCode-IN';  // Assuming Indian variant; adjust mapping if needed for other regions
    await flutterTts.setLanguage(ttsLang);
    await flutterTts.speak(text);
  }

  @override
  void dispose() {
    timer?.cancel();
    controller?.dispose();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Auto OCR Reader")),
      body: CameraPreview(controller!),
    );
  }
}