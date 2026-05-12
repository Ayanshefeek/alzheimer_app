// import 'dart:convert';
// import 'dart:io';
// import 'dart:async';   // <<< ADDED
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_contacts/flutter_contacts.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// // GOOGLE ML KIT OCR
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
//
// import 'login.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   final cameras = await availableCameras();
//   final firstCamera = cameras.first;
//
//   runApp(BlindDetectionApp(camera: firstCamera));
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
//       title: 'Blind Detection',
//       theme: ThemeData(
//         primaryColor: const Color(0xFF6C63FF),
//         useMaterial3: true,
//       ),
//       home: BlindDetectionPage(camera: camera),
//     );
//   }
// }
//
// class BlindDetectionPage extends StatefulWidget {
//   final CameraDescription camera;
//
//   const BlindDetectionPage({super.key, required this.camera});
//
//   @override
//   _BlindDetectionPageState createState() => _BlindDetectionPageState();
// }
//
// class _BlindDetectionPageState extends State<BlindDetectionPage> {
//   late CameraController _controller;
//   late Future<void> _initializeControllerFuture;
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _flutterTts = FlutterTts();
//
//   bool _isListening = false;
//   bool _speechInitialized = false;
//   bool _isCapturing = false;
//   bool _showStatus = true;
//   bool _listening = false;
//   bool _autoSpeak = true;
//   bool _permissionDenied = false;
//
//   String _lastWords = '';
//   String? _blindId;
//   String _last = 'Waiting for SMS...';
//
//   int _lastMsgId = 1; // <<< ADDED (track last message ID)
//
//   static const MethodChannel _methodChannel =
//   MethodChannel('com.example.sms_notification_reader/channel');
//   static const EventChannel _eventChannel =
//   EventChannel('com.example.sms_notification_reader/events');
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBlindId();
//     _initializeCamera();
//     _initSpeech();
//     _initTTS();
//     _requestAndStart();
//
//     // <<< ADDED — CHECK FOR NEW SERVER MESSAGES EVERY 3 SECONDS
//     Timer.periodic(const Duration(seconds: 3), (timer) {
//       _checkForMessages();
//     });
//   }
//
//   // ------------------- CHECK SERVER MESSAGES --------------------
//   Future<void> _checkForMessages() async {
//     if (_blindId == null) return;
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) return;
//
//       final response = await http.post(
//         Uri.parse("$url/blind_view_message/"),
//         body: {
//           "nid": _lastMsgId.toString(),
//           "blind_id": _blindId!,
//         },
//       );
//
//       final data = json.decode(response.body);
//
//       // If message exists
//       if (data["status"] == "ok" && data["obj"] != null) {
//         String msg = data["obj"].toString();
//         int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;
//
//         await _flutterTts.speak(msg);
//
//         // Update last message ID from server
//         _lastMsgId = newId + 1;
//       }
//
//     } catch (e) {
//       // ignore errors to avoid crash
//     }
//   }
//
//
//   // ------------------- SMS Reading --------------------
//
//   Future<void> _speakSms(String address, String body) async {
//     if (!_autoSpeak) return;
//     try {
//       String name = await _fetchContactName(address);
//       String message = "New SMS from $name. Message: $body";
//       await _flutterTts.speak(message);
//     } catch (e) {}
//   }
//
//   Future<String> _fetchContactName(String address) async {
//     try {
//       if (!await FlutterContacts.requestPermission(readonly: true)) {
//         setState(() => _permissionDenied = true);
//         return address;
//       }
//       final contacts = await FlutterContacts.getContacts(withProperties: true);
//       for (var contact in contacts) {
//         print(contact.phones);
//         for (var phone in contact.phones) {
//           String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
//           String normalizedAddress =
//           address.replaceAll(RegExp(r'[\s\-\+]'), '');
//           if (normalizedPhone.endsWith(normalizedAddress) ||
//               normalizedAddress.endsWith(normalizedPhone)) {
//             return contact.displayName;
//           }
//         }
//       }
//       return address;
//     } catch (e) {
//       return address;
//     }
//   }
//
//   Future<void> _requestAndStart() async {
//     await Permission.sms.request();
//     await Permission.audio.request();
//     await Permission.contacts.request();
//
//     try {
//       await _methodChannel.invokeMethod('startSmsListener');
//       if (!_listening) {
//         _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
//           if (event is Map) {
//             final address = event['address']?.toString() ?? 'Unknown';
//             final body = event['body']?.toString() ?? '';
//             setState(() => _last = 'From: $address\nMessage: $body');
//             await _speakSms(address, body);
//           }
//         });
//       }
//       setState(() => _listening = true);
//     } on PlatformException catch (e) {
//       setState(() => _last = 'Failed to start listener: ${e.message}');
//     }
//   }
//
//   // ------------------- Initialization --------------------
//
//   Future<void> _loadBlindId() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     setState(() => _blindId = sh.getString('blind_id'));
//   }
//
//   void _initializeCamera() {
//     _controller = CameraController(widget.camera, ResolutionPreset.high);
//     _initializeControllerFuture = _controller.initialize().then((_) {
//       if (!mounted) return;
//       setState(() {});
//     });
//   }
//
//   void _initTTS() async {
//     await _flutterTts.setLanguage("en-US");
//     await _flutterTts.setPitch(1.0);
//     await _flutterTts.setSpeechRate(0.5);
//   }
//
//   void _initSpeech() async {
//     bool available = await _speech.initialize(
//       onStatus: (status) {
//         setState(() => _isListening = status == 'listening');
//         if (status == 'done' || status == 'notListening') {
//           Future.delayed(const Duration(milliseconds: 100), () {
//             if (mounted) _startListening();
//           });
//         }
//       },
//       onError: (error) {
//         Future.delayed(const Duration(seconds: 2), () {
//           if (mounted) _startListening();
//         });
//       },
//     );
//     if (available) {
//       setState(() => _speechInitialized = true);
//       _startListening();
//     }
//   }
//
//   // ------------------- Listening & Commands --------------------
//
//   void _startListening() {
//     if (!_speechInitialized || _speech.isListening) return;
//
//     _speech.listen(
//       onResult: (result) {
//         setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());
//
//         if (!_isCapturing) {
//           if (_lastWords.contains('detect')) {
//             _captureAndSendImage('object');
//           } else if (_lastWords.contains('currency')) {
//             _captureAndSendImage('currency');
//           } else if (_lastWords.contains('face')) {
//             _captureAndSendImage('face');
//           } else if (_lastWords.contains('ocr')) {
//             _captureAndSendImage('ocr');
//           }
//         }
//       },
//       listenFor: const Duration(minutes: 1),
//       pauseFor: const Duration(seconds: 3),
//       partialResults: true,
//       localeId: 'en_US',
//       cancelOnError: true,
//       listenMode: stt.ListenMode.dictation,
//     );
//   }
//
//   // ------------------- Image Capture --------------------
//
//   Future<void> _captureAndSendImage(String type) async {
//     if (_isCapturing) return;
//
//     setState(() {
//       _isCapturing = true;
//       _showStatus = true;
//       _lastWords = 'Capturing image for $type...';
//     });
//
//     await _flutterTts.speak("Capturing image for $type");
//
//     try {
//       await _initializeControllerFuture;
//       XFile imageFile = await _controller.takePicture();
//       File image = File(imageFile.path);
//
//       if (type == 'ocr') {
//         await _performLocalOCR(image);
//       } else {
//         await _sendImageToServer(image, type);
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
//     } finally {
//       setState(() => _isCapturing = false);
//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) _startListening();
//       });
//     }
//   }
//
//   // ------------------- LOCAL OCR (Google ML Kit) --------------------
//
//   Future<void> _performLocalOCR(File image) async {
//     try {
//       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
//       final inputImage = InputImage.fromFile(image);
//
//       final RecognizedText recognizedText =
//       await textRecognizer.processImage(inputImage);
//
//       String extracted = recognizedText.text.trim();
//
//       if (extracted.isEmpty) {
//         await _flutterTts.speak("No text found");
//         Fluttertoast.showToast(
//             msg: "No text detected", backgroundColor: Colors.red);
//       } else {
//         await _flutterTts.speak("Text detected is: $extracted");
//         Fluttertoast.showToast(
//             msg: extracted, backgroundColor: Colors.green);
//       }
//
//       await textRecognizer.close();
//     } catch (e) {
//       Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
//       await _flutterTts.speak("OCR failed");
//     }
//   }
//
//   // ------------------- Server Upload (Object / Face / Currency) --------------------
//
//   Future<void> _sendImageToServer(File image, String type) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) throw Exception('Server URL not found');
//       if (_blindId == null) throw Exception('Blind ID not found');
//
//       String endpoint = '';
//       if (type == 'object') {
//         endpoint = '$url/blind_detect_image/';
//       } else if (type == 'currency') {
//         endpoint = '$url/blind_currency_detect/';
//       } else if (type == 'face') {
//         endpoint = '$url/blind_face_detect/';
//       }
//
//       var request =
//       http.MultipartRequest('POST', Uri.parse(endpoint));
//
//       request.fields['blind_id'] = _blindId!;
//       request.files.add(await http.MultipartFile.fromPath('image', image.path));
//
//       var response = await request.send();
//       var responseData = await response.stream.bytesToString();
//       var jsonResponse = json.decode(responseData);
//
//       if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
//         String obj = jsonResponse['obj'].toString();
//         await _flutterTts.speak(obj);
//       } else {
//         String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
//         await _flutterTts.speak("Error. $errorMsg");
//       }
//     } catch (e) {
//       await _flutterTts.speak("Failed to send image");
//       throw Exception('Failed to send image: $e');
//     }
//   }
//
//   // ------------------- UI --------------------
//
//   @override
//   void dispose() {
//     _speech.stop();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: ()async{
//         Navigator.push(context, MaterialPageRoute(builder: (context) => MyLoginPage(title: '',)));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         body: Stack(
//           children: [
//             FutureBuilder<void>(
//               future: _initializeControllerFuture,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.done) {
//                   return CameraPreview(_controller);
//                 } else {
//                   return const Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CircularProgressIndicator(color: Colors.white),
//                         SizedBox(height: 20),
//                         Text(
//                           'Initializing Camera...',
//                           style: TextStyle(color: Colors.white, fontSize: 18),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }









