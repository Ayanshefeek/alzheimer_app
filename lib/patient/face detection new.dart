import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';

class FaceRecognitionPage extends StatefulWidget {
  @override
  _FaceRecognitionPageState createState() => _FaceRecognitionPageState();
}

class _FaceRecognitionPageState extends State<FaceRecognitionPage> {
  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  bool _isCameraInitialized = false;

  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenPerson = '';

  FlutterTts _flutterTts = FlutterTts();

  XFile? _capturedImage;
  bool _isLoading = false;

  List<Map<String, dynamic>> _detections = [];
  bool _targetFound = false;

  String? _baseUrl;
  String _blindId = '';

  Timer? _autoDetectionTimer;

  bool _showSelection = true;
  final TextEditingController _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadConfig();
    // Do not init camera or speech yet, wait for selection
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak("Starting face recognition with back camera. I will describe people I see every few seconds. Speak a person's name if you want me to check for them specifically.");
  }

  Future<void> _loadConfig() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? id = sh.getString('lid');

    print(url);
    print(id);
    print('url=================');
    print('url=================');
    print('url=================');
    print('url=================');

    setState(() {
      _baseUrl = url;
    });

    // If blind_id already saved, auto-select and proceed
    if (id != null && id.isNotEmpty) {
      _blindId = id;
      _showSelection = false;
      _proceedToCamera();
    } else {
      // Show selection
      setState(() {
        _showSelection = true;
      });
    }
  }

  Future<void> _proceed() async {
    String enteredId = _idController.text.trim();
    if (enteredId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a User ID')),
      );
      return;
    }

    // Save to SharedPreferences
    SharedPreferences sh = await SharedPreferences.getInstance();
    await sh.setString('lid', enteredId);

    setState(() {
      _blindId = enteredId;
      _showSelection = false;
    });

    _proceedToCamera();
  }

  void _proceedToCamera() async {
    await _initCamera();
    await _initSpeech();
    await _initTts();
  }

  Future<void> _initCamera() async {
    cameras = await availableCameras();
    if (cameras!.isNotEmpty) {
      // Prefer back camera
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
      // Start auto detection after camera init
      _startAutoDetection();
    }
  }

  void _startAutoDetection() {
    _autoDetectionTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      _captureAndDetect(autoMode: true);
    });
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Speech recognition unavailable')),
      );
    } else {
      // Optionally start listening, but auto detection is on regardless
      _startListening();
    }
  }

  void _startListening() {
    _speech.listen(
      onResult: (result) {
        setState(() {
          _spokenPerson = result.recognizedWords.toLowerCase();
        });
        // If speech ends and person spoken, trigger a detection for target check
        if (result.finalResult && _spokenPerson.isNotEmpty) {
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
    if (!_cameraController!.value.isInitialized) return;

    if (_baseUrl == null || _baseUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Base URL not set in SharedPreferences')),
      );
      return;
    }

    if (_blindId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Blind ID not set')),
      );
      return;
    }

    if (_isLoading) return; // Prevent overlapping requests

    setState(() {
      _isLoading = true;
      _detections = [];
      _targetFound = false;
    });

    try {
      _capturedImage = await _cameraController!.takePicture();
      final bytes = await _capturedImage!.readAsBytes();

      final uri = Uri.parse('${_baseUrl}/user_face_detect_page_new/');
      print(uri);
      print('uri===========================');
      print('uri===========================');
      print('uri===========================');
      print('uri===========================');
      var request = http.MultipartRequest('POST', uri);
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: 'image.jpg',
        contentType: MediaType('image', 'jpeg'),
      ));
      request.fields['lid'] = _blindId;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          String objStr = data['obj'];
          if (objStr == 'No person detected') {
            setState(() {
              _detections = [];
              _targetFound = false;
            });
            await _flutterTts.speak("I don't see any people right now.");
          } else {
            List<String> resultNames = objStr.split(', ');
            List<String> familiar = resultNames.where((n) => n.toLowerCase() != 'unknown').toList();
            List<String> unknowns = resultNames.where((n) => n.toLowerCase() == 'unknown').toList();

            _targetFound = _spokenPerson.isNotEmpty && resultNames.any((n) => n.toLowerCase() == _spokenPerson.toLowerCase());

            List<Map<String, dynamic>> detections = resultNames.map((name) {
              bool isTarget = _spokenPerson.isNotEmpty && name.toLowerCase() == _spokenPerson.toLowerCase();
              return {
                'label': name,
                'is_target': isTarget,
              };
            }).toList();

            setState(() {
              _detections = detections;
            });

            // Announce
            String speakText = "I see ";
            if (familiar.isNotEmpty) {
              speakText += familiar.join(', ') + (unknowns.isNotEmpty ? ' and ' : '');
            }
            if (unknowns.isNotEmpty) {
              speakText += "${unknowns.length} unknown person${unknowns.length > 1 ? 's' : ''}";
            }
            speakText += ".";
            if (_spokenPerson.isNotEmpty && _targetFound) {
              speakText += " The person $_spokenPerson is here.";
            }
            await _flutterTts.speak(speakText);
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${data['obj']}')),
          );
          if (!autoMode) {
            await _flutterTts.speak("Detection error occurred.");
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusCode}')),
        );
        if (!autoMode) {
          await _flutterTts.speak("Server connection issue.");
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request failed: $e')),
      );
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
    if (_detections.isEmpty) return Text('No faces detected.');

    return Column(
      children: [
        if (_targetFound && _spokenPerson.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Target person "$_spokenPerson" FOUND!',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ),
        ..._detections.map((det) {
          return ListTile(
            title: Text(det['label']),
            trailing: det['is_target'] ? Icon(Icons.check_circle, color: Colors.green) : null,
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
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    if (!_isCameraInitialized) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Full-screen camera preview
          Positioned.fill(
            child: AspectRatio(
              aspectRatio: _cameraController!.value.aspectRatio,
              child: CameraPreview(_cameraController!),
            ),
          ),
          // Overlay for controls and info (top)
          Positioned(
            top: 40, // Below status bar
            left: 0,
            right: 0,
            child: SafeArea(
              child: Column(
                children: [
                  AppBar(
                    title: Text('Back Camera Face Recognition - User ID: $_blindId'),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Spoken Target Person: $_spokenPerson',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _isListening ? _stopListening : _startListening,
                        child: Text(_isListening ? 'Stop Listening' : 'Listen for Person Name'),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _isLoading ? null : () => _captureAndDetect(autoMode: false),
                        child: _isLoading ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Detect Now'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Detection list overlay (bottom)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.3,
              color: Colors.black54,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(8),
                child: _detectionList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}