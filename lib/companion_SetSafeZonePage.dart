import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SetSafeZonePage extends StatefulWidget {
  final int patientId;
  final double currentLatitude;
  final double currentLongitude;

  const SetSafeZonePage({
    Key? key,
    required this.patientId,
    required this.currentLatitude,
    required this.currentLongitude,
  }) : super(key: key);

  @override
  State<SetSafeZonePage> createState() => _SetSafeZonePageState();
}

class _SetSafeZonePageState extends State<SetSafeZonePage> {
  final TextEditingController _radiusController = TextEditingController();

  bool _isLoading = false;
  String _message = '';
  String _selectedUnit = 'm'; // meter or km

  Future<void> _openGoogleMaps() async {
    final Uri uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${widget.currentLatitude},${widget.currentLongitude}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _submitSafeZone() async {
    final radiusText = _radiusController.text.trim();

    if (radiusText.isEmpty) {
      setState(() => _message = 'Please enter radius');
      return;
    }

    final double? radius = double.tryParse(radiusText);
    if (radius == null || radius <= 0) {
      setState(() => _message = 'Enter valid radius');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString('url');

    if (baseUrl == null) {
      setState(() {
        _message = 'Server URL not configured';
        _isLoading = false;
      });
      return;
    }

    final apiUrl = Uri.parse('$baseUrl/caretaker_set_safe_zone_to_patient/');

    final payload = {
      'pid': widget.patientId,
      'radius': radius,
      'unit': _selectedUnit,
      'center_latitude': widget.currentLatitude,
      'center_longitude': widget.currentLongitude,
    };

    try {
      final response = await http.post(
        apiUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      final res = jsonDecode(response.body);

      if (response.statusCode == 200 && res['status'] == 'ok') {
        setState(() {
          _message =
          'Safe zone saved successfully!\nRadius stored in meters: ${res['radius_in_meters']}';
        });
      } else {
        setState(() {
          _message = res['error'] ?? 'Failed to set safe zone';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Network error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Safe Zone'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Current Location',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('Latitude : ${widget.currentLatitude}'),
            Text('Longitude: ${widget.currentLongitude}'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _radiusController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _selectedUnit == 'km'
                          ? 'Radius in KM'
                          : 'Radius in Meters',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedUnit,
                  items: const [
                    DropdownMenuItem(value: 'm', child: Text('Meter')),
                    DropdownMenuItem(value: 'km', child: Text('KM')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedUnit = value!);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.map),
                label: const Text('View on Google Maps'),
                onPressed: _openGoogleMaps,
              ),
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitSafeZone,
                child: const Text('Set Safe Zone'),
              ),
            ),
            const SizedBox(height: 20),
            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message.toLowerCase().contains('success')
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
