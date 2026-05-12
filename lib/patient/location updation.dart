import 'dart:async';

import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/patient/patient%20homepage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Location Update Demo',
      debugShowCheckedModeBanner: false,
      home: const PatientUpdateLocation(),
    );
  }
}

class PatientUpdateLocation extends StatefulWidget {
  const PatientUpdateLocation({super.key});

  @override
  State<PatientUpdateLocation> createState() => _PatientUpdateLocationState();
}

class _PatientUpdateLocationState extends State<PatientUpdateLocation> {
  final Location _location = Location();
  String _status = 'Ready to update location';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Removed automatic _updateLocation() on initState
    // It's better to let the user trigger it manually for privacy & battery reasons
    // If you really need auto-update, consider using background location instead
  }

  Future<bool> _checkPermissions() async {
    // Check if location service is enabled
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        setState(() => _status = 'Location services are disabled. Please enable them.');
        return false;
      }
    }

    // Check permission
    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted &&
          permissionGranted != PermissionStatus.grantedLimited) {
        setState(() => _status = 'Location permission denied. Cannot update location.');
        return false;
      }
    }

    // Handle "denied forever" case (Android)
    if (permissionGranted == PermissionStatus.deniedForever) {
      setState(() =>
      _status = 'Location permission permanently denied. Please enable in settings.');
      return false;
    }

    return true;
  }

  Future<void> _updateLocation() async {
    if (_isLoading) return; // Prevent multiple taps

    setState(() {
      _isLoading = true;
      _status = 'Checking permissions and getting location...';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? baseUrl = prefs.getString('url');
      final String? lid = prefs.getString('lid');


      print(baseUrl);
      print(lid);
      print('================');
      print('================');
      print('================');
      print('================');

      if (baseUrl == null || lid == null) {
        setState(() {
          _status = 'Error: Server URL or Login ID not configured.\nPlease log in again.';
          _isLoading = false;
        });
        return;
      }

      final bool hasPermission = await _checkPermissions();
      if (!hasPermission) {
        setState(() => _isLoading = false);
        return;
      }

      final LocationData locationData = await _location.getLocation().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Location request timed out');
        },
      );

      setState(() {
        _status =
        'Location acquired:\nLat: ${locationData.latitude}\nLng: ${locationData.longitude}\nSending to server...';
      });

      final Uri url = Uri.parse('$baseUrl/update_patient_location/');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'lid': lid,
          'latitude': locationData.latitude.toString(),
          'longitude': locationData.longitude.toString(),
          // Optional: send accuracy, timestamp, etc.
          if (locationData.accuracy != null)
            'accuracy': locationData.accuracy.toString(),
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        setState(() {
          _status = '✅ Location updated successfully on server!';
        });
      } else {
        setState(() {
          _status = '❌ Server error: ${response.statusCode}\n${response.body}';
        });
      }
    } catch (e) {
      String errorMsg = 'Error: $e';
      if (e is TimeoutException) {
        errorMsg = 'Request timed out. Check your internet connection.';
      }
      setState(() {
        _status = '⚠️ $errorMsg';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home()));
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Patient Location Updater'),
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  size: 80,
                  color: Colors.blue[600],
                ),
                const SizedBox(height: 30),
                Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.5),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    child: _isLoading
                        ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                        SizedBox(width: 16),
                        Text('Updating...'),
                      ],
                    )
                        : const Text('Update My Location'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}