// // import 'dart:convert';
// // import 'dart:io';
// // import 'dart:async';   // <<< ADDED
// // import 'package:flutter/material.dart';
// // import 'package:camera/camera.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_contacts/flutter_contacts.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:speech_to_text/speech_to_text.dart' as stt;
// // import 'package:flutter_tts/flutter_tts.dart';
// // import 'package:permission_handler/permission_handler.dart';
// //
// // // GOOGLE ML KIT OCR
// // import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// //
// // void main() async {
// //   WidgetsFlutterBinding.ensureInitialized();
// //   final cameras = await availableCameras();
// //   final firstCamera = cameras.first;
// //
// //   runApp(BlindDetectionApp(camera: firstCamera));
// // }
// //
// // class BlindDetectionApp extends StatelessWidget {
// //   final CameraDescription camera;
// //
// //   const BlindDetectionApp({super.key, required this.camera});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'Blind Detection',
// //       theme: ThemeData(
// //         primaryColor: const Color(0xFF6C63FF),
// //         useMaterial3: true,
// //       ),
// //       home: BlindDetectionPage(camera: camera),
// //     );
// //   }
// // }
// //
// // class BlindDetectionPage extends StatefulWidget {
// //   final CameraDescription camera;
// //
// //   const BlindDetectionPage({super.key, required this.camera});
// //
// //   @override
// //   _BlindDetectionPageState createState() => _BlindDetectionPageState();
// // }
// //
// // class _BlindDetectionPageState extends State<BlindDetectionPage> {
// //   late CameraController _controller;
// //   late Future<void> _initializeControllerFuture;
// //   final stt.SpeechToText _speech = stt.SpeechToText();
// //   final FlutterTts _flutterTts = FlutterTts();
// //
// //   bool _isListening = false;
// //   bool _speechInitialized = false;
// //   bool _isCapturing = false;
// //   bool _showStatus = true;
// //   bool _listening = false;
// //   bool _autoSpeak = true;
// //   bool _permissionDenied = false;
// //
// //   String _lastWords = '';
// //   String? _blindId;
// //   String _last = 'Waiting for SMS...';
// //
// //   int _lastMsgId = 1; // <<< ADDED (track last message ID)
// //
// //   static const MethodChannel _methodChannel =
// //   MethodChannel('com.example.sms_notification_reader/channel');
// //   static const EventChannel _eventChannel =
// //   EventChannel('com.example.sms_notification_reader/events');
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadBlindId();
// //     _initializeCamera();
// //     _initSpeech();
// //     _initTTS();
// //     _requestAndStart();
// //
// //     // <<< ADDED — CHECK FOR NEW SERVER MESSAGES EVERY 3 SECONDS
// //     Timer.periodic(const Duration(seconds: 3), (timer) {
// //       _checkForMessages();
// //     });
// //   }
// //
// //   // ------------------- CHECK SERVER MESSAGES --------------------
// //   Future<void> _checkForMessages() async {
// //     if (_blindId == null) return;
// //
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String? url = sh.getString('url');
// //       if (url == null) return;
// //
// //       final response = await http.post(
// //         Uri.parse("$url/blind_view_message/"),
// //         body: {
// //           "nid": _lastMsgId.toString(),
// //           "blind_id": _blindId!,
// //         },
// //       );
// //
// //       final data = json.decode(response.body);
// //
// //       // If message exists
// //       if (data["status"] == "ok" && data["obj"] != null) {
// //         String msg = data["obj"].toString();
// //         int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;
// //
// //         await _flutterTts.speak(msg);
// //
// //         // Update last message ID from server
// //         _lastMsgId = newId + 1;
// //       }
// //
// //     } catch (e) {
// //       // ignore errors to avoid crash
// //     }
// //   }
// //
// //
// //   // ------------------- SMS Reading --------------------
// //
// //   Future<void> _speakSms(String address, String body) async {
// //     if (!_autoSpeak) return;
// //     try {
// //       String name = await _fetchContactName(address);
// //       String message = "New SMS from $name. Message: $body";
// //       await _flutterTts.speak(message);
// //     } catch (e) {}
// //   }
// //
// //   Future<String> _fetchContactName(String address) async {
// //     try {
// //       if (!await FlutterContacts.requestPermission(readonly: true)) {
// //         setState(() => _permissionDenied = true);
// //         return address;
// //       }
// //       final contacts = await FlutterContacts.getContacts(withProperties: true);
// //       for (var contact in contacts) {
// //         print(contact.phones);
// //         for (var phone in contact.phones) {
// //           String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
// //           String normalizedAddress =
// //           address.replaceAll(RegExp(r'[\s\-\+]'), '');
// //           if (normalizedPhone.endsWith(normalizedAddress) ||
// //               normalizedAddress.endsWith(normalizedPhone)) {
// //             return contact.displayName;
// //           }
// //         }
// //       }
// //       return address;
// //     } catch (e) {
// //       return address;
// //     }
// //   }
// //
// //   Future<void> _requestAndStart() async {
// //     await Permission.sms.request();
// //     await Permission.audio.request();
// //     await Permission.contacts.request();
// //
// //     try {
// //       await _methodChannel.invokeMethod('startSmsListener');
// //       if (!_listening) {
// //         _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
// //           if (event is Map) {
// //             final address = event['address']?.toString() ?? 'Unknown';
// //             final body = event['body']?.toString() ?? '';
// //             setState(() => _last = 'From: $address\nMessage: $body');
// //             await _speakSms(address, body);
// //           }
// //         });
// //       }
// //       setState(() => _listening = true);
// //     } on PlatformException catch (e) {
// //       setState(() => _last = 'Failed to start listener: ${e.message}');
// //     }
// //   }
// //
// //   // ------------------- Initialization --------------------
// //
// //   Future<void> _loadBlindId() async {
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     setState(() => _blindId = sh.getString('blind_id'));
// //   }
// //
// //   void _initializeCamera() {
// //     _controller = CameraController(widget.camera, ResolutionPreset.high);
// //     _initializeControllerFuture = _controller.initialize().then((_) {
// //       if (!mounted) return;
// //       setState(() {});
// //     });
// //   }
// //
// //   void _initTTS() async {
// //     await _flutterTts.setLanguage("en-US");
// //     await _flutterTts.setPitch(1.0);
// //     await _flutterTts.setSpeechRate(0.5);
// //   }
// //
// //   void _initSpeech() async {
// //     bool available = await _speech.initialize(
// //       onStatus: (status) {
// //         setState(() => _isListening = status == 'listening');
// //         if (status == 'done' || status == 'notListening') {
// //           Future.delayed(const Duration(milliseconds: 100), () {
// //             if (mounted) _startListening();
// //           });
// //         }
// //       },
// //       onError: (error) {
// //         Future.delayed(const Duration(seconds: 2), () {
// //           if (mounted) _startListening();
// //         });
// //       },
// //     );
// //     if (available) {
// //       setState(() => _speechInitialized = true);
// //       _startListening();
// //     }
// //   }
// //
// //   // ------------------- Listening & Commands --------------------
// //
// //   void _startListening() {
// //     if (!_speechInitialized || _speech.isListening) return;
// //
// //     _speech.listen(
// //       onResult: (result) {
// //         setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());
// //
// //         if (!_isCapturing) {
// //           if (_lastWords.contains('detect')) {
// //             _captureAndSendImage('object');
// //           } else if (_lastWords.contains('currency')) {
// //             _captureAndSendImage('currency');
// //           } else if (_lastWords.contains('face')) {
// //             _captureAndSendImage('face');
// //           } else if (_lastWords.contains('ocr')) {
// //             _captureAndSendImage('ocr');
// //           }else if (_lastWords.contains('caption')) {
// //             _captureAndSendImage('caption');
// //           }
// //         }
// //       },
// //       listenFor: const Duration(minutes: 1),
// //       pauseFor: const Duration(seconds: 3),
// //       partialResults: true,
// //       localeId: 'en_US',
// //       cancelOnError: true,
// //       listenMode: stt.ListenMode.dictation,
// //     );
// //   }
// //
// //   // ------------------- Image Capture --------------------
// //
// //   Future<void> _captureAndSendImage(String type) async {
// //     if (_isCapturing) return;
// //
// //     setState(() {
// //       _isCapturing = true;
// //       _showStatus = true;
// //       _lastWords = 'Capturing image for $type...';
// //     });
// //
// //     await _flutterTts.speak("Capturing image for $type");
// //
// //     try {
// //       await _initializeControllerFuture;
// //       XFile imageFile = await _controller.takePicture();
// //       File image = File(imageFile.path);
// //
// //       if (type == 'ocr') {
// //         await _performLocalOCR(image);
// //       } else {
// //         await _sendImageToServer(image, type);
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
// //     } finally {
// //       setState(() => _isCapturing = false);
// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) _startListening();
// //       });
// //     }
// //   }
// //
// //   // ------------------- LOCAL OCR (Google ML Kit) --------------------
// //
// //   Future<void> _performLocalOCR(File image) async {
// //     try {
// //       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
// //       final inputImage = InputImage.fromFile(image);
// //
// //       final RecognizedText recognizedText =
// //       await textRecognizer.processImage(inputImage);
// //
// //       String extracted = recognizedText.text.trim();
// //
// //       if (extracted.isEmpty) {
// //         await _flutterTts.speak("No text found");
// //         Fluttertoast.showToast(
// //             msg: "No text detected", backgroundColor: Colors.red);
// //       } else {
// //         await _flutterTts.speak("Text detected is: $extracted");
// //         Fluttertoast.showToast(
// //             msg: extracted, backgroundColor: Colors.green);
// //       }
// //
// //       await textRecognizer.close();
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
// //       await _flutterTts.speak("OCR failed");
// //     }
// //   }
// //
// //   // ------------------- Server Upload (Object / Face / Currency) --------------------
// //
// //   Future<void> _sendImageToServer(File image, String type) async {
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String? url = sh.getString('url');
// //       if (url == null) throw Exception('Server URL not found');
// //       if (_blindId == null) throw Exception('Blind ID not found');
// //
// //       String endpoint = '';
// //       if (type == 'object') {
// //         endpoint = '$url/blind_detect_image/';
// //       } else if (type == 'currency') {
// //         endpoint = '$url/blind_currency_detect/';
// //       } else if (type == 'face') {
// //         endpoint = '$url/blind_face_detect/';
// //       }else if (type == 'caption') {
// //         endpoint = '$url/blind_caption/';
// //       }
// //
// //       var request =
// //       http.MultipartRequest('POST', Uri.parse(endpoint));
// //
// //       request.fields['blind_id'] = _blindId!;
// //       request.files.add(await http.MultipartFile.fromPath('image', image.path));
// //
// //       var response = await request.send();
// //       var responseData = await response.stream.bytesToString();
// //       var jsonResponse = json.decode(responseData);
// //
// //       if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
// //         String obj = jsonResponse['obj'].toString();
// //         await _flutterTts.speak(obj);
// //       } else {
// //         String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
// //         await _flutterTts.speak("Error. $errorMsg");
// //       }
// //     } catch (e) {
// //       await _flutterTts.speak("Failed to send image");
// //       throw Exception('Failed to send image: $e');
// //     }
// //   }
// //
// //   // ------------------- UI --------------------
// //
// //   @override
// //   void dispose() {
// //     _speech.stop();
// //     _controller.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.black,
// //       body: Stack(
// //         children: [
// //           FutureBuilder<void>(
// //             future: _initializeControllerFuture,
// //             builder: (context, snapshot) {
// //               if (snapshot.connectionState == ConnectionState.done) {
// //                 return CameraPreview(_controller);
// //               } else {
// //                 return const Center(
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: [
// //                       CircularProgressIndicator(color: Colors.white),
// //                       SizedBox(height: 20),
// //                       Text(
// //                         'Initializing Camera...',
// //                         style: TextStyle(color: Colors.white, fontSize: 18),
// //                       ),
// //                     ],
// //                   ),
// //                 );
// //               }
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';
// import 'dart:io';
// import 'dart:async';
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
// import 'package:flutter_gemini/flutter_gemini.dart';
//
// // GOOGLE ML KIT OCR
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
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
//   Gemini? _gemini;
//
//   bool _isListening = false;
//   bool _speechInitialized = false;
//   bool _isCapturing = false;
//   bool _showStatus = true;
//   bool _listening = false;
//   bool _autoSpeak = true;
//   bool _permissionDenied = false;
//
//   // Q&A mode states
//   bool _isQAMode = false;
//   String _historySummary = '';
//   String _conversationContext = '';
//
//   String _lastWords = '';
//   String? _blindId;
//   String _last = 'Waiting for SMS...';
//
//   int _lastMsgId = 1;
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
//     _initializeGemini();
//
//     Timer.periodic(const Duration(seconds: 3), (timer) {
//       _checkForMessages();
//     });
//   }
//
//   Future<void> _initializeGemini() async {
//     try {
//       const apiKey = 'AIzaSyBLJ3Xgs93buwFkgzLf3227RcYpnQF2xms'; // Replace with your actual API key
//       Gemini.init(apiKey: apiKey);
//       await Future.delayed(Duration(milliseconds: 100));
//       _gemini = Gemini.instance;
//       print('Gemini initialized successfully');
//     } catch (e) {
//       print('Error initializing Gemini: $e');
//     }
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
//       if (data["status"] == "ok" && data["obj"] != null) {
//         String msg = data["obj"].toString();
//         int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;
//
//         await _flutterTts.speak(msg);
//         _lastMsgId = newId + 1;
//       }
//     } catch (e) {
//       // ignore errors
//     }
//   }
//
//   // ------------------- GET CAPTIONS FROM SERVER --------------------
//   Future<String> _getCaptionsFromServer() async {
//     if (_blindId == null) {
//       throw Exception('Blind ID not found. Please set your blind ID first.');
//     }
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     if (url == null) {
//       throw Exception('Server URL not configured. Please set your server URL.');
//     }
//
//     try {
//       // First try: Get history from Django server
//       final response = await http.post(
//         Uri.parse("$url/blind_get_history/"),
//         body: {"blind_id": _blindId!},
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//
//         if (data["status"] == "ok") {
//           if (data["history"] != null && data["history"].toString().isNotEmpty) {
//             return data["history"].toString();
//           } else if (data["captions"] != null && data["captions"].toString().isNotEmpty) {
//             return data["captions"].toString();
//           } else if (data["message"] != null && data["message"].toString().isNotEmpty) {
//             return data["message"].toString();
//           } else if (data["obj"] != null && data["obj"].toString().isNotEmpty) {
//             return data["obj"].toString();
//           } else {
//             throw Exception('No activity history found in server response.');
//           }
//         } else {
//           throw Exception('Server returned error: ${data["message"] ?? "Unknown error"}');
//         }
//       } else {
//         throw Exception('Failed to fetch history from server. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error connecting to server: ${e.toString()}');
//     }
//   }
//
//   // ------------------- GENERATE SUMMARY WITH GEMINI --------------------
//   Future<String> _generateSummaryWithGemini(String historyText) async {
//     // If no history text
//     if (historyText.isEmpty) {
//       return "You don't have any recent activity history yet.";
//     }
//
//     // If Gemini is not initialized, create simple summary
//     if (_gemini == null) {
//       return _createSimpleSummary(historyText);
//     }
//
//     try {
//       final prompt = """
//       Analyze this activity history for a visually impaired person and create a comprehensive summary.
//
//       Activity History:
//       $historyText
//
//       Create a detailed summary including:
//       1. Timeline of activities
//       2. Key objects detected
//       3. Patterns or frequent items
//       4. Time periods of activity
//
//       Make the summary clear, descriptive, and useful for answering follow-up questions.
//       Format: Provide a natural spoken summary.
//       """;
//
//       final response = await _gemini!.text(prompt);
//
//       if (response?.output != null && response!.output!.isNotEmpty) {
//         return response.output!;
//       } else {
//         return _createSimpleSummary(historyText);
//       }
//     } catch (e) {
//       print('Gemini summarization error: $e');
//       return _createSimpleSummary(historyText);
//     }
//   }
//
//   String _createSimpleSummary(String historyText) {
//     if (historyText.isEmpty) return "No activity history available.";
//
//     // Count lines and extract some basic info
//     List<String> lines = historyText.split('\n').where((line) => line.trim().isNotEmpty).toList();
//
//     if (lines.isEmpty) return "No activity history available.";
//
//     // Try to extract dates/times
//     String firstActivity = '';
//     String lastActivity = '';
//
//     for (String line in lines) {
//       if (line.contains('-')) {
//         List<String> parts = line.split('-');
//         if (parts.length >= 2) {
//           String timestamp = parts[0].trim();
//           String description = parts[1].trim();
//
//           if (firstActivity.isEmpty) firstActivity = timestamp;
//           lastActivity = timestamp;
//         }
//       }
//     }
//
//     return "You have ${lines.length} activities in your history. " +
//         "${firstActivity.isNotEmpty ? 'First activity at $firstActivity. ' : ''}" +
//         "${lastActivity.isNotEmpty ? 'Last activity at $lastActivity. ' : ''}" +
//         "Say 'ask' again and ask specific questions about your activities.";
//   }
//
//   // ------------------- ANSWER QUESTION BASED ON HISTORY --------------------
//   Future<String> _answerQuestionWithGemini(String question, String history, String summary) async {
//     // If no history
//     if (history.isEmpty) {
//       return "I don't have any activity history to answer your question. Please capture some images first.";
//     }
//
//     // If Gemini is not initialized, give generic answer
//     if (_gemini == null) {
//       return "I can't analyze your question right now. Please try asking about specific objects in your history.";
//     }
//
//     try {
//       final prompt = """
//       You are an assistant for a visually impaired person.
//       You have access to their activity history and a summary of that history.
//
//       ACTIVITY HISTORY:
//       $history
//
//       HISTORY SUMMARY:
//       $summary
//
//       USER'S QUESTION: $question
//
//       Answer the question based ONLY on the activity history provided.
//       If the information is not in the history, say "I don't have information about that in your recent activity history."
//       Keep answers clear, concise, and helpful for someone who cannot see.
//       Speak naturally as if you're talking to the user.
//       """;
//
//       final response = await _gemini!.text(prompt);
//
//       if (response?.output != null && response!.output!.isNotEmpty) {
//         return response.output!;
//       } else {
//         return "I couldn't find an answer to your question in your activity history.";
//       }
//     } catch (e) {
//       print('Gemini Q&A error: $e');
//       return "I'm having trouble analyzing your question right now. Please try again.";
//     }
//   }
//
//   // ------------------- HANDLE ASK COMMAND --------------------
//   Future<void> _handleAskCommand() async {
//     if (_blindId == null) {
//       await _flutterTts.speak("Blind ID not found. Please set your blind ID first.");
//       return;
//     }
//
//     try {
//       await _flutterTts.speak("Getting your activity history from server. Please wait...");
//
//       // 1. Get captions/history from server
//       String historyText = await _getCaptionsFromServer();
//
//       // 2. Check if we got any history
//       if (historyText.isEmpty || historyText.toLowerCase().contains('no history') || historyText.toLowerCase().contains('no activities')) {
//         await _flutterTts.speak("You don't have any activity history yet. Please capture some images first.");
//         return;
//       }
//
//       // 3. Generate summary
//       await _flutterTts.speak("Analyzing your history...");
//       String summary = await _generateSummaryWithGemini(historyText);
//
//       // 4. Store for Q&A
//       setState(() {
//         _historySummary = summary;
//         _conversationContext = historyText;
//         _isQAMode = true;
//       });
//
//       // 5. Speak the summary
//       await _flutterTts.speak("Here's a summary of your recent activity: $summary");
//       await _flutterTts.speak("You can now ask questions about your activity. For example, ask 'What did I capture yesterday?' or 'Did I see any people?' Say 'exit' when done.");
//
//     } catch (e) {
//       String errorMsg = e.toString();
//       await _flutterTts.speak("Error getting history: ${errorMsg.length > 50 ? errorMsg.substring(0, 50) + '...' : errorMsg}");
//       setState(() => _isQAMode = false);
//     }
//   }
//
//   // ------------------- HANDLE QUESTION IN Q&A MODE --------------------
//   Future<void> _handleQuestion(String question) async {
//     if (!_isQAMode || _historySummary.isEmpty || _conversationContext.isEmpty) {
//       await _flutterTts.speak("Please say 'ask' first to get your activity summary.");
//       return;
//     }
//
//     try {
//       await _flutterTts.speak("Thinking about your question...");
//
//       String answer = await _answerQuestionWithGemini(
//           question,
//           _conversationContext,
//           _historySummary
//       );
//
//       await _flutterTts.speak(answer);
//
//       // Check if user wants to exit Q&A mode
//       String lowerQuestion = question.toLowerCase();
//       if (lowerQuestion.contains('exit') ||
//           lowerQuestion.contains('stop') ||
//           lowerQuestion.contains('thank you') ||
//           lowerQuestion.contains('done') ||
//           lowerQuestion.contains('enough')) {
//         setState(() => _isQAMode = false);
//         await _flutterTts.speak("Exited question mode. You can say 'ask' again anytime.");
//       }
//
//     } catch (e) {
//       await _flutterTts.speak("I couldn't answer that question. Please try again.");
//     }
//   }
//
//   // ------------------- SMS Reading --------------------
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
//         for (var phone in contact.phones) {
//           String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
//           String normalizedAddress = address.replaceAll(RegExp(r'[\s\-\+]'), '');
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
//   // ------------------- VOICE COMMAND HANDLING --------------------
//   void _startListening() {
//     if (!_speechInitialized || _speech.isListening) return;
//
//     _speech.listen(
//       onResult: (result) {
//         setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());
//
//         if (_isQAMode) {
//           // In Q&A mode, treat everything as a question
//           if (_lastWords.isNotEmpty && !_isCapturing) {
//             _processQuestion(_lastWords);
//           }
//         } else {
//           // Normal command mode
//           if (!_isCapturing) {
//             _processCommand(_lastWords);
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
//   void _processCommand(String command) {
//     if (command.contains('detect')) {
//       _captureAndSendImage('object');
//     } else if (command.contains('currency')) {
//       _captureAndSendImage('currency');
//     } else if (command.contains('face')) {
//       _captureAndSendImage('face');
//     } else if (command.contains('ocr')) {
//       _captureAndSendImage('ocr');
//     } else if (command.contains('caption')) {
//       _captureAndSendImage('caption');
//     } else if (command.contains('ask') || command.contains('summary')) {
//       _executeAskCommand();
//     } else if (command.contains('exit qa') || command.contains('stop asking')) {
//       setState(() => _isQAMode = false);
//       _flutterTts.speak("Exited question mode.");
//     }
//   }
//
//   Future<void> _processQuestion(String question) async {
//     setState(() => _isCapturing = true);
//
//     try {
//       await _handleQuestion(question);
//     } catch (e) {
//       await _flutterTts.speak("Error processing question");
//     } finally {
//       setState(() => _isCapturing = false);
//     }
//   }
//
//   Future<void> _executeAskCommand() async {
//     setState(() {
//       _isCapturing = true;
//       _lastWords = 'Getting activity summary...';
//     });
//
//     await _flutterTts.speak("Getting your activity summary");
//
//     try {
//       await _handleAskCommand();
//     } catch (e) {
//       await _flutterTts.speak("Error getting summary");
//     } finally {
//       setState(() => _isCapturing = false);
//     }
//   }
//
//   // ------------------- IMAGE CAPTURE --------------------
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
//   // ------------------- LOCAL OCR --------------------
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
//   // ------------------- SERVER UPLOAD --------------------
//   Future<void> _sendImageToServer(File image, String type) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) throw Exception('Server URL not found');
//       if (_blindId == null) throw Exception('Blind ID not found');
//
//       String endpoint = '';
//       if (type == 'object') endpoint = '$url/blind_detect_image/';
//       else if (type == 'currency') endpoint = '$url/blind_currency_detect/';
//       else if (type == 'face') endpoint = '$url/blind_face_detect/';
//       else if (type == 'caption') endpoint = '$url/blind_caption/';
//
//       var request = http.MultipartRequest('POST', Uri.parse(endpoint));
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
//     }
//   }
//
//   // ------------------- UI --------------------
//   @override
//   void dispose() {
//     _speech.stop();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           FutureBuilder<void>(
//             future: _initializeControllerFuture,
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.done) {
//                 return CameraPreview(_controller);
//               } else {
//                 return const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CircularProgressIndicator(color: Colors.white),
//                       SizedBox(height: 20),
//                       Text(
//                         'Initializing Camera...',
//                         style: TextStyle(color: Colors.white, fontSize: 18),
//                       ),
//                     ],
//                   ),
//                 );
//               }
//             },
//           ),
//
//           // Q&A Mode Indicator
//           if (_isQAMode)
//             Positioned(
//               top: 50,
//               left: 0,
//               right: 0,
//               child: Container(
//                 padding: EdgeInsets.all(12),
//                 color: Colors.green.withOpacity(0.8),
//                 child: Text(
//                   'Question Mode Active - Ask about your activity',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }