//
//
// import 'dart:async';
// import 'dart:convert';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:http_parser/http_parser.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_tts/flutter_tts.dart';
//
// class ObjectDetectPage extends StatefulWidget {
//   @override
//   _ObjectDetectPageState createState() => _ObjectDetectPageState();
// }
//
// class _ObjectDetectPageState extends State<ObjectDetectPage> {
//   CameraController? _cameraController;
//   List<CameraDescription>? cameras;
//   bool _isCameraInitialized = false;
//
//   stt.SpeechToText _speech = stt.SpeechToText();
//   bool _isListening = false;
//   String _spokenObject = '';
//
//   FlutterTts _flutterTts = FlutterTts();
//
//   XFile? _capturedImage;
//   bool _isLoading = false;
//
//   List<dynamic> _detections = [];
//   bool _targetFound = false;
//
//   String? _baseUrl;
//
//   Timer? _autoDetectionTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBaseUrl();
//     _initCamera();
//     _initSpeech();
//     _initTts();
//   }
//
//   Future<void> _initTts() async {
//     await _flutterTts.setLanguage("en-US");
//     await _flutterTts.setSpeechRate(0.5);
//     await _flutterTts.speak("Starting scene description with back camera. I will describe what I see every few seconds. Speak an object name if you want me to check for it specifically.");
//   }
//
//   Future<void> _loadBaseUrl() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     setState(() {
//       _baseUrl = url;
//     });
//   }
//
//   Future<void> _initCamera() async {
//     cameras = await availableCameras();
//     if (cameras!.isNotEmpty) {
//       // Prefer back camera
//       CameraDescription backCamera = cameras!.firstWhere(
//             (camera) => camera.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras!.first,
//       );
//       _cameraController = CameraController(
//         backCamera,
//         ResolutionPreset.medium,
//         enableAudio: false,
//       );
//       await _cameraController!.initialize();
//       setState(() {
//         _isCameraInitialized = true;
//       });
//       // Start auto detection after camera init
//       _startAutoDetection();
//     }
//   }
//
//   void _startAutoDetection() {
//     _autoDetectionTimer = Timer.periodic(Duration(seconds: 3), (timer) {
//       _captureAndDetect(autoMode: true);
//     });
//   }
//
//   Future<void> _initSpeech() async {
//     bool available = await _speech.initialize();
//     if (!available) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Speech recognition unavailable')),
//       );
//     } else {
//       // Optionally start listening, but auto detection is on regardless
//       _startListening();
//     }
//   }
//
//   void _startListening() {
//     _speech.listen(
//       onResult: (result) {
//         setState(() {
//           _spokenObject = result.recognizedWords.toLowerCase();
//         });
//         // If speech ends and object spoken, trigger a detection for target check
//         if (result.finalResult && _spokenObject.isNotEmpty) {
//           _captureAndDetect(autoMode: false);
//         }
//       },
//       listenFor: Duration(seconds: 10),
//       pauseFor: Duration(seconds: 3),
//     );
//     setState(() {
//       _isListening = true;
//     });
//   }
//
//   void _stopListening() {
//     _speech.stop();
//     setState(() {
//       _isListening = false;
//     });
//   }
//
//   Future<void> _captureAndDetect({bool autoMode = true}) async {
//     if (!_cameraController!.value.isInitialized) return;
//
//     if (_baseUrl == null || _baseUrl!.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Base URL not set in SharedPreferences')),
//       );
//       return;
//     }
//
//     if (_isLoading) return; // Prevent overlapping requests
//
//     setState(() {
//       _isLoading = true;
//       _detections = [];
//       _targetFound = false;
//     });
//
//     try {
//       _capturedImage = await _cameraController!.takePicture();
//       final bytes = await _capturedImage!.readAsBytes();
//
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       final uri = Uri.parse('$url/detect_objects/');
//       var request = http.MultipartRequest('POST', uri);
//       request.files.add(http.MultipartFile.fromBytes(
//         'image',
//         bytes,
//         filename: 'image.jpg',
//         contentType: MediaType('image', 'jpeg'),
//       ));
//       request.fields['target_object'] = _spokenObject;
//
//       final streamedResponse = await request.send();
//       final response = await http.Response.fromStream(streamedResponse);
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           List<dynamic> allDetections = data['detections'];
//           // Filter for display: >80% confidence
//           List<dynamic> highConfidenceDetections = allDetections.where((det) => det['confidence'] > 0.8).toList();
//           setState(() {
//             _detections = highConfidenceDetections;
//             _targetFound = allDetections.any((det) => det['is_target']);
//           });
//
//           // Always announce all objects (top 5, sorted by confidence descending for natural order)
//           allDetections.sort((a, b) => b['confidence'].compareTo(a['confidence']));
//           List<dynamic> topDetections = allDetections.take(5).toList();
//
//           if (topDetections.isNotEmpty) {
//             String speakText = "I see ";
//             for (int i = 0; i < topDetections.length; i++) {
//               var det = topDetections[i];
//               speakText += "a ${det['label']}";
//               if (i < topDetections.length - 1) {
//                 speakText += ", ";
//               } else {
//                 speakText += ".";
//               }
//             }
//             if (_spokenObject.isNotEmpty && _targetFound) {
//               speakText += " The target $_spokenObject is here.";
//             }
//             await _flutterTts.speak(speakText);
//           } else {
//             await _flutterTts.speak("I don't see any objects clearly right now.");
//           }
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Error: ${data['message']}')),
//           );
//           if (!autoMode) {
//             await _flutterTts.speak("Detection error occurred.");
//           }
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Server error: ${response.statusCode}')),
//         );
//         if (!autoMode) {
//           await _flutterTts.speak("Server connection issue.");
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Request failed: $e')),
//       );
//       if (!autoMode) {
//         await _flutterTts.speak("Request failed.");
//       }
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   Widget _detectionList() {
//     if (_detections.isEmpty) return Text('No detections with >80% confidence.');
//
//     return Column(
//       children: [
//         if (_targetFound && _spokenObject.isNotEmpty)
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8.0),
//             child: Text(
//               'Target object "$_spokenObject" FOUND! (>80% confidence)',
//               style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ..._detections.map((det) {
//           return ListTile(
//             title: Text('${det['label']} (${(det['confidence'] * 100).toStringAsFixed(1)}%)'),
//             subtitle: Text('Box: ${det['box'].map((e) => e.toStringAsFixed(1)).toList()}'),
//             trailing: det['is_target'] ? Icon(Icons.check_circle, color: Colors.green) : null,
//           );
//         }).toList(),
//       ],
//     );
//   }
//
//   @override
//   void dispose() {
//     _autoDetectionTimer?.cancel();
//     _cameraController?.dispose();
//     _speech.stop();
//     _flutterTts.stop();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!_isCameraInitialized) {
//       return Scaffold(body: Center(child: CircularProgressIndicator()));
//     }
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Full-screen camera preview
//           Positioned.fill(
//             child: AspectRatio(
//               aspectRatio: _cameraController!.value.aspectRatio,
//               child: CameraPreview(_cameraController!),
//             ),
//           ),
//           // Overlay for controls and info (top)
//           Positioned(
//             top: 40, // Below status bar
//             left: 0,
//             right: 0,
//             child: SafeArea(
//               child: Column(
//                 children: [
//                   AppBar(
//                     title: Text('Back Camera Scene Description'),
//                     backgroundColor: Colors.transparent,
//                     elevation: 0,
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     'Spoken Target: $_spokenObject',
//                     style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ElevatedButton(
//                         onPressed: _isListening ? _stopListening : _startListening,
//                         child: Text(_isListening ? 'Stop Listening' : 'Listen for Target'),
//                       ),
//                       SizedBox(width: 10),
//                       ElevatedButton(
//                         onPressed: _isLoading ? null : () => _captureAndDetect(autoMode: false),
//                         child: _isLoading ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Detect Now'),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           // Detection list overlay (bottom)
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               height: MediaQuery.of(context).size.height * 0.3,
//               color: Colors.black54,
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(8),
//                 child: _detectionList(),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }





