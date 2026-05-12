// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vlm/patient/patient%20homepage.dart';
//
// class Caretaker_view_safezone_alerts extends StatefulWidget {
//   const Caretaker_view_safezone_alerts({Key? key}) : super(key: key);
//
//   @override
//   State<Caretaker_view_safezone_alerts> createState() => _Caretaker_view_safezone_alertsState();
// }
//
// class _Caretaker_view_safezone_alertsState extends State<Caretaker_view_safezone_alerts> {
//   List<Map<String, dynamic>> _alerts = [];
//   bool _isLoading = true;
//   String _error = '';
//   Timer? _pollingTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchAlerts();
//     _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) => _fetchAlerts());
//   }
//
//   @override
//   void dispose() {
//     _pollingTimer?.cancel();
//     super.dispose();
//   }
//
//   Future<void> _fetchAlerts() async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//     });
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//       final lid = prefs.getString('lid');
//
//       if (baseUrl == null || lid == null) {
//         throw Exception('Server URL or Login ID not configured');
//       }
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/patient_safezone_alerts/'),
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: {'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           setState(() {
//             _alerts = List<Map<String, dynamic>>.from(data['alerts']);
//             _isLoading = false;
//           });
//         } else {
//           throw Exception(data['message']);
//         }
//       } else {
//         throw Exception('Server error ${response.statusCode}');
//       }
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _openMap(double lat, double lon) async {
//     final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
//     // if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     // }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: ()async{
//         Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home(),));
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Safe Zone Emergency Alerts'),
//           backgroundColor: Colors.red,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () {
//               Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home(),));
//             },
//           ),
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : _error.isNotEmpty
//             ? Center(child: Text(_error))
//             : _alerts.isEmpty
//             ? const Center(child: Text('No emergency alerts. You are safe! ✅'))
//             : ListView.builder(
//           itemCount: _alerts.length,
//           itemBuilder: (context, index) {
//             final alert = _alerts[index];
//             return Card(
//               margin: const EdgeInsets.all(12),
//               color: Colors.red.shade50,
//               child: ListTile(
//                 leading: const Icon(Icons.warning, color: Colors.red),
//                 title: Text(alert['message']),
//                 subtitle: Text(
//                   '${alert['date']} ${alert['time']}\n'
//                       'Location: ${alert['place']} (${alert['latitude']}, ${alert['longitude']})',
//                 ),
//                 trailing: IconButton(
//                   icon: const Icon(Icons.map),
//                   onPressed: () => _openMap(
//                     double.tryParse(alert['latitude']) ?? 0,
//                     double.tryParse(alert['longitude']) ?? 0,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // add this to pubspec.yaml → intl: ^0.19.0
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'homepage.dart';


class Caretaker_view_safezone_alerts extends StatefulWidget {
  const Caretaker_view_safezone_alerts({super.key});

  @override
  State<Caretaker_view_safezone_alerts> createState() => _Caretaker_view_safezone_alertsState();
}

class _Caretaker_view_safezone_alertsState extends State<Caretaker_view_safezone_alerts> {
  List<Map<String, dynamic>> _alerts = [];
  bool _isLoading = true;
  String _errorMessage = '';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
    // Auto-refresh every 60 seconds (you can adjust or remove)
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      _loadAlerts(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAlerts({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();
      final lid = prefs.getString('lid');

      if (baseUrl == null || baseUrl.isEmpty || lid == null || lid.isEmpty) {
        throw Exception('Server URL or Login ID not configured');
      }

      final uri = Uri.parse('$baseUrl/caretaker_patient_safezone_alerts/');

      print(uri);
      print('uri==================');
      print('uri==================');
      print('uri==================');
      print('uri==================');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'lid': lid},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          final List<dynamic> raw = data['alerts'] ?? [];
          setState(() {
            _alerts = raw.cast<Map<String, dynamic>>();
            _isLoading = false;
          });
        } else {
          throw Exception(data['message'] ?? 'Server returned an error');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().split('\n').first;
        _isLoading = false;
      });
    }
  }

  Future<void> _openMap(String? latStr, String? lngStr) async {
    final lat = double.tryParse(latStr ?? '0') ?? 0.0;
    final lng = double.tryParse(lngStr ?? '0') ?? 0.0;

    if (lat == 0.0 && lng == 0.0) return;

    final mapUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');

    try {
      if (await canLaunchUrl(mapUrl)) {
        await launchUrl(mapUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open map')),
        );
      }
    }
  }

  String _formatDateTime(String dateStr, String timeStr) {
    try {
      final dt = DateTime.parse('$dateStr $timeStr');
      return DateFormat('dd MMM yyyy • hh:mm a').format(dt);
    } catch (_) {
      return '$dateStr $timeStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safe Zone Emergency Alerts'),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => CompanionHomePage()),
            );
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadAlerts(),
        color: Colors.red.shade700,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.red),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 72, color: Colors.red.shade700),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.red.shade800),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _loadAlerts(),
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_alerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 90, color: Colors.green.shade700),
            const SizedBox(height: 16),
            const Text(
              'No active alerts',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'You are currently within your safe zone.',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      itemCount: _alerts.length,
      itemBuilder: (context, index) {
        final alert = _alerts[index];
        final lat = alert['latitude'] as String?;
        final lng = alert['longitude'] as String?;
        final hasLocation = lat != null && lng != null && double.tryParse(lat) != null;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.red.shade50,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            leading: const CircleAvatar(
              radius: 28,
              backgroundColor: Colors.red,
              child: Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
            ),

            title: Text(
              '${alert['patient']} - ${alert['message'] ?? 'Safe zone boundary crossed'}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.5,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDateTime(alert['date'], alert['time']),
                    style: TextStyle(color: Colors.grey.shade800),
                  ),
                  // const SizedBox(height: 4),
                  // Text(
                  //   'Patients: ${alert['patient'] ?? 'Unknown'}',
                  //   style: TextStyle(color: Colors.grey.shade700),
                  // ),
                  Text(
                    'Place: ${alert['place'] ?? 'Unknown'}',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  if (hasLocation)
                    Text(
                      '(${alert['latitude']}, ${alert['longitude']})',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                ],
              ),
            ),
            trailing: hasLocation
                ? IconButton(
              icon: const Icon(Icons.map, color: Colors.red),
              tooltip: 'Show on map',
              onPressed: () => _openMap(lat, lng),
            )
                : null,
          ),
        );
      },
    );
  }
}