import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

// GOOGLE ML KIT OCR
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  final firstCamera = cameras.first;

  runApp(BlindDetectionApp(camera: firstCamera));
}

class BlindDetectionApp extends StatelessWidget {
  final CameraDescription camera;

  const BlindDetectionApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blind Detection',
      theme: ThemeData(
        primaryColor: const Color(0xFF6C63FF),
        useMaterial3: true,
      ),
      home: BlindDetectionPage(camera: camera),
    );
  }
}

class BlindDetectionPage extends StatefulWidget {
  final CameraDescription camera;

  const BlindDetectionPage({super.key, required this.camera});

  @override
  _BlindDetectionPageState createState() => _BlindDetectionPageState();
}

class _BlindDetectionPageState extends State<BlindDetectionPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _speechInitialized = false;
  bool _isCapturing = false;
  bool _showStatus = true;
  bool _listening = false;
  bool _autoSpeak = true;
  bool _permissionDenied = false;

  String _lastWords = '';
  String? _blindId;
  String _last = 'Waiting for SMS...';

  int _lastMsgId = 1; // Track last message ID

  // Cache for contacts to avoid repeated queries
  List<Contact>? _cachedContacts;

  static const MethodChannel _methodChannel =
  MethodChannel('com.example.sms_notification_reader/channel');
  static const EventChannel _eventChannel =
  EventChannel('com.example.sms_notification_reader/events');

  Timer? _messageTimer;

  @override
  void initState() {
    super.initState();
    _loadBlindId();
    _initializeCamera();
    _initSpeech();
    _initTTS();
    _requestAndStart();

    // Check for new server messages every 3 seconds
    _messageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _checkForMessages();
    });
  }

  // ------------------- CHECK SERVER MESSAGES --------------------
  Future<void> _checkForMessages() async {
    if (!mounted || _blindId == null) return;

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null) return;

      final response = await http.post(
        Uri.parse("$url/blind_view_message/"),
        body: {
          "nid": _lastMsgId.toString(),
          "blind_id": _blindId!,
        },
      );

      final data = json.decode(response.body);

      // If message exists
      if (data["status"] == "ok" && data["obj"] != null) {
        String msg = data["obj"].toString();
        int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;

        await _flutterTts.speak(msg);

        // Update last message ID from server
        if (mounted) {
          setState(() {
            _lastMsgId = newId + 1;
          });
        }
      }
    } catch (e) {
      // Ignore errors to avoid crash
    }
  }

  // ------------------- SMS Reading --------------------

  Future<void> _speakSms(String address, String body) async {
    if (!_autoSpeak) return;
    try {
      String name = await _fetchContactName(address);
      String message = "New SMS from $name. Message: $body";
      await _flutterTts.speak(message);
    } catch (e) {}
  }

  Future<String> _fetchContactName(String address) async {
    try {
      if (_permissionDenied) return address;

      if (!await FlutterContacts.requestPermission(readonly: true)) {
        if (mounted) {
          setState(() => _permissionDenied = true);
        }
        return address;
      }

      // Cache contacts if not already loaded
      if (_cachedContacts == null) {
        _cachedContacts = await FlutterContacts.getContacts(withProperties: true);
      }

      final contacts = _cachedContacts!;
      for (var contact in contacts) {
        for (var phone in contact.phones) {
          String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
          String normalizedAddress = address.replaceAll(RegExp(r'[\s\-\+]'), '');
          if (normalizedPhone.endsWith(normalizedAddress) ||
              normalizedAddress.endsWith(normalizedPhone)) {
            return contact.displayName;
          }
        }
      }
      return address;
    } catch (e) {
      return address;
    }
  }

  Future<void> _requestAndStart() async {
    await Permission.sms.request();
    await Permission.audio.request();
    await Permission.contacts.request();

    try {
      await _methodChannel.invokeMethod('startSmsListener');
      if (!_listening) {
        _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
          if (!mounted) return;
          if (event is Map) {
            final address = event['address']?.toString() ?? 'Unknown';
            final body = event['body']?.toString() ?? '';
            if (mounted) {
              setState(() => _last = 'From: $address\nMessage: $body');
            }
            await _speakSms(address, body);
          }
        });
      }
      if (mounted) {
        setState(() => _listening = true);
      }
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() => _last = 'Failed to start listener: ${e.message}');
      }
    }
  }

  // ------------------- Initialization --------------------

  Future<void> _loadBlindId() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _blindId = sh.getString('blind_id'));
    }
  }

  void _initializeCamera() {
    _controller = CameraController(widget.camera, ResolutionPreset.high);
    _initializeControllerFuture = _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  void _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        setState(() => _isListening = status == 'listening');
        if (status == 'done' || status == 'notListening') {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) _startListening();
          });
        }
      },
      onError: (error) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _startListening();
        });
      },
    );
    if (available && mounted) {
      setState(() => _speechInitialized = true);
      _startListening();
    }
  }

  // ------------------- Listening & Commands --------------------

  void _startListening() {
    if (!_speechInitialized || _speech.isListening || !mounted) return;

    _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());

        if (!_isCapturing) {
          if (_lastWords.contains('detect')) {
            _captureAndSendImage('object');
          } else if (_lastWords.contains('currency')) {
            _captureAndSendImage('currency');
          } else if (_lastWords.contains('face')) {
            _captureAndSendImage('face');
          } else if (_lastWords.contains('ocr')) {
            _captureAndSendImage('ocr');
          }
        }
      },
      listenFor: const Duration(minutes: 1),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: 'en_US',
      cancelOnError: true,
      listenMode: stt.ListenMode.dictation,
    );
  }

  // ------------------- Image Capture --------------------

  Future<void> _captureAndSendImage(String type) async {
    if (_isCapturing || !mounted) return;

    if (mounted) {
      setState(() {
        _isCapturing = true;
        _showStatus = true;
        _lastWords = 'Capturing image for $type...';
      });
    }

    await _flutterTts.speak("Capturing image for $type");

    try {
      await _initializeControllerFuture;
      XFile imageFile = await _controller.takePicture();
      File image = File(imageFile.path);

      if (type == 'ocr') {
        await _performLocalOCR(image);
      } else {
        await _sendImageToServer(image, type);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
      if (mounted) {
        setState(() => _lastWords = 'Error during capture: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _startListening();
      });
    }
  }

  // ------------------- LOCAL OCR (Google ML Kit) --------------------

  Future<void> _performLocalOCR(File image) async {
    try {
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFile(image);

      final RecognizedText recognizedText =
      await textRecognizer.processImage(inputImage);

      String extracted = recognizedText.text.trim();

      if (extracted.isEmpty) {
        await _flutterTts.speak("No text found");
        Fluttertoast.showToast(
            msg: "No text detected", backgroundColor: Colors.red);
      } else {
        await _flutterTts.speak("Text detected is: $extracted");
        Fluttertoast.showToast(
            msg: extracted, backgroundColor: Colors.green);
      }

      await textRecognizer.close();
    } catch (e) {
      Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
      await _flutterTts.speak("OCR failed");
    }
  }

  // ------------------- Server Upload (Object / Face / Currency) --------------------

  Future<void> _sendImageToServer(File image, String type) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null) throw Exception('Server URL not found');
      if (_blindId == null) throw Exception('Blind ID not found');

      String endpoint = '';
      if (type == 'object') {
        endpoint = '$url/blind_detect_image/';
      } else if (type == 'currency') {
        endpoint = '$url/blind_currency_detect/';
      } else if (type == 'face') {
        endpoint = '$url/blind_face_detect/';
      }

      var request = http.MultipartRequest('POST', Uri.parse(endpoint));

      request.fields['blind_id'] = _blindId!;
      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
        String obj = jsonResponse['obj'].toString();
        await _flutterTts.speak(obj);
      } else {
        String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
        await _flutterTts.speak("Error. $errorMsg");
      }
    } catch (e) {
      await _flutterTts.speak("Failed to send image");
      throw Exception('Failed to send image: $e');
    }
  }

  // ------------------- UI --------------------

  @override
  void dispose() {
    _messageTimer?.cancel();
    _speech.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return CameraPreview(_controller);
              } else {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 20),
                      Text(
                        'Initializing Camera...',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          // Optional: Add overlay for status if needed
          if (_showStatus)
            Positioned(
              bottom: 50,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _lastWords.isNotEmpty ? _lastWords : _last,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}