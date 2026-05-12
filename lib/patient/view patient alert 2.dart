// // import 'dart:async';
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // class CaretakerAlerts_Patient_notification extends StatefulWidget {
// //   const CaretakerAlerts_Patient_notification({super.key});
// //
// //   @override
// //   State<CaretakerAlerts_Patient_notification> createState() => _CaretakerAlerts_Patient_notificationState();
// // }
// //
// // class _CaretakerAlerts_Patient_notificationState extends State<CaretakerAlerts_Patient_notification> {
// //   List<Map<String, dynamic>> _alerts = [];
// //   int _totalAlerts = 0;
// //   int _patientsMonitored = 0;
// //   bool _isLoading = true;
// //   String _error = '';
// //   Timer? _pollingTimer;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchAlerts();  // Initial fetch
// //     _startPolling();  // Start periodic polling (every 30 seconds)
// //   }
// //
// //   @override
// //   void dispose() {
// //     _pollingTimer?.cancel();
// //     super.dispose();
// //   }
// //
// //   // Start polling for real-time updates
// //   void _startPolling() {
// //     _pollingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
// //       _fetchAlerts();
// //     });
// //   }
// //
// //   // Fetch alerts from Django endpoint
// //   Future<void> _fetchAlerts() async {
// //     setState(() {
// //       _isLoading = true;
// //       _error = '';
// //     });
// //
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final String? baseUrl = prefs.getString('url');
// //       final String? lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         throw Exception('Server URL or Login ID not configured. Please log in again.');
// //       }
// //
// //       final Uri url = Uri.parse('$baseUrl/caretaker_view_alert/');  // Your endpoint URL
// //
// //       final response = await http.post(
// //         url,
// //         headers: {
// //           'Content-Type': 'application/x-www-form-urlencoded',
// //           // Add auth token if needed: 'Authorization': 'Bearer $token',
// //         },
// //         body: {'lid': lid},
// //       ).timeout(const Duration(seconds: 10));
// //
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         if (data['status'] == 'ok') {
// //           setState(() {
// //             _alerts = List<Map<String, dynamic>>.from(data['alerts']);
// //             _totalAlerts = data['total_alerts'];
// //             _patientsMonitored = data['patients_monitored'];
// //             _isLoading = false;
// //           });
// //
// //           // Optional: Show snackbar for new alerts
// //           if (_alerts.isNotEmpty && mounted) {
// //             ScaffoldMessenger.of(context).showSnackBar(
// //               SnackBar(
// //                 content: Text('New alert: ${_alerts.length} patients outside safe zone! 🚨'),
// //                 backgroundColor: Colors.red,
// //                 duration: const Duration(seconds: 3),
// //               ),
// //             );
// //           }
// //         } else {
// //           throw Exception(data['message'] ?? 'Unknown error');
// //         }
// //       } else {
// //         throw Exception('Server error: ${response.statusCode} - ${response.body}');
// //       }
// //     } catch (e) {
// //       setState(() {
// //         _error = 'Failed to fetch alerts: $e';
// //         _isLoading = false;
// //       });
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('Safe Zone Alerts'),
// //         backgroundColor: Colors.red[700],
// //         foregroundColor: Colors.white,
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.refresh),
// //             onPressed: _fetchAlerts,  // Manual refresh
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           // Summary Card
// //           Card(
// //             margin: const EdgeInsets.all(16),
// //             child: Padding(
// //               padding: const EdgeInsets.all(16),
// //               child: Column(
// //                 children: [
// //                   Text(
// //                     'Monitoring $_patientsMonitored patients',
// //                     style: Theme.of(context).textTheme.titleMedium,
// //                   ),
// //                   const SizedBox(height: 8),
// //                   Text(
// //                     'Active Alerts: $_totalAlerts',
// //                     style: TextStyle(
// //                       fontSize: 24,
// //                       fontWeight: FontWeight.bold,
// //                       color: _totalAlerts > 0 ? Colors.red : Colors.green,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           // Alerts List
// //           Expanded(
// //             child: _isLoading
// //                 ? const Center(child: CircularProgressIndicator())
// //                 : _error.isNotEmpty
// //                 ? Center(child: Text(_error))
// //                 : _alerts.isEmpty
// //                 ? const Center(child: Text('No alerts. All patients safe! ✅'))
// //                 : ListView.builder(
// //               itemCount: _alerts.length,
// //               itemBuilder: (context, index) {
// //                 final alert = _alerts[index];
// //                 return Card(
// //                   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
// //                   color: Colors.red[50],
// //                   child: ListTile(
// //                     leading: const Icon(Icons.warning, color: Colors.red),
// //                     title: Text('Alert: ${alert['patient_name']}'),
// //                     subtitle: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text('Distance: ${alert['distance']} outside zone'),
// //                         Text('Location: ${alert['current_location']}'),
// //                         Text('Time: ${alert['alert_time']}'),
// //                         Text('Safe Center: ${alert['safe_center']}'),
// //                       ],
// //                     ),
// //                     trailing: IconButton(
// //                       icon: const Icon(Icons.map),
// //                       onPressed: () {
// //                         // Open map with current_location (integrate google_maps_flutter)
// //                         _openMap(alert['current_location']);
// //                       },
// //                     ),
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // Optional: Open map (requires google_maps_flutter package)
// //   void _openMap(String location) {
// //     // Parse lat,lng and launch map
// //     final parts = location.split(',');
// //     if (parts.length == 2) {
// //       // Launch URL or use Map widget
// //       print('Open map for ${parts[0].trim()}, ${parts[1].trim()}');
// //     }
// //   }
// // }
//
//
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// class CaretakerAlerts_Patient_notification extends StatefulWidget {
//   const CaretakerAlerts_Patient_notification({super.key});
//
//   @override
//   State<CaretakerAlerts_Patient_notification> createState() =>
//       _CaretakerAlerts_Patient_notificationState();
// }
//
// class _CaretakerAlerts_Patient_notificationState
//     extends State<CaretakerAlerts_Patient_notification> {
//
//   List<Map<String, dynamic>> _alerts = [];
//   int _totalAlerts = 0;
//   int _patientsMonitored = 0;
//   bool _isLoading = true;
//   String _error = '';
//   Timer? _pollingTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchAlerts();
//     _pollingTimer =
//         Timer.periodic(const Duration(seconds: 30), (_) => _fetchAlerts());
//   }
//
//   @override
//   void dispose() {
//     _pollingTimer?.cancel();
//     super.dispose();
//   }
//
//   Future<void> _fetchAlerts() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//       final lid = prefs.getString('lid');
//
//       if (baseUrl == null || lid == null) {
//         throw Exception('Login session expired');
//       }
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/caretaker_view_alert/'),
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: {'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//
//         if (data['status'] == 'ok') {
//           setState(() {
//             _alerts = List<Map<String, dynamic>>.from(data['alerts']);
//             _totalAlerts = data['total_alerts'];
//             _patientsMonitored = data['patients_monitored'];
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Safe Zone Alerts'),
//         backgroundColor: Colors.red,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _error.isNotEmpty
//           ? Center(child: Text(_error))
//           : Column(
//         children: [
//           _summaryCard(),
//           Expanded(child: _alertsList()),
//         ],
//       ),
//     );
//   }
//
//   Widget _summaryCard() {
//     return Card(
//       margin: const EdgeInsets.all(16),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Text('Patients Monitored: $_patientsMonitored'),
//             const SizedBox(height: 8),
//             Text(
//               'Active Alerts: $_totalAlerts',
//               style: TextStyle(
//                 fontSize: 22,
//                 color: _totalAlerts > 0 ? Colors.red : Colors.green,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _alertsList() {
//     if (_alerts.isEmpty) {
//       return const Center(child: Text('All patients are safe ✅'));
//     }
//
//     return ListView.builder(
//       itemCount: _alerts.length,
//       itemBuilder: (context, index) {
//         final alert = _alerts[index];
//         final location = alert['current_location'];
//         final safeCenter = alert['safe_zone_center'];
//
//         return Card(
//           margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//           color: Colors.red.shade50,
//           child: ListTile(
//             leading: const Icon(Icons.warning, color: Colors.red),
//             title: Text(alert['patient_name']),
//             subtitle: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                     'Distance: ${alert['distance_meters']} m (Outside Safe Zone)'),
//                 Text(
//                     'Location: ${location['lat']}, ${location['lon']}'),
//                 Text(
//                     'Safe Center: ${safeCenter['lat']}, ${safeCenter['lon']}'),
//                 Text('Time: ${alert['alert_time']}'),
//               ],
//             ),
//             trailing: IconButton(
//               icon: const Icon(Icons.map),
//               onPressed: () =>
//                   _openMap(location['lat'], location['lon']),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> _openMap(double lat, double lon) async {
//     final url =
//     Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     }
//   }
// }







import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CaretakerAlertsPatientNotification extends StatefulWidget {
  const CaretakerAlertsPatientNotification({Key? key}) : super(key: key);

  @override
  State<CaretakerAlertsPatientNotification> createState() =>
      _CaretakerAlertsPatientNotificationState();
}

class _CaretakerAlertsPatientNotificationState
    extends State<CaretakerAlertsPatientNotification> {
  List<Map<String, dynamic>> _alerts = [];
  int _totalAlerts = 0;
  int _patientsMonitored = 0;
  bool _isLoading = true;
  String _error = '';
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
    _pollingTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _fetchAlerts());
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      final lid = prefs.getString('lid');

      if (baseUrl == null || lid == null) {
        throw Exception('Login session expired');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/caretaker_view_alert/'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          setState(() {
            _alerts = List<Map<String, dynamic>>.from(data['alerts']);
            _totalAlerts = data['total_alerts'];
            _patientsMonitored = data['patients_monitored'];
            _isLoading = false;
            _error = '';
          });
        } else {
          throw Exception(data['message']);
        }
      } else {
        throw Exception('Server error ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safe Zone Alerts'),
        backgroundColor: Colors.red,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(child: Text(_error))
          : Column(
        children: [
          _summaryCard(),
          Expanded(child: _alertsList()),
        ],
      ),
    );
  }

  Widget _summaryCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Patients Monitored: $_patientsMonitored'),
            const SizedBox(height: 8),
            Text(
              'Active Alerts: $_totalAlerts',
              style: TextStyle(
                fontSize: 22,
                color: _totalAlerts > 0 ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertsList() {
    if (_alerts.isEmpty) {
      return const Center(child: Text('All patients are safe ✅'));
    }

    return ListView.builder(
      itemCount: _alerts.length,
      itemBuilder: (context, index) {
        final alert = _alerts[index];
        final location = alert['patient_current_location'];
        final safeCenter = alert['safezone_center'] ?? alert['safezone_center'];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          color: Colors.red.shade50,
          child: ListTile(
            leading: const Icon(Icons.warning, color: Colors.red),
            title: Text(alert['patient_name']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Distance: ${alert['distance_from_safezone'] ?? alert['distance_meters']} m (Outside Safe Zone)'),
                Text(
                    'Location: ${location['lat']}, ${location['lon']}'),
                if (safeCenter != null)
                  Text(
                      'Safe Center: ${safeCenter['lat']}, ${safeCenter['lon']}'),
                Text('Time: ${alert['alert_time']}'),
                Text(alert['message']),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.map),
              onPressed: () => _openMap(location['lat'], location['lon']),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openMap(double lat, double lon) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
