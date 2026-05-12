import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/login.dart';

import 'blind app 2.dart';
import 'blindapp.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VLM Companion',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: const MyHomePage(title: 'Server Configuration'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController ipController = TextEditingController();
  bool _isConnecting = false;
  String _lastConnectedIP = '';

  @override
  void initState() {
    super.initState();
    _loadLastIP();
  }

  Future<void> _loadLastIP() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    if (url != null) {
      // Extract IP from stored URL
      RegExp ipRegex = RegExp(r'http://([0-9.]+):8000');
      Match? match = ipRegex.firstMatch(url);
      if (match != null) {
        setState(() {
          _lastConnectedIP = match.group(1)!;
          ipController.text = _lastConnectedIP;
        });
      }
    }
  }

  Future<void> _connectToCompanionApp() async {
    if (ipController.text.isEmpty) {
      _showErrorDialog('Please enter an IP address');
      return;
    }

    // Basic IP validation
    final ipRegex = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');
    if (!ipRegex.hasMatch(ipController.text)) {
      _showErrorDialog('Please enter a valid IP address');
      return;
    }

    setState(() {
      _isConnecting = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String baseUrl = 'http://${ipController.text}:8000';

      await sh.setString('url', '$baseUrl/myapp');
      await sh.setString('img_url', baseUrl);

      // Simulate connection delay
      await Future.delayed(Duration(milliseconds: 1500));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MyLoginPage(title: 'Login'),
        ),
      );

    } catch (e) {
      _showErrorDialog('Failed to connect: $e');
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  Future<void> _connectToBlindApp() async {
    if (ipController.text.isEmpty) {
      _showErrorDialog('Please enter an IP address');
      return;
    }

    // Basic IP validation
    final ipRegex = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');
    if (!ipRegex.hasMatch(ipController.text)) {
      _showErrorDialog('Please enter a valid IP address');
      return;
    }

    // Show Blind ID dialog
    _showBlindIdDialog();
  }

  void _showBlindIdDialog() {
    TextEditingController blindIdController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.accessibility_new, color: Color(0xFF6C63FF)),
            SizedBox(width: 8),
            Text(
              'Enter Blind ID',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please enter the Blind User ID to continue:',
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: blindIdController,
              decoration: InputDecoration(
                labelText: 'Blind ID',
                hintText: 'Enter user ID...',
                prefixIcon: Icon(Icons.person, color: Color(0xFF6C63FF)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Color(0xFF6C63FF), width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter Blind ID';
                }
                return null;
              },
            ),
            SizedBox(height: 8),
            Text(
              'This ID will be used to identify the blind user in the system',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (blindIdController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter Patient ID'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(context); // Close dialog
              await _proceedToBlindApp(blindIdController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6C63FF),
              foregroundColor: Colors.white,
            ),
            child: Text('Continue'),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Future<void> _proceedToBlindApp(String blindId) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String baseUrl = 'http://${ipController.text}:8000';

      await sh.setString('url', '$baseUrl/myapp');
      await sh.setString('img_url', baseUrl);
      await sh.setString('blind_id', blindId); // Store blind ID

      // Simulate connection delay
      await Future.delayed(Duration(milliseconds: 1500));
      final cameras = await availableCameras();
      final firstCamera = cameras.first;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BlindDetectionPage(camera: firstCamera,),
          // builder: (context) => BlindDetectionPage(camera: firstCamera,),
        ),
      );

    } catch (e) {
      _showErrorDialog('Failed to connect: $e');
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('Connection Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              // Header Section
              _buildHeaderSection(),
              SizedBox(height: 40),

              // IP Input Section
              _buildIPInputSection(),
              SizedBox(height: 32),

              // Connection Buttons Section
              _buildConnectionButtonsSection(),

              // Additional Info Section
              _buildInfoSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF4A44B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.settings_ethernet,
            size: 64,
            color: Colors.white,
          ),
          SizedBox(height: 16),
          Text(
            'Server Configuration',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Connect to your Alzhimers server to continue',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIPInputSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.computer,
                color: Color(0xFF6C63FF),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Server IP Address',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: ipController,
            decoration: InputDecoration(
              labelText: 'Enter Server IP Address',
              labelStyle: TextStyle(color: Colors.grey[600]),
              hintText: '192.168.1.100',
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Icon(Icons.language, color: Color(0xFF6C63FF)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Color(0xFF6C63FF), width: 2),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
          if (_lastConnectedIP.isNotEmpty) ...[
            SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                ipController.text = _lastConnectedIP;
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 16, color: Colors.blue),
                  SizedBox(width: 6),
                  Text(
                    'Use last connected: $_lastConnectedIP',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectionButtonsSection() {
    return Column(
      children: [
        // Companion App Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isConnecting ? null : _connectToCompanionApp,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isConnecting
                ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_alt, size: 20),
                SizedBox(width: 12),
                Text(
                  'Connect to  App',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16),

        // Blind App Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isConnecting ? null : _connectToBlindApp,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.accessibility_new, size: 20),
                SizedBox(width: 12),
                Text(
                  'Connect to Patient Camera',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Container(
      margin: EdgeInsets.only(top: 32),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue[700], size: 20),
              SizedBox(width: 8),
              Text(
                'Connection Guide',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '• Ensure your device is connected to the same network as the server\n'
                '• Enter the local IP address of your server machine\n'
                '• The server should be running on port 8000\n'
                '• For Blind App, you will need to enter the Blind User ID\n'
                '• Contact your administrator if you need assistance',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue[800],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}