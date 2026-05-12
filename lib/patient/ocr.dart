import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';  // For clipboard
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OCRCameraPage extends StatefulWidget {
  const OCRCameraPage({Key? key}) : super(key: key);

  @override
  State<OCRCameraPage> createState() => _OCRCameraPageState();
}

class _OCRCameraPageState extends State<OCRCameraPage> with TickerProviderStateMixin {
  late CameraController _controller;
  late List<CameraDescription> cameras;
  late FlutterTts flutterTts;
  String detectedText = "";
  bool isLoading = false;
  bool _isTtsInitialized = false;

  @override
  void initState() {
    super.initState();
    flutterTts = FlutterTts();
    initTts();
    initCamera();
  }

  Future<void> initTts() async {
    await flutterTts.setLanguage("en-IN");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);

    // Handle iOS voices
    if (Platform.isIOS) {
      var voices = await flutterTts.getVoices;
      var enVoices = voices.where((voice) => voice.contains("en")).toList();
      if (enVoices.isNotEmpty) {
        await flutterTts.setVoice({"name": enVoices.first});
      }
    }

    setState(() => _isTtsInitialized = true);
  }

  Future<void> initCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No cameras available")),
          );
        }
        return;
      }
      _controller = CameraController(cameras[0], ResolutionPreset.max);  // Higher res for better OCR
      await _controller.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Camera init failed: $e")),
        );
      }
    }
  }

  Future<void> captureAndDetect() async {
    if (!_controller.value.isInitialized) return;

    setState(() => isLoading = true);

    try {
      // Focus before capture
      await _controller.setFocusMode(FocusMode.auto);
      await Future.delayed(const Duration(milliseconds: 500));  // Stabilize

      XFile image = await _controller.takePicture();

      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null || url.isEmpty) {
        throw Exception("Backend URL not set. Please configure in settings.");
      }

      var request = http.MultipartRequest('POST', Uri.parse('$url/detect_text/'));

      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();
      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      var responseData = await response.stream.bytesToString();
      var jsonData = json.decode(responseData);

      if (jsonData['status'] == 'ok') {
        detectedText = jsonData['text'] ?? "";
        double confidence = (jsonData['confidence'] ?? 0.0).toDouble();
        if (confidence < 0.7 && detectedText.isNotEmpty) {
          // Optional: Warn low confidence
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Low confidence ($confidence)—consider retaking photo.')),
          );
        }
        if (detectedText.isNotEmpty && _isTtsInitialized) {
          await speakText(detectedText);
        }
        _showTextModal(detectedText);  // Show modal
        if (mounted) setState(() {});
      } else {
        throw Exception(jsonData['message'] ?? "Unknown error");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> speakText(String text) async {
    if (!_isTtsInitialized || text.isEmpty) return;
    await flutterTts.stop(); // Stop any ongoing speech

    // For paragraph flow: Slow rate, let punctuation guide pauses
    await flutterTts.setSpeechRate(0.45);  // Slightly slower for natural reading
    await flutterTts.speak(text);
  }

  void _showTextModal(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Detected Text (Paragraph)'),
          content: SingleChildScrollView(
            child: _buildParagraphText(text),  // Use paragraph widget
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard!')),
                );
                Navigator.pop(context);
              },
              child: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() async {
    await _controller.dispose();
    await flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("OCR Camera with Voice"),
        actions: [
          if (detectedText.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: detectedText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied!')),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,  // More space for camera
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: CameraPreview(_controller),
                  ),
                  // Optional: Text overlay on camera (faint, for live feel)
                  if (detectedText.isNotEmpty)
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.black54,
                        child: Text(
                          detectedText.length > 100 ? '${detectedText.substring(0, 100)}...' : detectedText,
                          style: const TextStyle(color: Colors.white, fontSize: 14, shadows: [
                            Shadow(offset: Offset(1, 1), blurRadius: 2, color: Colors.black),
                          ]),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Processing...'),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : captureAndDetect,
                icon: const Icon(Icons.camera_alt),
                label: Text(isLoading ? 'Processing...' : 'Capture & Read Text'),
              ),
            ),
            const Divider(),  // Separator
            Expanded(
              flex: 2,
              child: Card(  // Card for better visibility
                margin: const EdgeInsets.all(12.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detected Text:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: _buildParagraphText(detectedText),  // Use paragraph widget
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Simplified: Plain paragraph text for natural reading
  Widget _buildParagraphText(String text) {
    if (text.isEmpty) {
      return const Text(
        'Point camera at text and tap Capture...',
        style: TextStyle(fontSize: 16, color: Colors.grey),
        textAlign: TextAlign.center,
      );
    }

    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        height: 1.6,  // Increased line height for paragraph feel
      ),
      textAlign: TextAlign.justify,  // Justified for book-like flow
      softWrap: true,
    );
  }
}