import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ObjectDetectPage extends StatefulWidget {
  @override
  _ObjectDetectPageState createState() => _ObjectDetectPageState();
}

class _ObjectDetectPageState extends State<ObjectDetectPage> {
  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  bool _isCameraInitialized = false;

  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenObject = '';

  FlutterTts _flutterTts = FlutterTts();
  String _lastSpoken = '';

  XFile? _capturedImage;
  bool _isLoading = false;

  List<dynamic> _detections = [];
  bool _targetFound = false;

  String? _baseUrl;

  Timer? _autoDetectionTimer;

  @override
  void initState() {
    super.initState();
    _loadBaseUrl();
    _initCamera();
    _initSpeech();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak(
        "Starting scene description. I will describe what I see every few seconds. Speak an object name if you want me to check for it.");
  }

  Future<void> _loadBaseUrl() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    setState(() {
      _baseUrl = url;
    });
  }

  Future<void> _initCamera() async {
    cameras = await availableCameras();
    if (cameras != null && cameras!.isNotEmpty) {
      CameraDescription backCamera = cameras!.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras!.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      setState(() {
        _isCameraInitialized = true;
      });

      _startAutoDetection();
    }
  }

  void _startAutoDetection() {
    _autoDetectionTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      _captureAndDetect(autoMode: true);
    });
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (available) {
      _startListening();
    }
  }

  void _startListening() {
    _speech.listen(
      onResult: (result) {
        setState(() {
          _spokenObject = result.recognizedWords.toLowerCase();
        });

        if (result.finalResult && _spokenObject.isNotEmpty) {
          _captureAndDetect(autoMode: false);
        }
      },
      listenFor: Duration(seconds: 10),
      pauseFor: Duration(seconds: 3),
    );

    setState(() {
      _isListening = true;
    });
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  Future<void> _captureAndDetect({bool autoMode = true}) async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized) return;

    if (_baseUrl == null || _baseUrl!.isEmpty) return;

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _detections = [];
      _targetFound = false;
    });

    try {
      _capturedImage = await _cameraController!.takePicture();
      final bytes = await _capturedImage!.readAsBytes();

      final uri = Uri.parse('$_baseUrl/detect_objects/');
      var request = http.MultipartRequest('POST', uri);

      request.files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: 'image.jpg',
        contentType: MediaType('image', 'jpeg'),
      ));

      request.fields['target_object'] = _spokenObject;

      final streamedResponse =
      await request.send().timeout(Duration(seconds: 10));

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          List<dynamic> allDetections = data['detections'] ?? [];

          List<dynamic> highConfidenceDetections =
          allDetections.where((d) => d['confidence'] > 0.5).toList();

          setState(() {
            _detections = highConfidenceDetections;
            _targetFound =
                allDetections.any((det) => det['is_target'] == true);
          });

          allDetections.sort(
                  (a, b) => b['confidence'].compareTo(a['confidence']));

          List<dynamic> topDetections = allDetections.take(5).toList();

          if (topDetections.isNotEmpty) {
            String speakText = "I see ";

            for (int i = 0; i < topDetections.length; i++) {
              speakText += "a ${topDetections[i]['label']}";
              if (i < topDetections.length - 1) {
                speakText += ", ";
              } else {
                speakText += ".";
              }
            }

            if (_spokenObject.isNotEmpty && _targetFound) {
              speakText += " The target $_spokenObject is here.";
            }

            if (speakText != _lastSpoken) {
              _lastSpoken = speakText;
              await _flutterTts.speak(speakText);
            }
          } else {
            if (_lastSpoken != "nothing") {
              _lastSpoken = "nothing";
              await _flutterTts
                  .speak("I don't see any objects clearly right now.");
            }
          }
        }
      }
    } catch (e) {
      if (!autoMode) {
        await _flutterTts.speak("Request failed.");
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _detectionList() {
    if (_detections.isEmpty) {
      return Text(
        'No detections',
        style: TextStyle(color: Colors.white),
      );
    }

    return Column(
      children: [
        if (_targetFound && _spokenObject.isNotEmpty)
          Text(
            'Target "$_spokenObject" FOUND!',
            style: TextStyle(color: Colors.green),
          ),
        ..._detections.map((det) {
          return ListTile(
            title: Text(
              '${det['label']} (${(det['confidence'] * 100).toStringAsFixed(1)}%)',
              style: TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
      ],
    );
  }

  @override
  void dispose() {
    _autoDetectionTimer?.cancel();
    _cameraController?.dispose();
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CameraPreview(_cameraController!),
          ),
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'Target: $_spokenObject',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed:
                      _isListening ? _stopListening : _startListening,
                      child: Text(_isListening ? 'Stop' : 'Listen'),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () => _captureAndDetect(autoMode: false),
                      child: Text('Detect'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              color: Colors.black54,
              child: SingleChildScrollView(
                child: _detectionList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}