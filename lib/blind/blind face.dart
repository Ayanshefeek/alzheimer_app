// import 'dart:convert';
// import 'dart:io';
// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   final cameras = await availableCameras();
//   runApp(BlindDetectionApp(camera: cameras.first));
// }
//
// class BlindDetectionApp extends StatelessWidget {
//   final CameraDescription camera;
//
//   const BlindDetectionApp({super.key, required this.camera});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: "Blind Assistant",
//       home: BlindDetectionPage_new_new(camera: camera),
//     );
//   }
// }
//
// class BlindDetectionPage_new_new extends StatefulWidget {
//   final CameraDescription camera;
//
//   const BlindDetectionPage_new_new({super.key, required this.camera});
//
//   @override
//   State<BlindDetectionPage_new_new> createState() => _BlindDetectionPage_new_newState();
// }
//
// class _BlindDetectionPage_new_newState extends State<BlindDetectionPage_new_new> {
//   late CameraController _controller;
//   late Future<void> _initializeControllerFuture;
//
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _tts = FlutterTts();
//
//   bool _speechReady = false;
//   bool _isCapturing = false;
//
//   String _lastWords = "Say face, detect, currency or read text";
//
//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//     _initSpeech();
//     _initTTS();
//     _requestPermissions();
//   }
//
//   // ---------------- PERMISSIONS ----------------
//
//   Future<void> _requestPermissions() async {
//     await Permission.camera.request();
//     await Permission.microphone.request();
//     await Permission.storage.request();
//   }
//
//   // ---------------- CAMERA ----------------
//
//   void _initCamera() {
//     _controller = CameraController(widget.camera, ResolutionPreset.high);
//     _initializeControllerFuture = _controller.initialize();
//   }
//
//   // ---------------- TEXT TO SPEECH ----------------
//
//   void _initTTS() async {
//     await _tts.setLanguage("en-US");
//     await _tts.setSpeechRate(0.5);
//   }
//
//   // ---------------- SPEECH ----------------
//
//   void _initSpeech() async {
//     bool available = await _speech.initialize(
//       onStatus: (status) {
//         if (status == "done" || status == "notListening") {
//           _startListening();
//         }
//       },
//     );
//
//     if (available) {
//       setState(() {
//         _speechReady = true;
//       });
//
//       _startListening();
//     }
//   }
//
//   void _startListening() {
//     if (!_speechReady || _speech.isListening) return;
//
//     _speech.listen(
//       listenMode: stt.ListenMode.dictation,
//       localeId: "en_US",
//       partialResults: true,
//       onResult: (result) {
//         String command = result.recognizedWords.toLowerCase();
//
//         setState(() {
//           _lastWords = command;
//         });
//
//         if (_isCapturing) return;
//
//         if (command.contains("face")) {
//           _captureImage("face");
//         } else if (command.contains("detect") || command.contains("object")) {
//           _captureImage("object");
//         } else if (command.contains("currency") || command.contains("money")) {
//           _captureImage("currency");
//         } else if (command.contains("read") ||
//             command.contains("text") ||
//             command.contains("ocr")) {
//           _captureImage("ocr");
//         }
//       },
//     );
//   }
//
//   // ---------------- CAPTURE IMAGE ----------------
//
//   Future<void> _captureImage(String type) async {
//     if (_isCapturing) return;
//
//     setState(() {
//       _isCapturing = true;
//       _lastWords = "Capturing image for $type";
//     });
//
//     await _tts.speak("Capturing image for $type");
//
//     try {
//       await _initializeControllerFuture;
//
//       final file = await _controller.takePicture();
//       File image = File(file.path);
//
//       if (type == "ocr") {
//         await _performOCR(image);
//       } else {
//         await _sendToServer(image, type);
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Capture failed");
//     }
//
//     setState(() {
//       _isCapturing = false;
//     });
//   }
//
//   // ---------------- OCR ----------------
//
//   Future<void> _performOCR(File image) async {
//     try {
//       final textRecognizer = TextRecognizer();
//       final inputImage = InputImage.fromFile(image);
//
//       final result = await textRecognizer.processImage(inputImage);
//
//       String text = result.text.trim();
//
//       if (text.isEmpty) {
//         await _tts.speak("No text detected");
//       } else {
//         await _tts.speak(text);
//       }
//
//       textRecognizer.close();
//     } catch (e) {
//       await _tts.speak("OCR failed");
//     }
//   }
//
//   // ---------------- API HIT ----------------
//
//   Future<void> _sendToServer(File image, String type) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//
//       String? url = sh.getString("url");
//       String? lid = sh.getString("lid");
//
//       if (url == null || lid == null) {
//         await _tts.speak("Server not configured");
//         return;
//       }
//
//       String endpoint = "";
//
//       if (type == "face") {
//         endpoint = "$url/user_view_face_detect_new/";
//       } else if (type == "object") {
//         endpoint = "$url/blind_detect_image/";
//       } else if (type == "currency") {
//         endpoint = "$url/blind_currency_detect/";
//       }
//
//       var request = http.MultipartRequest("POST", Uri.parse(endpoint));
//
//       request.fields["lid"] = lid;
//
//       request.files.add(
//         await http.MultipartFile.fromPath("image", image.path),
//       );
//
//       var response = await request.send();
//
//       var responseData = await response.stream.bytesToString();
//
//       var jsonData = json.decode(responseData);
//
//       if (jsonData["status"] == "ok") {
//         await _tts.speak(jsonData["obj"].toString());
//       } else {
//         await _tts.speak("Detection failed");
//       }
//     } catch (e) {
//       await _tts.speak("Server error");
//     }
//   }
//
//   // ---------------- UI ----------------
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _speech.stop();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: FutureBuilder(
//         future: _initializeControllerFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.done) {
//             return Stack(
//               children: [
//                 CameraPreview(_controller),
//                 Positioned(
//                   bottom: 40,
//                   left: 20,
//                   right: 20,
//                   child: Container(
//                     padding: const EdgeInsets.all(16),
//                     color: Colors.black54,
//                     child: Text(
//                       _lastWords,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                       ),
//                     ),
//                   ),
//                 )
//               ],
//             );
//           }
//
//           return const Center(
//             child: CircularProgressIndicator(color: Colors.white),
//           );
//         },
//       ),
//     );
//   }
// }





import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  runApp(BlindDetectionApp(camera: cameras.first));
}

class BlindDetectionApp extends StatelessWidget {
  final CameraDescription camera;
  const BlindDetectionApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Blind Assistant",
      home: BlindDetectionPage_new(camera: camera),
    );
  }
}

class BlindDetectionPage_new extends StatefulWidget {
  final CameraDescription camera;
  const BlindDetectionPage_new({super.key, required this.camera});

  @override
  State<BlindDetectionPage_new> createState() => _BlindDetectionPage_newState();
}

class _BlindDetectionPage_newState extends State<BlindDetectionPage_new> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _speechReady = false;
  bool _isCapturing = false;

  String _lastWords = "Say face, OCR";

  @override
  void initState() {
    super.initState();
    _initCamera();
    _initSpeech();
    _initTTS();
    _requestPermissions();
  }

  // ---------------- PERMISSIONS ----------------
  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.microphone.request();
    await Permission.storage.request();
  }

  // ---------------- CAMERA ----------------
  void _initCamera() {
    _controller = CameraController(widget.camera, ResolutionPreset.high);
    _initializeControllerFuture = _controller.initialize();
  }

  // ---------------- TTS ----------------
  void _initTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
  }

  // ---------------- SPEECH ----------------
  void _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        // Always restart listening
        if (status == 'done' || status == 'notListening') {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _startListening();
          });
        }
      },
      onError: (error) {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) _startListening();
        });
      },
    );

    if (available) {
      setState(() => _speechReady = true);
      _startListening();
    }
  }

  void _startListening() {
    if (!_speechReady || _speech.isListening) return;

    _speech.listen(
      listenFor: const Duration(minutes: 2),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      localeId: "en_US",
      listenMode: stt.ListenMode.dictation,
      onResult: (result) {
        // Only use final result to avoid partial command triggers
        if (!result.finalResult) return;

        String command = result.recognizedWords.toLowerCase().trim();
        setState(() => _lastWords = command);

        _processCommand(command);
      },
    );
  }

  // ---------------- PROCESS COMMANDS ----------------
  void _processCommand(String command) {
    if (_isCapturing) return;

    if (command.contains("face")) {
      _captureImage("face");
    } else if (command.contains("detect") || command.contains("object")) {
      _captureImage("object");
    } else if (command.contains("currency") || command.contains("money")) {
      _captureImage("currency");
    } else if (command.contains("read") ||
        command.contains("text") ||
        command.contains("ocr")) {
      _captureImage("ocr");
    } else {
      _tts.speak("Command not recognized");
    }
  }

  // ---------------- CAPTURE IMAGE ----------------
  Future<void> _captureImage(String type) async {
    _isCapturing = true;
    setState(() => _lastWords = "Capturing $type...");

    await _tts.speak("Capturing $type");

    try {
      await _initializeControllerFuture;
      XFile file = await _controller.takePicture();
      File image = File(file.path);

      if (type == "ocr") {
        await _performOCR(image);
      } else {
        await _sendToServer(image, type);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Capture failed: $e");
      await _tts.speak("Capture failed");
    } finally {
      _isCapturing = false;
      // Restart listening immediately
      _startListening();
    }
  }

  // ---------------- OCR ----------------
  Future<void> _performOCR(File image) async {
    try {
      final textRecognizer = TextRecognizer();
      final inputImage = InputImage.fromFile(image);
      final result = await textRecognizer.processImage(inputImage);
      String text = result.text.trim();

      if (text.isEmpty) {
        await _tts.speak("No text detected");
      } else {
        await _tts.speak("Detected text is: $text");
      }
      textRecognizer.close();
    } catch (e) {
      await _tts.speak("OCR failed");
    }
  }

  // ---------------- API HIT ----------------
  Future<void> _sendToServer(File image, String type) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString("url");
      String? lid = sh.getString("lid");

      if (url == null || lid == null) {
        await _tts.speak("Server not configured");
        return;
      }

      String endpoint = "";
      if (type == "face") endpoint = "$url/user_view_face_detect_new/";
      if (type == "object") endpoint = "$url/blind_detect_image/";
      if (type == "currency") endpoint = "$url/blind_currency_detect/";

      var request = http.MultipartRequest("POST", Uri.parse(endpoint));
      request.fields["lid"] = lid;
      request.files.add(await http.MultipartFile.fromPath("image", image.path));

      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      var jsonData = json.decode(respStr);

      if (jsonData["status"] == "ok") {
        await _tts.speak(jsonData["obj"].toString());
      } else {
        await _tts.speak("Detection failed");
      }
    } catch (e) {
      await _tts.speak("Server error");
    }
  }

  // ---------------- UI ----------------
  @override
  void dispose() {
    _controller.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                CameraPreview(_controller),
                Positioned(
                  bottom: 40,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.black54,
                    child: Text(
                      _lastWords,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ],
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
      ),
    );
  }
}