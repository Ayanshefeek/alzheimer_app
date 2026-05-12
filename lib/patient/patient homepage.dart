// // //
// // // import 'dart:async';
// // // import 'dart:convert';
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // // import 'package:http/http.dart' as http;
// // // import 'package:location/location.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:vlm/patient/view%20get%20notification.dart';
// // // import 'package:vlm/patient/view%20user_safezone%20emergency%20alert.dart';
// // // import 'package:vlm/patient/view_own_message.dart';
// // //
// // // import '../login.dart';
// // // import 'View profile and caretaer.dart';
// // // import 'location updation.dart';
// // //
// // // class Patient_home extends StatefulWidget {
// // //   @override
// // //   _Patient_homeState createState() => _Patient_homeState();
// // // }
// // //
// // // class _Patient_homeState extends State<Patient_home> {
// // //   String companionName = "Welcome User";
// // //
// // //   final FlutterLocalNotificationsPlugin _notifications =
// // //   FlutterLocalNotificationsPlugin();
// // //
// // //   final Location _location = Location();
// // //   Timer? _locationTimer;
// // //   bool _isUpdatingLocation = false;
// // //   DateTime? _lastUpdateTime;
// // //
// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _initNotification();
// // //     _fetchMedicationAndNotify();
// // //     _startPeriodicLocationUpdates(); // 📍 Start continuous location updates
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _locationTimer?.cancel();
// // //     super.dispose();
// // //   }
// // //
// // //   // 🔔 Initialize notification
// // //   Future<void> _initNotification() async {
// // //     const AndroidInitializationSettings androidSettings =
// // //     AndroidInitializationSettings('@mipmap/ic_launcher');
// // //
// // //     const InitializationSettings settings =
// // //     InitializationSettings(android: androidSettings);
// // //
// // //     await _notifications.initialize(settings);
// // //   }
// // //
// // //   // 🔔 Show notification
// // //   Future<void> _showNotification(String medicineName) async {
// // //     const AndroidNotificationDetails androidDetails =
// // //     AndroidNotificationDetails(
// // //       'medicine_channel',
// // //       'Medicine Reminder',
// // //       importance: Importance.max,
// // //       priority: Priority.high,
// // //     );
// // //
// // //     const NotificationDetails details =
// // //     NotificationDetails(android: androidDetails);
// // //
// // //     await _notifications.show(
// // //       DateTime.now().millisecondsSinceEpoch ~/ 1000,
// // //       '💊 Medicine Reminder',
// // //       'Take $medicineName in 2 minutes',
// // //       details,
// // //     );
// // //   }
// // //
// // //   // 🔔 Fetch medicine reminder and trigger notification
// // //   Future<void> _fetchMedicationAndNotify() async {
// // //     SharedPreferences sh = await SharedPreferences.getInstance();
// // //     String? url = sh.getString('url');
// // //     String? lid = sh.getString('lid');
// // //
// // //     if (url == null || lid == null) return;
// // //
// // //     final response = await http.post(
// // //       Uri.parse('$url/patient_view_own_Medication_reminder/'),
// // //       body: {'lid': lid},
// // //     );
// // //
// // //     final data = jsonDecode(response.body);
// // //
// // //     if (data['status'] == 'ok') {
// // //       DateTime now = DateTime.now();
// // //
// // //       for (var n in data['data']) {
// // //         DateTime date = DateTime.parse(n['date']);
// // //         List time = n['taking_time'].split(':');
// // //
// // //         DateTime takingTime = DateTime(
// // //           date.year,
// // //           date.month,
// // //           date.day,
// // //           int.parse(time[0]),
// // //           int.parse(time[1]),
// // //         );
// // //
// // //         DateTime notifyTime =
// // //         takingTime.subtract(const Duration(minutes: 2));
// // //
// // //         // 🔔 Trigger when time matches (±30 seconds)
// // //         if (now.isAfter(notifyTime.subtract(const Duration(seconds: 30))) &&
// // //             now.isBefore(notifyTime.add(const Duration(seconds: 30)))) {
// // //           _showNotification(n['medicine_name']);
// // //         }
// // //       }
// // //     }
// // //   }
// // //
// // //   // 📍 Start periodic location updates (every 5 minutes)
// // //   Future<void> _startPeriodicLocationUpdates() async {
// // //     try {
// // //       final prefs = await SharedPreferences.getInstance();
// // //       final String? baseUrl = prefs.getString('url');
// // //       final String? lid = prefs.getString('lid');
// // //
// // //       if (baseUrl == null || lid == null) {
// // //         print('Periodic location updates skipped: URL or LID not found');
// // //         return;
// // //       }
// // //
// // //       // Initial update immediately
// // //       await _updateLocationSilent();
// // //
// // //       // Check permissions once
// // //       final bool hasPermission = await _checkPermissionsSilent();
// // //       if (!hasPermission) {
// // //         print('Permissions not granted for continuous location updates');
// // //         return;
// // //       }
// // //
// // //       // Start timer for periodic updates (every 5 minutes)
// // //       _locationTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
// // //         if (_isUpdatingLocation) return; // Prevent overlapping updates
// // //         await _updateLocationSilent();
// // //       });
// // //
// // //       print('✅ Periodic location updates started (every 5 minutes)');
// // //     } catch (e) {
// // //       print('❌ Error starting periodic location updates: $e');
// // //     }
// // //   }
// // //
// // //   // 📍 Silent permission check (no UI prompts for continuous mode)
// // //   Future<bool> _checkPermissionsSilent() async {
// // //     // Check if location service is enabled
// // //     bool serviceEnabled = await _location.serviceEnabled();
// // //     if (!serviceEnabled) {
// // //       return false; // Silent fail - user needs to enable manually
// // //     }
// // //
// // //     // Check permission
// // //     PermissionStatus permissionGranted = await _location.hasPermission();
// // //     if (permissionGranted == PermissionStatus.denied) {
// // //       permissionGranted = await _location.requestPermission();
// // //       if (permissionGranted != PermissionStatus.granted &&
// // //           permissionGranted != PermissionStatus.grantedLimited) {
// // //         return false;
// // //       }
// // //     }
// // //
// // //     // Handle "denied forever" case (Android)
// // //     if (permissionGranted == PermissionStatus.deniedForever) {
// // //       return false;
// // //     }
// // //
// // //     return true;
// // //   }
// // //
// // //   // 📍 Silent location update (no UI feedback, used for continuous updates)
// // //   Future<void> _updateLocationSilent() async {
// // //     if (_isUpdatingLocation) return;
// // //
// // //     _isUpdatingLocation = true;
// // //     try {
// // //       final prefs = await SharedPreferences.getInstance();
// // //       final String? baseUrl = prefs.getString('url');
// // //       final String? lid = prefs.getString('lid');
// // //
// // //       if (baseUrl == null || lid == null) {
// // //         print('Silent location update skipped: URL or LID not found');
// // //         return;
// // //       }
// // //
// // //       final bool hasPermission = await _checkPermissionsSilent();
// // //       if (!hasPermission) {
// // //         print('Permissions missing for silent location update');
// // //         return;
// // //       }
// // //
// // //       final LocationData locationData = await _location.getLocation().timeout(
// // //         const Duration(seconds: 15),
// // //         onTimeout: () {
// // //           throw Exception('Location request timed out');
// // //         },
// // //       );
// // //
// // //       _lastUpdateTime = DateTime.now();
// // //       print('Silent location acquired: Lat ${locationData.latitude}, Lng ${locationData.longitude} at ${_lastUpdateTime?.toString()}');
// // //
// // //       final Uri url = Uri.parse('$baseUrl/update_patient_location/');
// // //
// // //       final response = await http.post(
// // //         url,
// // //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// // //         body: {
// // //           'lid': lid,
// // //           'latitude': locationData.latitude.toString(),
// // //           'longitude': locationData.longitude.toString(),
// // //           if (locationData.accuracy != null) 'accuracy': locationData.accuracy.toString(),
// // //           'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(), // Optional: send timestamp
// // //         },
// // //       ).timeout(const Duration(seconds: 10));
// // //
// // //       if (response.statusCode == 200) {
// // //         print('✅ Silent location updated successfully on server!');
// // //         // Optional: Show a subtle snackbar every few updates if desired
// // //         // if (_lastUpdateTime!.difference(DateTime.now().subtract(Duration(hours: 1))) < Duration(minutes: 5)) {
// // //         //   if (mounted) {
// // //         //     ScaffoldMessenger.of(context).showSnackBar(
// // //         //       SnackBar(content: Text('Location updated 📍'), duration: Duration(seconds: 1)),
// // //         //     );
// // //         //   }
// // //         // }
// // //       } else {
// // //         print('❌ Silent location server error: ${response.statusCode}\n${response.body}');
// // //       }
// // //     } catch (e) {
// // //       print('⚠️ Silent location error: $e');
// // //     } finally {
// // //       _isUpdatingLocation = false;
// // //     }
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return WillPopScope(
// // //       onWillPop: ()async{
// // //         Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home()));
// // //         return false;
// // //       },
// // //       child: Scaffold(
// // //         backgroundColor: Colors.grey[50],
// // //         body: SafeArea(
// // //           child: Column(
// // //             children: [
// // //               _buildHeader(),
// // //               const SizedBox(height: 20),
// // //               Expanded(child: _buildQuickActions()),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildHeader() {
// // //     return Container(
// // //       width: double.infinity,
// // //       padding: const EdgeInsets.all(20),
// // //       decoration: BoxDecoration(
// // //         gradient: LinearGradient(
// // //           begin: Alignment.topLeft,
// // //           end: Alignment.bottomRight,
// // //           colors: [Colors.blue[700]!, Colors.purple[700]!],
// // //         ),
// // //         borderRadius: const BorderRadius.only(
// // //           bottomLeft: Radius.circular(30),
// // //           bottomRight: Radius.circular(30),
// // //         ),
// // //       ),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           const Text(
// // //             "Welcome Back,",
// // //             style: TextStyle(color: Colors.white70, fontSize: 16),
// // //           ),
// // //           Text(
// // //             companionName,
// // //             style: const TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 24,
// // //               fontWeight: FontWeight.bold,
// // //             ),
// // //           ),
// // //           // Optional: Show last update time
// // //           if (_lastUpdateTime != null)
// // //             Padding(
// // //               padding: const EdgeInsets.only(top: 4.0),
// // //               child: Text(
// // //                 'Last location update: ${_lastUpdateTime!.toString().substring(11, 16)}',
// // //                 style: const TextStyle(
// // //                   color: Colors.white70,
// // //                   fontSize: 12,
// // //                   fontStyle: FontStyle.italic,
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildQuickActions() {
// // //     return Padding(
// // //       padding: const EdgeInsets.all(20),
// // //       child: GridView.count(
// // //         crossAxisCount: 2,
// // //         crossAxisSpacing: 15,
// // //         mainAxisSpacing: 15,
// // //         childAspectRatio: 1.1,
// // //         children: [
// // //           _buildActionCard(
// // //             "Profile",
// // //             Icons.person,
// // //             Colors.purple,
// // //                 () => Navigator.push(
// // //               context,
// // //               MaterialPageRoute(builder: (_) => PatientProfilePage()),
// // //             ),
// // //           ),
// // //           _buildActionCard(
// // //             "Boundary Alerts",
// // //             Icons.camera,
// // //             Colors.green,
// // //                 () => Navigator.pushReplacement(
// // //               context,
// // //               MaterialPageRoute(builder: (_) => PatientSafeZoneAlertsPage()),
// // //             ),
// // //           ),
// // //           _buildActionCard(
// // //             "Notification",
// // //             Icons.notification_add,
// // //             Colors.blue,
// // //                 () => Navigator.pushReplacement(
// // //               context,
// // //               MaterialPageRoute(builder: (_) => PatientNotificationPage()),
// // //             ),
// // //           ),
// // //           _buildActionCard(
// // //             "Messages",
// // //             Icons.message,
// // //             Colors.pink,
// // //                 () => Navigator.pushReplacement(
// // //               context,
// // //               MaterialPageRoute(builder: (_) => PatientViewOwnMessage()),
// // //             ),
// // //           ),
// // //
// // //           //
// // //           // _buildActionCard(
// // //           //   "Location",
// // //           //   Icons.maps_home_work,
// // //           //   Colors.blue,
// // //           //       () => Navigator.pushReplacement(
// // //           //     context,
// // //           //     MaterialPageRoute(builder: (_) => PatientUpdateLocation()),
// // //           //   ),
// // //           // ),
// // //           _buildActionCard(
// // //             "Logout",
// // //             Icons.logout,
// // //             Colors.blue,
// // //                 () => Navigator.pushReplacement(
// // //               context,
// // //               MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildActionCard(
// // //       String title, IconData icon, Color color, VoidCallback onTap) {
// // //     return Card(
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// // //       child: InkWell(
// // //         onTap: onTap,
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             CircleAvatar(
// // //               radius: 25,
// // //               backgroundColor: color.withOpacity(.2),
// // //               child: Icon(icon, color: color),
// // //             ),
// // //             const SizedBox(height: 10),
// // //             Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// //
// //
// //
// //
// //
// // import 'dart:async';
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/painting.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:location/location.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:vlm/patient/view%20get%20notification.dart';
// // import 'package:vlm/patient/view%20user_safezone%20emergency%20alert.dart';
// // import 'package:vlm/patient/view_own_message.dart';
// //
// // import '../login.dart';
// // import 'View profile and caretaer.dart';
// // import 'location updation.dart';
// //
// // class Patient_home extends StatefulWidget {
// //   @override
// //   _Patient_homeState createState() => _Patient_homeState();
// // }
// //
// // class _Patient_homeState extends State<Patient_home> with TickerProviderStateMixin {
// //   String companionName = "Welcome User";
// //
// //   final FlutterLocalNotificationsPlugin _notifications =
// //   FlutterLocalNotificationsPlugin();
// //
// //   final Location _location = Location();
// //   Timer? _locationTimer;
// //   bool _isUpdatingLocation = false;
// //   DateTime? _lastUpdateTime;
// //
// //   late AnimationController _controller;
// //   late Animation<double> _animation;
// //   int _currentIndex = 0;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _initNotification();
// //     _fetchMedicationAndNotify();
// //     _startPeriodicLocationUpdates(); // 📍 Start continuous location updates
// //
// //     _controller = AnimationController(
// //       duration: const Duration(seconds: 4),
// //       vsync: this,
// //     )..repeat(reverse: true);
// //     _animation = Tween<double>(
// //       begin: 0.0,
// //       end: 1.0,
// //     ).animate(CurvedAnimation(
// //       parent: _controller,
// //       curve: Curves.easeInOut,
// //     ));
// //   }
// //
// //   @override
// //   void dispose() {
// //     _locationTimer?.cancel();
// //     _controller.dispose();
// //     super.dispose();
// //   }
// //
// //   // 🔔 Initialize notification
// //   Future<void> _initNotification() async {
// //     const AndroidInitializationSettings androidSettings =
// //     AndroidInitializationSettings('@mipmap/ic_launcher');
// //
// //     const InitializationSettings settings =
// //     InitializationSettings(android: androidSettings);
// //
// //     await _notifications.initialize(settings);
// //   }
// //
// //   // 🔔 Show notification
// //   Future<void> _showNotification(String medicineName) async {
// //     const AndroidNotificationDetails androidDetails =
// //     AndroidNotificationDetails(
// //       'medicine_channel',
// //       'Medicine Reminder',
// //       importance: Importance.max,
// //       priority: Priority.high,
// //     );
// //
// //     const NotificationDetails details =
// //     NotificationDetails(android: androidDetails);
// //
// //     await _notifications.show(
// //       DateTime.now().millisecondsSinceEpoch ~/ 1000,
// //       '💊 Medicine Reminder',
// //       'Take $medicineName in 2 minutes',
// //       details,
// //     );
// //   }
// //
// //   // 🔔 Fetch medicine reminder and trigger notification
// //   Future<void> _fetchMedicationAndNotify() async {
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String? url = sh.getString('url');
// //     String? lid = sh.getString('lid');
// //
// //     if (url == null || lid == null) return;
// //
// //     final response = await http.post(
// //       Uri.parse('$url/patient_view_own_Medication_reminder/'),
// //       body: {'lid': lid},
// //     );
// //
// //     final data = jsonDecode(response.body);
// //
// //     if (data['status'] == 'ok') {
// //       DateTime now = DateTime.now();
// //
// //       for (var n in data['data']) {
// //         DateTime date = DateTime.parse(n['date']);
// //         List time = n['taking_time'].split(':');
// //
// //         DateTime takingTime = DateTime(
// //           date.year,
// //           date.month,
// //           date.day,
// //           int.parse(time[0]),
// //           int.parse(time[1]),
// //         );
// //
// //         DateTime notifyTime =
// //         takingTime.subtract(const Duration(minutes: 2));
// //
// //         // 🔔 Trigger when time matches (±30 seconds)
// //         if (now.isAfter(notifyTime.subtract(const Duration(seconds: 30))) &&
// //             now.isBefore(notifyTime.add(const Duration(seconds: 30)))) {
// //           _showNotification(n['medicine_name']);
// //         }
// //       }
// //     }
// //   }
// //
// //   // 📍 Start periodic location updates (every 5 minutes)
// //   Future<void> _startPeriodicLocationUpdates() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final String? baseUrl = prefs.getString('url');
// //       final String? lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         print('Periodic location updates skipped: URL or LID not found');
// //         return;
// //       }
// //
// //       // Initial update immediately
// //       await _updateLocationSilent();
// //
// //       // Check permissions once
// //       final bool hasPermission = await _checkPermissionsSilent();
// //       if (!hasPermission) {
// //         print('Permissions not granted for continuous location updates');
// //         return;
// //       }
// //
// //       // Start timer for periodic updates (every 5 minutes)
// //       _locationTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
// //         if (_isUpdatingLocation) return; // Prevent overlapping updates
// //         await _updateLocationSilent();
// //       });
// //
// //       print('✅ Periodic location updates started (every 5 minutes)');
// //     } catch (e) {
// //       print('❌ Error starting periodic location updates: $e');
// //     }
// //   }
// //
// //   // 📍 Silent permission check (no UI prompts for continuous mode)
// //   Future<bool> _checkPermissionsSilent() async {
// //     // Check if location service is enabled
// //     bool serviceEnabled = await _location.serviceEnabled();
// //     if (!serviceEnabled) {
// //       return false; // Silent fail - user needs to enable manually
// //     }
// //
// //     // Check permission
// //     PermissionStatus permissionGranted = await _location.hasPermission();
// //     if (permissionGranted == PermissionStatus.denied) {
// //       permissionGranted = await _location.requestPermission();
// //       if (permissionGranted != PermissionStatus.granted &&
// //           permissionGranted != PermissionStatus.grantedLimited) {
// //         return false;
// //       }
// //     }
// //
// //     // Handle "denied forever" case (Android)
// //     if (permissionGranted == PermissionStatus.deniedForever) {
// //       return false;
// //     }
// //
// //     return true;
// //   }
// //
// //   // 📍 Silent location update (no UI feedback, used for continuous updates)
// //   Future<void> _updateLocationSilent() async {
// //     if (_isUpdatingLocation) return;
// //
// //     _isUpdatingLocation = true;
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final String? baseUrl = prefs.getString('url');
// //       final String? lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         print('Silent location update skipped: URL or LID not found');
// //         return;
// //       }
// //
// //       final bool hasPermission = await _checkPermissionsSilent();
// //       if (!hasPermission) {
// //         print('Permissions missing for silent location update');
// //         return;
// //       }
// //
// //       final LocationData locationData = await _location.getLocation().timeout(
// //         const Duration(seconds: 15),
// //         onTimeout: () {
// //           throw Exception('Location request timed out');
// //         },
// //       );
// //
// //       _lastUpdateTime = DateTime.now();
// //       print('Silent location acquired: Lat ${locationData.latitude}, Lng ${locationData.longitude} at ${_lastUpdateTime?.toString()}');
// //
// //       final Uri url = Uri.parse('$baseUrl/update_patient_location/');
// //
// //       final response = await http.post(
// //         url,
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //         body: {
// //           'lid': lid,
// //           'latitude': locationData.latitude.toString(),
// //           'longitude': locationData.longitude.toString(),
// //           if (locationData.accuracy != null) 'accuracy': locationData.accuracy.toString(),
// //           'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(), // Optional: send timestamp
// //         },
// //       ).timeout(const Duration(seconds: 10));
// //
// //       if (response.statusCode == 200) {
// //         print('✅ Silent location updated successfully on server!');
// //         // Optional: Show a subtle snackbar every few updates if desired
// //         // if (_lastUpdateTime!.difference(DateTime.now().subtract(Duration(hours: 1))) < Duration(minutes: 5)) {
// //         //   if (mounted) {
// //         //     ScaffoldMessenger.of(context).showSnackBar(
// //         //       SnackBar(content: Text('Location updated 📍'), duration: Duration(seconds: 1)),
// //         //     );
// //         //   }
// //         // }
// //       } else {
// //         print('❌ Silent location server error: ${response.statusCode}\n${response.body}');
// //       }
// //     } catch (e) {
// //       print('⚠️ Silent location error: $e');
// //     } finally {
// //       _isUpdatingLocation = false;
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       extendBodyBehindAppBar: true,
// //       appBar: AppBar(
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //         title: Text(
// //           "Alzheimer's Detections",
// //           style: TextStyle(
// //             color: Colors.black,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         leading: Padding(
// //           padding: const EdgeInsets.all(8.0),
// //           child: CircleAvatar(
// //             backgroundColor: Colors.grey[300],
// //             child: Icon(Icons.account_circle, color: Colors.grey),
// //           ),
// //         ),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.notifications_outlined, color: Colors.black),
// //             onPressed: () {},
// //           ),
// //         ],
// //       ),
// //       body: AnimatedBuilder(
// //         animation: _animation,
// //         builder: (context, child) {
// //           return Container(
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 begin: Alignment.centerLeft,
// //                 end: Alignment.centerRight,
// //                 colors: [
// //                   Colors.purple[100]!,
// //                   Colors.purple[50]!,
// //                   Colors.purple[100]!,
// //                 ],
// //
// //               ),
// //             ),
// //             child: WillPopScope(
// //               onWillPop: ()async{
// //                 Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home()));
// //                 return false;
// //               },
// //               child: SingleChildScrollView(
// //                 padding: EdgeInsets.fromLTRB(16.0, MediaQuery.of(context).padding.top + 80, 16.0, 16.0),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     // Title
// //                     Row(
// //                       children: [
// //                         Icon(Icons.masks, color: Colors.purple),
// //                         SizedBox(width: 8),
// //                         Expanded(
// //                           child: Text(
// //                             "Welcome Back, $companionName",
// //                             style: TextStyle(
// //                               fontSize: 24,
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.black,
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 24),
// //
// //                     // Optional: Show last update time
// //                     if (_lastUpdateTime != null)
// //                       Text(
// //                         'Last location update: ${_lastUpdateTime!.toString().substring(11, 16)}',
// //                         style: TextStyle(
// //                           color: Colors.grey,
// //                           fontSize: 14,
// //                           fontStyle: FontStyle.italic,
// //                         ),
// //                       ),
// //                     SizedBox(height: 24),
// //
// //                     // Quick Actions Section
// //                     Row(
// //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                       children: [
// //                         Text(
// //                           "Quick Actions",
// //                           style: TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 16),
// //
// //                     // Grid of Action Cards (styled like category cards)
// //                     GridView.count(
// //                       shrinkWrap: true,
// //                       physics: NeverScrollableScrollPhysics(),
// //                       crossAxisCount: 2,
// //                       crossAxisSpacing: 16,
// //                       mainAxisSpacing: 16,
// //                       childAspectRatio: 1.1,
// //                       children: [
// //                         _buildActionCard(
// //                           "Profile",
// //                           Icons.person,
// //                           Colors.purple,
// //                               () => Navigator.push(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientProfilePage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           " Alerts",
// //                           Icons.camera,
// //                           Colors.green,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientSafeZoneAlertsPage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Notification",
// //                           Icons.notification_add,
// //                           Colors.blue,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientNotificationPage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Messages",
// //                           Icons.message,
// //                           Colors.pink,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientViewOwnMessage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Logout",
// //                           Icons.logout,
// //                           Colors.blue,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 16),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   Widget _buildActionCard(
// //       String title, IconData icon, Color color, VoidCallback onTap) {
// //     return Card(
// //       color: Colors.purple[50],
// //       child: InkWell(
// //         onTap: onTap,
// //         borderRadius: BorderRadius.circular(20),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16.0),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               CircleAvatar(
// //                 radius: 25,
// //                 backgroundColor: color.withOpacity(.2),
// //                 child: Icon(icon, color: color, size: 30),
// //               ),
// //               const SizedBox(height: 10),
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 16,
// //                 ),
// //                 textAlign: TextAlign.center,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
//
//
//
//
//
//
// //
// //
// // import 'dart:async';
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/painting.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:location/location.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:vlm/patient/patient%20view%20familiar.dart';
// // import 'package:vlm/patient/view%20get%20notification.dart';
// // import 'package:vlm/patient/view%20user_safezone%20emergency%20alert.dart';
// // import 'package:vlm/patient/view_own_message.dart';
// //
// // import '../login.dart';
// // import '../reminder/medicine reminder.dart';
// // import 'View profile and caretaer.dart';
// // import 'face detection new.dart';
// // import 'get medicine notification.dart';
// // import 'location updation.dart';
// // import 'ocr detect new.dart';
// // import 'ocr.dart';
// //
// // class Patient_home extends StatefulWidget {
// //   @override
// //   _Patient_homeState createState() => _Patient_homeState();
// // }
// //
// // class _Patient_homeState extends State<Patient_home> with TickerProviderStateMixin {
// //   String companionName = "Welcome User";
// //
// //   final FlutterLocalNotificationsPlugin _notifications =
// //   FlutterLocalNotificationsPlugin();
// //
// //   final Location _location = Location();
// //   Timer? _locationTimer;
// //   bool _isUpdatingLocation = false;
// //   DateTime? _lastUpdateTime;
// //
// //   late AnimationController _controller;
// //   late Animation<double> _animation;
// //   int _currentIndex = 0;
// //
// //   // Add timer and shown alerts tracking
// //   Timer? _safeZoneAlertTimer;
// //   List<String> _shownSafeZoneAlertIds = [];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _initNotification();
// //     _fetchMedicationAndNotify();
// //     _startPeriodicLocationUpdates();
// //
// //     // Start polling safe zone alerts every 30 seconds
// //     _safeZoneAlertTimer =
// //         Timer.periodic(const Duration(seconds: 30), (_) => _fetchSafeZoneAlertsAndNotify());
// //
// //     _controller = AnimationController(
// //       duration: const Duration(seconds: 4),
// //       vsync: this,
// //     )..repeat(reverse: true);
// //     _animation = Tween<double>(
// //       begin: 0.0,
// //       end: 1.0,
// //     ).animate(CurvedAnimation(
// //       parent: _controller,
// //       curve: Curves.easeInOut,
// //     ));
// //   }
// //
// //   @override
// //   void dispose() {
// //     _locationTimer?.cancel();
// //     _safeZoneAlertTimer?.cancel();
// //     _controller.dispose();
// //     super.dispose();
// //   }
// //
// //   Future<void> _initNotification() async {
// //     const AndroidInitializationSettings androidSettings =
// //     AndroidInitializationSettings('@mipmap/ic_launcher');
// //
// //     const InitializationSettings settings =
// //     InitializationSettings(android: androidSettings);
// //
// //     await _notifications.initialize(settings);
// //   }
// //
// //   // Existing medicine reminder notification - unchanged, 1 argument
// //   Future<void> _showNotification(String medicineName) async {
// //     const AndroidNotificationDetails androidDetails =
// //     AndroidNotificationDetails(
// //       'medicine_channel',
// //       'Medicine Reminder',
// //       importance: Importance.max,
// //       priority: Priority.high,
// //     );
// //
// //     const NotificationDetails details =
// //     NotificationDetails(android: androidDetails);
// //
// //     await _notifications.show(
// //       DateTime.now().millisecondsSinceEpoch ~/ 1000,
// //       '💊 Medicine Reminder',
// //       'Take $medicineName in 2 minutes',
// //       details,
// //     );
// //   }
// //
// //   // New safe zone alert notification with 3 args to avoid conflict
// //   Future<void> _showSafeZoneNotification(String id, String title, String body) async {
// //     const androidDetails = AndroidNotificationDetails(
// //       'patient_home_channel',
// //       'Patient Home Notifications',
// //       channelDescription: 'Notifications for emergency alerts',
// //       importance: Importance.max,
// //       priority: Priority.high,
// //     );
// //
// //     const notificationDetails = NotificationDetails(android: androidDetails);
// //
// //     await _notifications.show(
// //       id.hashCode,
// //       title,
// //       body,
// //       notificationDetails,
// //     );
// //   }
// //
// //   // New function to fetch safe zone alerts and notify
// //   Future<void> _fetchSafeZoneAlertsAndNotify() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final baseUrl = prefs.getString('url');
// //       final lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         print('Safe zone alert check skipped: missing url or lid');
// //         return;
// //       }
// //
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/patient_safezone_alerts/'),
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //         body: {'lid': lid},
// //       );
// //
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //
// //         if (data['status'] == 'ok') {
// //           List<dynamic> alerts = data['alerts'];
// //
// //           for (var alert in alerts) {
// //             String alertId =
// //                 '${alert['date']}_${alert['time']}_${alert['latitude']}_${alert['longitude']}';
// //
// //             if (!_shownSafeZoneAlertIds.contains(alertId)) {
// //               await _showSafeZoneNotification(
// //                 alertId,
// //                 '🚨 Emergency Alert',
// //                 '${alert['message']} at ${alert['place']}',
// //               );
// //               _shownSafeZoneAlertIds.add(alertId);
// //             }
// //           }
// //         } else {
// //           print('Safe zone alerts server returned error: ${data['message']}');
// //         }
// //       } else {
// //         print('Safe zone alerts server error: ${response.statusCode}');
// //       }
// //     } catch (e) {
// //       print('Error fetching safe zone alerts: $e');
// //     }
// //   }
// //
// //   Future<void> _fetchMedicationAndNotify() async {
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String? url = sh.getString('url');
// //     String? lid = sh.getString('lid');
// //
// //     if (url == null || lid == null) return;
// //
// //     final response = await http.post(
// //       Uri.parse('$url/patient_view_own_Medication_reminder/'),
// //       body: {'lid': lid},
// //     );
// //
// //     final data = jsonDecode(response.body);
// //
// //     if (data['status'] == 'ok') {
// //       DateTime now = DateTime.now();
// //
// //       for (var n in data['data']) {
// //         DateTime date = DateTime.parse(n['date']);
// //         List time = n['taking_time'].split(':');
// //
// //         DateTime takingTime = DateTime(
// //           date.year,
// //           date.month,
// //           date.day,
// //           int.parse(time[0]),
// //           int.parse(time[1]),
// //         );
// //
// //         DateTime notifyTime = takingTime.subtract(const Duration(minutes: 2));
// //
// //         if (now.isAfter(notifyTime.subtract(const Duration(seconds: 30))) &&
// //             now.isBefore(notifyTime.add(const Duration(seconds: 30)))) {
// //           _showNotification(n['medicine_name']);
// //         }
// //       }
// //     }
// //   }
// //
// //   Future<void> _startPeriodicLocationUpdates() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final String? baseUrl = prefs.getString('url');
// //       final String? lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         print('Periodic location updates skipped: URL or LID not found');
// //         return;
// //       }
// //
// //       await _updateLocationSilent();
// //
// //       final bool hasPermission = await _checkPermissionsSilent();
// //       if (!hasPermission) {
// //         print('Permissions not granted for continuous location updates');
// //         return;
// //       }
// //
// //       _locationTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
// //         if (_isUpdatingLocation) return;
// //         await _updateLocationSilent();
// //       });
// //
// //       print('✅ Periodic location updates started (every 5 minutes)');
// //     } catch (e) {
// //       print('❌ Error starting periodic location updates: $e');
// //     }
// //   }
// //
// //   Future<bool> _checkPermissionsSilent() async {
// //     bool serviceEnabled = await _location.serviceEnabled();
// //     if (!serviceEnabled) {
// //       return false;
// //     }
// //
// //     PermissionStatus permissionGranted = await _location.hasPermission();
// //     if (permissionGranted == PermissionStatus.denied) {
// //       permissionGranted = await _location.requestPermission();
// //       if (permissionGranted != PermissionStatus.granted &&
// //           permissionGranted != PermissionStatus.grantedLimited) {
// //         return false;
// //       }
// //     }
// //
// //     if (permissionGranted == PermissionStatus.deniedForever) {
// //       return false;
// //     }
// //
// //     return true;
// //   }
// //
// //   Future<void> _updateLocationSilent() async {
// //     if (_isUpdatingLocation) return;
// //
// //     _isUpdatingLocation = true;
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final String? baseUrl = prefs.getString('url');
// //       final String? lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) {
// //         print('Silent location update skipped: URL or LID not found');
// //         return;
// //       }
// //
// //       final bool hasPermission = await _checkPermissionsSilent();
// //       if (!hasPermission) {
// //         print('Permissions missing for silent location update');
// //         return;
// //       }
// //
// //       final LocationData locationData = await _location.getLocation().timeout(
// //         const Duration(seconds: 15),
// //         onTimeout: () {
// //           throw Exception('Location request timed out');
// //         },
// //       );
// //
// //       _lastUpdateTime = DateTime.now();
// //       print(
// //           'Silent location acquired: Lat ${locationData.latitude}, Lng ${locationData.longitude} at ${_lastUpdateTime?.toString()}');
// //
// //       final Uri url = Uri.parse('$baseUrl/update_patient_location/');
// //
// //       final response = await http.post(
// //         url,
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //         body: {
// //           'lid': lid,
// //           'latitude': locationData.latitude.toString(),
// //           'longitude': locationData.longitude.toString(),
// //           if (locationData.accuracy != null)
// //             'accuracy': locationData.accuracy.toString(),
// //           'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(),
// //         },
// //       ).timeout(const Duration(seconds: 10));
// //
// //       if (response.statusCode == 200) {
// //         print('✅ Silent location updated successfully on server!');
// //       } else {
// //         print('❌ Silent location server error: ${response.statusCode}\n${response.body}');
// //       }
// //     } catch (e) {
// //       print('⚠️ Silent location error: $e');
// //     } finally {
// //       _isUpdatingLocation = false;
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       extendBodyBehindAppBar: true,
// //       appBar: AppBar(
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //         title: Text(
// //           "Alzheimer's Detections",
// //           style: TextStyle(
// //             color: Colors.black,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),
// //         leading: Padding(
// //           padding: const EdgeInsets.all(8.0),
// //           child: CircleAvatar(
// //             backgroundColor: Colors.grey[300],
// //             child: Icon(Icons.account_circle, color: Colors.grey),
// //           ),
// //         ),
// //         actions: [
// //           IconButton(
// //             icon: Icon(Icons.notifications_outlined, color: Colors.black),
// //             onPressed: () {},
// //           ),
// //         ],
// //       ),
// //       body: AnimatedBuilder(
// //         animation: _animation,
// //         builder: (context, child) {
// //           return Container(
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 begin: Alignment.centerLeft,
// //                 end: Alignment.centerRight,
// //                 colors: [
// //                   Colors.purple[100]!,
// //                   Colors.purple[50]!,
// //                   Colors.purple[100]!,
// //                 ],
// //               ),
// //             ),
// //             child: WillPopScope(
// //               onWillPop: () async {
// //                 Navigator.push(context,
// //                     MaterialPageRoute(builder: (context) => Patient_home()));
// //                 return false;
// //               },
// //               child: SingleChildScrollView(
// //                 padding: EdgeInsets.fromLTRB(
// //                     16.0, MediaQuery.of(context).padding.top + 80, 16.0, 16.0),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         Icon(Icons.masks, color: Colors.purple),
// //                         SizedBox(width: 8),
// //                         Expanded(
// //                           child: Text(
// //                             "Welcome Back, $companionName",
// //                             style: TextStyle(
// //                               fontSize: 24,
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.black,
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 24),
// //                     if (_lastUpdateTime != null)
// //                       Text(
// //                         'Last location update: ${_lastUpdateTime!.toString().substring(11, 16)}',
// //                         style: TextStyle(
// //                           color: Colors.grey,
// //                           fontSize: 14,
// //                           fontStyle: FontStyle.italic,
// //                         ),
// //                       ),
// //                     SizedBox(height: 24),
// //                     Row(
// //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                       children: [
// //                         Text(
// //                           "Quick Actions",
// //                           style: TextStyle(
// //                             fontSize: 20,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 16),
// //                     GridView.count(
// //                       shrinkWrap: true,
// //                       physics: NeverScrollableScrollPhysics(),
// //                       crossAxisCount: 2,
// //                       crossAxisSpacing: 16,
// //                       mainAxisSpacing: 16,
// //                       childAspectRatio: 1.1,
// //                       children: [
// //                         _buildActionCard(
// //                           "Profile",
// //                           Icons.person,
// //                           Colors.purple,
// //                               () => Navigator.push(
// //                             context,
// //                             MaterialPageRoute(
// //                                 builder: (_) => PatientProfilePage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           " Alerts",
// //                           Icons.camera,
// //                           Colors.green,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(
// //                                 builder: (_) => Patient_view_safezone_alerts()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Notification",
// //                           Icons.notification_add,
// //                           Colors.blue,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(
// //                                 // builder: (_) => PatientNotificationPage()),
// //                                 // builder: (_) => MedicationReminderPage()),
// //                                 builder: (_) => PillsReminder()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Messages",
// //                           Icons.message,
// //                           Colors.pink,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(
// //                                 builder: (_) => PatientViewOwnMessage()),
// //                           ),
// //                         ),
// //
// //                         _buildActionCard(
// //                           "Face",
// //                           Icons.face,
// //                           Colors.blue[700]!,
// //                               () {
// //                             Navigator.push(
// //                               context,
// //                               MaterialPageRoute(
// //                                 builder: (context) => FaceRecognitionPage(),
// //                               ),
// //                             );
// //                           },
// //                         ),
// //
// //                         // _buildActionCard(
// //                         //   "OCR",
// //                         //   Icons.scanner,
// //                         //   Colors.blue[700]!,
// //                         //       () {
// //                         //     Navigator.push(
// //                         //       context,
// //                         //       MaterialPageRoute(
// //                         //         builder: (context) => OCRCameraPage(),
// //                         //       ),
// //                         //     );
// //                         //   },
// //                         // ),
// //  _buildActionCard(
// //                           "Familiar",
// //                           Icons.person,
// //                           Colors.blue[700]!,
// //                               () {
// //                             Navigator.push(
// //                               context,
// //                               MaterialPageRoute(
// //                                 builder: (context) => View_Patient_FamiliarPerson(title: '',),
// //                               ),
// //                             );
// //                           },
// //                         ),
// //
// //                         _buildActionCard(
// //                           "Logout",
// //                           Icons.logout,
// //                           Colors.blue,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(
// //                                 builder: (_) => MyLoginPage(title: '')),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: 16),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   Widget _buildActionCard(
// //       String title, IconData icon, Color color, VoidCallback onTap) {
// //     return Card(
// //       color: Colors.purple[50],
// //       child: InkWell(
// //         onTap: onTap,
// //         borderRadius: BorderRadius.circular(20),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16.0),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               CircleAvatar(
// //                 radius: 25,
// //                 backgroundColor: color.withOpacity(.2),
// //                 child: Icon(icon, color: color, size: 30),
// //               ),
// //               const SizedBox(height: 10),
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 16,
// //                 ),
// //                 textAlign: TextAlign.center,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
//
//
//
//
//
//
//
//
//
// //
// // import 'dart:async';
// // import 'dart:convert';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:location/location.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:vlm/patient/view%20user_safezone%20emergency%20alert.dart';
// //
// // import '../login.dart';
// // import '../reminder/medicine reminder.dart'; // ← your PillsReminder page
// // import 'View profile and caretaer.dart';
// // import 'face detection new.dart';
// // import 'get medicine notification.dart';
// // import 'location updation.dart';
// // import 'ocr detect new.dart';
// // import 'ocr.dart';
// // import 'patient view familiar.dart';
// // import 'view get notification.dart';
// // import 'view_own_message.dart';
// //
// // class Patient_home extends StatefulWidget {
// //   const Patient_home({super.key});
// //
// //   @override
// //   State<Patient_home> createState() => _Patient_homeState();
// // }
// //
// // class _Patient_homeState extends State<Patient_home> with TickerProviderStateMixin {
// //   String companionName = "Welcome User";
// //
// //   final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
// //   final Location _location = Location();
// //
// //   Timer? _locationTimer;
// //   Timer? _medicineCheckTimer;
// //   Timer? _safeZoneAlertTimer;
// //
// //   bool _isUpdatingLocation = false;
// //   DateTime? _lastUpdateTime;
// //
// //   late AnimationController _controller;
// //   late Animation<double> _animation;
// //
// //   // Track shown safe zone alerts to avoid duplicates
// //   List<String> _shownSafeZoneAlertIds = [];
// //
// //   // Medicine reminder state
// //   List<Map<String, dynamic>> _medicines = [];
// //   bool _hasShownWelcomeAndSummary = false;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     _initNotifications();
// //     _startMedicineReminderSystem();
// //     _startPeriodicLocationUpdates();
// //
// //     // Safe zone alerts polling
// //     _safeZoneAlertTimer = Timer.periodic(
// //       const Duration(seconds: 30),
// //           (_) => _fetchSafeZoneAlertsAndNotify(),
// //     );
// //
// //     // Animation
// //     _controller = AnimationController(
// //       duration: const Duration(seconds: 4),
// //       vsync: this,
// //     )..repeat(reverse: true);
// //
// //     _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
// //       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     _locationTimer?.cancel();
// //     _medicineCheckTimer?.cancel();
// //     _safeZoneAlertTimer?.cancel();
// //     _controller.dispose();
// //     super.dispose();
// //   }
// //
// //   // ────────────────────────────────────────────────
// //   //  Notification Initialization
// //   // ────────────────────────────────────────────────
// //
// //   Future<void> _initNotifications() async {
// //     const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
// //     const initSettings = InitializationSettings(android: androidSettings);
// //     await _notificationsPlugin.initialize(initSettings);
// //
// //     // Create medicine reminders channel
// //     const channel = AndroidNotificationChannel(
// //       'medicine_reminders',
// //       'Medicine Reminders',
// //       description: 'Reminders to take your medicines',
// //       importance: Importance.max,
// //       playSound: true,
// //       enableVibration: true,
// //     );
// //
// //     final androidImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
// //     await androidImpl?.createNotificationChannel(channel);
// //   }
// //
// //   // ────────────────────────────────────────────────
// //   //  Medicine Reminder System (view_my_medicines)
// //   // ────────────────────────────────────────────────
// //
// //   Future<void> _startMedicineReminderSystem() async {
// //     // Load medicines once and show welcome + summary
// //     await _loadMedicinesAndShowInitialNotifications();
// //
// //     // Then start periodic checking
// //     _medicineCheckTimer = Timer.periodic(
// //       const Duration(seconds: 30),
// //           (_) => _checkAndSendMedicineReminders(),
// //     );
// //   }
// //
// //   Future<void> _loadMedicinesAndShowInitialNotifications() async {
// //     final meds = await _fetchMyMedicines();
// //     if (meds.isEmpty) return;
// //
// //     setState(() => _medicines = meds);
// //
// //     if (!_hasShownWelcomeAndSummary) {
// //       await _showWelcomeNotification();
// //       await Future.delayed(const Duration(seconds: 2));
// //       await _showMedicineScheduleSummary(meds);
// //       _hasShownWelcomeAndSummary = true;
// //     }
// //   }
// //
// //   Future<List<Map<String, dynamic>>> _fetchMyMedicines() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final baseUrl = prefs.getString('url')?.trim();
// //       final lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null || baseUrl.isEmpty) return [];
// //
// //       final uri = Uri.parse('$baseUrl/view_my_medicines/');
// //
// //       final response = await http.post(
// //         uri,
// //         body: {'lid': lid},
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //       );
// //
// //       if (response.statusCode != 200) return [];
// //
// //       final json = jsonDecode(response.body);
// //       if (json['status'] != 'success') return [];
// //
// //       final dataList = json['data'] as List?;
// //       return dataList?.cast<Map<String, dynamic>>() ?? [];
// //     } catch (e) {
// //       debugPrint('Medicine fetch error: $e');
// //       return [];
// //     }
// //   }
// //
// //   Future<void> _checkAndSendMedicineReminders() async {
// //     final now = DateTime.now();
// //
// //     for (final med in _medicines) {
// //       final timeStr = med['taking_time'] as String?;
// //       final scheduledTime = _parseMedicineTime(timeStr);
// //       if (scheduledTime == null) continue;
// //
// //       final remindTime = scheduledTime.subtract(const Duration(minutes: 5));
// //
// //       if (_isSameMinute(remindTime, now)) {
// //         final name = med['medicine_name'] as String? ?? 'Medicine';
// //         final dosage = med['dosage'] as String? ?? '-';
// //         final food = med['after_food_or_before_food'] as String? ?? '';
// //
// //         await _notificationsPlugin.show(
// //           name.hashCode ^ timeStr.hashCode,
// //           '⏰ Time to take $name',
// //           'In 5 minutes • Dosage: $dosage • $food',
// //           const NotificationDetails(
// //             android: AndroidNotificationDetails(
// //               'medicine_reminders',
// //               'Medicine Reminders',
// //               importance: Importance.max,
// //               priority: Priority.high,
// //               playSound: true,
// //               enableVibration: true,
// //             ),
// //           ),
// //         );
// //       }
// //     }
// //   }
// //
// //   DateTime? _parseMedicineTime(String? timeStr) {
// //     if (timeStr == null || timeStr.trim().isEmpty) return null;
// //
// //     try {
// //       var cleaned = timeStr.trim().toUpperCase();
// //       final match = RegExp(r'^(\d{1,2})[:.]?(\d{2})\s*(AM|PM)?$').firstMatch(cleaned);
// //       if (match == null) return null;
// //
// //       var hour = int.parse(match.group(1)!);
// //       final minute = int.parse(match.group(2)!);
// //       final period = match.group(3)?.toUpperCase();
// //
// //       if (period == 'PM' && hour != 12) hour += 12;
// //       if (period == 'AM' && hour == 12) hour = 0;
// //
// //       final now = DateTime.now();
// //       return DateTime(now.year, now.month, now.day, hour, minute);
// //     } catch (_) {
// //       return null;
// //     }
// //   }
// //
// //   bool _isSameMinute(DateTime a, DateTime b) {
// //     return a.year == b.year &&
// //         a.month == b.month &&
// //         a.day == b.day &&
// //         a.hour == b.hour &&
// //         a.minute == b.minute;
// //   }
// //
// //   Future<void> _showWelcomeNotification() async {
// //     await _notificationsPlugin.show(
// //       1000,
// //       '👋 Welcome back to Alzhimers App',
// //       'Your medicine reminders are active. Stay healthy!',
// //       const NotificationDetails(
// //         android: AndroidNotificationDetails(
// //           'medicine_reminders',
// //           'Medicine Reminders',
// //           importance: Importance.high,
// //           priority: Priority.high,
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Future<void> _showMedicineScheduleSummary(List<Map<String, dynamic>> meds) async {
// //     if (meds.isEmpty) return;
// //
// //     final buffer = StringBuffer('Today you have ${meds.length} medicine${meds.length == 1 ? '' : 's'}:\n');
// //     for (final m in meds) {
// //       buffer.writeln('• ${m['medicine_name']} – ${m['taking_time']}');
// //     }
// //
// //     await _notificationsPlugin.show(
// //       3000,
// //       '📅 Your Medicine Schedule',
// //       buffer.toString().trim(),
// //       const NotificationDetails(
// //         android: AndroidNotificationDetails(
// //           'medicine_reminders',
// //           'Medicine Reminders',
// //           importance: Importance.high,
// //           priority: Priority.high,
// //         ),
// //       ),
// //     );
// //   }
// //
// //   // ────────────────────────────────────────────────
// //   //  Safe Zone Alerts (unchanged)
// //   // ────────────────────────────────────────────────
// //
// //   Future<void> _fetchSafeZoneAlertsAndNotify() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final baseUrl = prefs.getString('url');
// //       final lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) return;
// //
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/patient_safezone_alerts/'),
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //         body: {'lid': lid},
// //       );
// //
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         if (data['status'] == 'ok') {
// //           final alerts = data['alerts'] as List? ?? [];
// //
// //           for (final alert in alerts) {
// //             final alertId = '${alert['date']}_${alert['time']}_${alert['latitude']}_${alert['longitude']}';
// //
// //             if (!_shownSafeZoneAlertIds.contains(alertId)) {
// //               await _notificationsPlugin.show(
// //                 alertId.hashCode,
// //                 '🚨 Emergency Alert',
// //                 '${alert['message']} at ${alert['place']}',
// //                 const NotificationDetails(
// //                   android: AndroidNotificationDetails(
// //                     'patient_home_channel',
// //                     'Patient Home Notifications',
// //                     importance: Importance.max,
// //                     priority: Priority.high,
// //                   ),
// //                 ),
// //               );
// //               _shownSafeZoneAlertIds.add(alertId);
// //             }
// //           }
// //         }
// //       }
// //     } catch (e) {
// //       debugPrint('Safe zone alert error: $e');
// //     }
// //   }
// //
// //   // ────────────────────────────────────────────────
// //   //  Location Updates (unchanged)
// //   // ────────────────────────────────────────────────
// //
// //   Future<void> _startPeriodicLocationUpdates() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final baseUrl = prefs.getString('url');
// //       final lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) return;
// //
// //       await _updateLocationSilent();
// //
// //       final hasPermission = await _checkLocationPermissions();
// //       if (!hasPermission) return;
// //
// //       _locationTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
// //         if (_isUpdatingLocation) return;
// //         await _updateLocationSilent();
// //       });
// //     } catch (e) {
// //       debugPrint('Location setup error: $e');
// //     }
// //   }
// //
// //   Future<bool> _checkLocationPermissions() async {
// //     bool serviceEnabled = await _location.serviceEnabled();
// //     if (!serviceEnabled) return false;
// //
// //     PermissionStatus permission = await _location.hasPermission();
// //     if (permission == PermissionStatus.denied) {
// //       permission = await _location.requestPermission();
// //       if (permission != PermissionStatus.granted) return false;
// //     }
// //
// //     return permission != PermissionStatus.deniedForever;
// //   }
// //
// //   Future<void> _updateLocationSilent() async {
// //     if (_isUpdatingLocation) return;
// //     _isUpdatingLocation = true;
// //
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final baseUrl = prefs.getString('url');
// //       final lid = prefs.getString('lid');
// //
// //       if (baseUrl == null || lid == null) return;
// //
// //       final locationData = await _location.getLocation().timeout(const Duration(seconds: 15));
// //
// //       _lastUpdateTime = DateTime.now();
// //
// //       final uri = Uri.parse('$baseUrl/update_patient_location/');
// //
// //       final response = await http.post(
// //         uri,
// //         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
// //         body: {
// //           'lid': lid,
// //           'latitude': locationData.latitude.toString(),
// //           'longitude': locationData.longitude.toString(),
// //           if (locationData.accuracy != null) 'accuracy': locationData.accuracy.toString(),
// //           'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(),
// //         },
// //       );
// //
// //       if (response.statusCode == 200) {
// //         debugPrint('Location updated successfully');
// //       }
// //     } catch (e) {
// //       debugPrint('Location update failed: $e');
// //     } finally {
// //       _isUpdatingLocation = false;
// //     }
// //   }
// //
// //   // ────────────────────────────────────────────────
// //   //  UI
// //   // ────────────────────────────────────────────────
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       extendBodyBehindAppBar: true,
// //       appBar: AppBar(
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //         title: const Text(
// //           "Alzheimer's Detections",
// //           style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
// //         ),
// //         leading: Padding(
// //           padding: const EdgeInsets.all(8.0),
// //           child: CircleAvatar(
// //             backgroundColor: Colors.grey[300],
// //             child: const Icon(Icons.account_circle, color: Colors.grey),
// //           ),
// //         ),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.notifications_outlined, color: Colors.black),
// //             onPressed: () {},
// //           ),
// //         ],
// //       ),
// //       body: AnimatedBuilder(
// //         animation: _animation,
// //         builder: (context, child) {
// //           return Container(
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 begin: Alignment.centerLeft,
// //                 end: Alignment.centerRight,
// //                 colors: [
// //                   Colors.purple[100]!,
// //                   Colors.purple[50]!,
// //                   Colors.purple[100]!,
// //                 ],
// //               ),
// //             ),
// //             child: WillPopScope(
// //               onWillPop: () async {
// //                 Navigator.pushReplacement(
// //                   context,
// //                   MaterialPageRoute(builder: (context) => const Patient_home()),
// //                 );
// //                 return false;
// //               },
// //               child: SingleChildScrollView(
// //                 padding: EdgeInsets.fromLTRB(
// //                   16,
// //                   MediaQuery.of(context).padding.top + 80,
// //                   16,
// //                   16,
// //                 ),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         const Icon(Icons.masks, color: Colors.purple),
// //                         const SizedBox(width: 8),
// //                         Expanded(
// //                           child: Text(
// //                             "Welcome Back, $companionName",
// //                             style: const TextStyle(
// //                               fontSize: 24,
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.black,
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 12),
// //                     if (_lastUpdateTime != null)
// //                       Text(
// //                         'Last location update: ${_lastUpdateTime!.toString().substring(11, 16)}',
// //                         style: const TextStyle(
// //                           color: Colors.grey,
// //                           fontSize: 14,
// //                           fontStyle: FontStyle.italic,
// //                         ),
// //                       ),
// //                     const SizedBox(height: 24),
// //                     const Text(
// //                       "Quick Actions",
// //                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// //                     ),
// //                     const SizedBox(height: 16),
// //                     GridView.count(
// //                       shrinkWrap: true,
// //                       physics: const NeverScrollableScrollPhysics(),
// //                       crossAxisCount: 2,
// //                       crossAxisSpacing: 16,
// //                       mainAxisSpacing: 16,
// //                       childAspectRatio: 1.1,
// //                       children: [
// //                         _buildActionCard(
// //                           "Profile",
// //                           Icons.person,
// //                           Colors.purple,
// //                               () => Navigator.push(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientProfilePage()),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Alerts",
// //                           Icons.camera,
// //                           Colors.green,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => Patient_view_safezone_alerts()),
// //                           ),
// //                         ),
// //                         // _buildActionCard(
// //                         //   "Notification",
// //                         //   Icons.notification_add,
// //                         //   Colors.blue,
// //                         //       () => Navigator.push(
// //                         //     context,
// //                         //     MaterialPageRoute(builder: (_) => const PillsReminder()),
// //                         //   ),
// //                         // ),
// //                         _buildActionCard(
// //                           "Messages",
// //                           Icons.message,
// //                           Colors.pink,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => PatientViewOwnMessage()),
// //                           ),
// //                         ),
// //                         // _buildActionCard(
// //                         //   "Face",
// //                         //   Icons.face,
// //                         //   Colors.blue[700]!,
// //                         //       () => Navigator.push(
// //                         //     context,
// //                         //     MaterialPageRoute(builder: (_) => FaceRecognitionPage()),
// //                         //   ),
// //                         // ),
// //                         _buildActionCard(
// //                           "Familiar",
// //                           Icons.person,
// //                           Colors.blue[700]!,
// //                               () => Navigator.push(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => View_Patient_FamiliarPerson(title: '')),
// //                           ),
// //                         ),
// //                         _buildActionCard(
// //                           "Logout",
// //                           Icons.logout,
// //                           Colors.blue,
// //                               () => Navigator.pushReplacement(
// //                             context,
// //                             MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 24),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   Widget _buildActionCard(
// //       String title,
// //       IconData icon,
// //       Color color,
// //       VoidCallback onTap,
// //       ) {
// //     return Card(
// //       color: Colors.purple[50],
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// //       child: InkWell(
// //         onTap: onTap,
// //         borderRadius: BorderRadius.circular(20),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               CircleAvatar(
// //                 radius: 25,
// //                 backgroundColor: color.withOpacity(0.2),
// //                 child: Icon(icon, color: color, size: 30),
// //               ),
// //               const SizedBox(height: 10),
// //               Text(
// //                 title,
// //                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
// //                 textAlign: TextAlign.center,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
// import 'dart:async';
// import 'dart:convert';
//
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:http/http.dart' as http;
// import 'package:location/location.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:vlm/patient/view%20user_safezone%20emergency%20alert.dart';
//
// import '../blind/blind face.dart';
// import '../login.dart';
// import '../reminder/medicine reminder.dart'; // your PillsReminder page
// import 'View profile and caretaer.dart';
// import 'face detection new.dart';
// import 'location updation.dart';
// import 'ocr detect new.dart';
// import 'ocr.dart';
// import 'patient view familiar.dart';
// import 'view get notification.dart';
// import 'view_own_message.dart';
//
// class Patient_home extends StatefulWidget {
//   const   Patient_home({super.key});
//
//   @override
//   State<Patient_home> createState() => _Patient_homeState();
// }
//
// class _Patient_homeState extends State<Patient_home> with TickerProviderStateMixin {
//   String companionName = "Welcome User";
//
//   final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
//   final Location _location = Location();
//
//   Timer? _locationTimer;
//   Timer? _medicineCheckTimer;
//   Timer? _safeZoneTimer;
//
//   bool _isUpdatingLocation = false;
//   DateTime? _lastUpdateTime;
//
//   late AnimationController _controller;
//   late Animation<double> _animation;
//
//   // Medicine reminders
//   List<Map<String, dynamic>> _medicines = [];
//   bool _hasShownMedicineWelcome = false;
//
//   // Safe zone alerts deduplication
//   final Set<String> _seenSafeZoneAlertKeys = {};
//
//   @override
//   void initState() {
//     super.initState();
//
//     _initNotifications();
//     _startMedicineReminderSystem();
//     _startSafeZoneAlertNotifications();
//     _startPeriodicLocationUpdates();
//
//     _controller = AnimationController(
//       duration: const Duration(seconds: 4),
//       vsync: this,
//     )..repeat(reverse: true);
//
//     _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//   }
//
//   @override
//   void dispose() {
//     _locationTimer?.cancel();
//     _medicineCheckTimer?.cancel();
//     _safeZoneTimer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   // ────────────────────────────────────────────────
//   //  Notification Setup
//   // ────────────────────────────────────────────────
//
//   Future<void> _initNotifications() async {
//     const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const initSettings = InitializationSettings(android: androidInit);
//     await _notifications.initialize(initSettings);
//
//     // Medicine channel
//     await _notifications
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(const AndroidNotificationChannel(
//       'medicine_reminders',
//       'Medicine Reminders',
//       description: 'Reminders to take medicines',
//       importance: Importance.max,
//       playSound: true,
//     ));
//
//     // Safe zone emergency channel
//     await _notifications
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(const AndroidNotificationChannel(
//       'safezone_emergency',
//       'Safe Zone Emergency Alerts',
//       description: 'Urgent alerts when leaving safe zone',
//       importance: Importance.max,
//       // priority: Priority.high,
//       playSound: true,
//       enableVibration: true,
//       enableLights: true,
//       ledColor: Color(0xFFD32F2F),
//     ));
//   }
//
//   // ────────────────────────────────────────────────
//   //  Medicine Reminders (view_my_medicines)
//   // ────────────────────────────────────────────────
//
//   Future<void> _startMedicineReminderSystem() async {
//     await _loadMedicinesAndShowInitial();
//     _medicineCheckTimer = Timer.periodic(
//       const Duration(seconds: 30),
//           (_) => _checkAndNotifyMedicines(),
//     );
//   }
//
//   Future<void> _loadMedicinesAndShowInitial() async {
//     final meds = await _fetchMedicines();
//     if (meds.isEmpty) return;
//
//     setState(() => _medicines = meds);
//
//     if (!_hasShownMedicineWelcome) {
//       await _showWelcomeNotification();
//       await Future.delayed(const Duration(seconds: 2));
//       await _showMedicineSummary(meds);
//       _hasShownMedicineWelcome = true;
//     }
//   }
//
//   Future<List<Map<String, dynamic>>> _fetchMedicines() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final base = prefs.getString('url')?.trim();
//       final lid = prefs.getString('lid');
//
//       if (base == null || lid == null) return [];
//
//       final resp = await http.post(
//         Uri.parse('$base/view_my_medicines/'),
//         body: {'lid': lid},
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//       );
//
//       if (resp.statusCode != 200) return [];
//
//       final json = jsonDecode(resp.body);
//       if (json['status'] != 'success') return [];
//
//       return (json['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
//     } catch (_) {
//       return [];
//     }
//   }
//
//   Future<void> _checkAndNotifyMedicines() async {
//     final now = DateTime.now();
//     for (final med in _medicines) {
//       final timeStr = med['taking_time'] as String?;
//       final scheduled = _parseMedicineTime(timeStr);
//       if (scheduled == null) continue;
//
//       final remindAt = scheduled.subtract(const Duration(minutes: 5));
//       if (!_isSameMinute(remindAt, now)) continue;
//
//       final name = med['medicine_name'] as String? ?? 'Medicine';
//       final dosage = med['dosage'] as String? ?? '-';
//       final food = med['after_food_or_before_food'] as String? ?? '';
//
//       await _notifications.show(
//         name.hashCode ^ timeStr.hashCode,
//         '⏰ Time to take $name',
//         'In 5 min • $dosage • $food',
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'medicine_reminders',
//             'Medicine Reminders',
//             importance: Importance.max,
//             priority: Priority.high,
//             playSound: true,
//           ),
//         ),
//       );
//     }
//   }
//
//   DateTime? _parseMedicineTime(String? str) {
//     if (str == null || str.trim().isEmpty) return null;
//     try {
//       var clean = str.trim().toUpperCase();
//       final match = RegExp(r'^(\d{1,2})[:.]?(\d{2})\s*(AM|PM)?$').firstMatch(clean);
//       if (match == null) return null;
//
//       var h = int.parse(match.group(1)!);
//       final m = int.parse(match.group(2)!);
//       final p = match.group(3)?.toUpperCase();
//
//       if (p == 'PM' && h != 12) h += 12;
//       if (p == 'AM' && h == 12) h = 0;
//
//       final n = DateTime.now();
//       return DateTime(n.year, n.month, n.day, h, m);
//     } catch (_) {
//       return null;
//     }
//   }
//
//   bool _isSameMinute(DateTime a, DateTime b) =>
//       a.year == b.year && a.month == b.month && a.day == b.day && a.hour == b.hour && a.minute == b.minute;
//
//   Future<void> _showWelcomeNotification() async {
//     await _notifications.show(
//       1000,
//       '👋 Welcome back',
//       'Medicine reminders are active',
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'medicine_reminders',
//           'Medicine Reminders',
//           importance: Importance.high,
//         ),
//       ),
//     );
//   }
//
//   Future<void> _showMedicineSummary(List<Map<String, dynamic>> meds) async {
//     if (meds.isEmpty) return;
//     final sb = StringBuffer('You have ${meds.length} medicine(s):\n');
//     for (final m in meds) {
//       sb.writeln('• ${m['medicine_name']} – ${m['taking_time']}');
//     }
//     await _notifications.show(
//       3000,
//       '📅 Medicine Schedule',
//       sb.toString().trim(),
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'medicine_reminders',
//           'Medicine Reminders',
//           importance: Importance.high,
//         ),
//       ),
//     );
//   }
//
//   // ────────────────────────────────────────────────
//   //  Safe Zone Emergency Notifications
//   // ────────────────────────────────────────────────
//
//   void _startSafeZoneAlertNotifications() {
//     _safeZoneTimer = Timer.periodic(
//       const Duration(seconds: 60),
//           (_) => _checkNewSafeZoneAlerts(),
//     );
//   }
//
//   Future<void> _checkNewSafeZoneAlerts() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final base = prefs.getString('url')?.trim();
//       final lid = prefs.getString('lid');
//
//       if (base == null || lid == null) return;
//
//       final resp = await http.post(
//         Uri.parse('$base/patient_safezone_alerts/'),
//         body: {'lid': lid},
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//       );
//
//       if (resp.statusCode != 200) return;
//
//       final json = jsonDecode(resp.body);
//       if (json['status'] != 'ok') return;
//
//       final List<dynamic> raw = json['alerts'] ?? [];
//       for (final item in raw.cast<Map<String, dynamic>>()) {
//         final key = '${item['date']}_${item['time']}_${item['latitude']}_${item['longitude']}';
//
//         if (_seenSafeZoneAlertKeys.contains(key)) continue;
//
//         final message = item['message'] ?? 'Patient left safe zone';
//         final place = item['place'] ?? 'Unknown location';
//
//         await _notifications.show(
//           key.hashCode,
//           '🚨 SAFE ZONE EMERGENCY',
//           '$message at $place',
//           const NotificationDetails(
//             android: AndroidNotificationDetails(
//               'safezone_emergency',
//               'Safe Zone Emergency Alerts',
//               importance: Importance.max,
//               priority: Priority.high,
//               playSound: true,
//               enableVibration: true,
//               enableLights: true,
//               fullScreenIntent: true,
//               color: Color(0xFFD32F2F),
//             ),
//           ),
//         );
//
//         _seenSafeZoneAlertKeys.add(key);
//       }
//     } catch (e) {
//       debugPrint('Safe zone alert notification error: $e');
//     }
//   }
//
//   // ────────────────────────────────────────────────
//   //  Location Updates (kept as-is)
//   // ────────────────────────────────────────────────
//
//   Future<void> _startPeriodicLocationUpdates() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//       final lid = prefs.getString('lid');
//
//       if (baseUrl == null || lid == null) return;
//
//       await _updateLocationSilent();
//
//       final hasPerm = await _checkLocationPermission();
//       if (!hasPerm) return;
//
//       _locationTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
//         if (_isUpdatingLocation) return;
//         await _updateLocationSilent();
//       });
//     } catch (_) {}
//   }
//
//   Future<bool> _checkLocationPermission() async {
//     bool service = await _location.serviceEnabled();
//     if (!service) return false;
//
//     PermissionStatus perm = await _location.hasPermission();
//     if (perm == PermissionStatus.denied) {
//       perm = await _location.requestPermission();
//       if (perm != PermissionStatus.granted) return false;
//     }
//     return perm != PermissionStatus.deniedForever;
//   }
//
//   Future<void> _updateLocationSilent() async {
//     if (_isUpdatingLocation) return;
//     _isUpdatingLocation = true;
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final baseUrl = prefs.getString('url');
//       final lid = prefs.getString('lid');
//
//       if (baseUrl == null || lid == null) return;
//
//       final loc = await _location.getLocation().timeout(const Duration(seconds: 15));
//
//       _lastUpdateTime = DateTime.now();
//
//       await http.post(
//         Uri.parse('$baseUrl/update_patient_location/'),
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: {
//           'lid': lid,
//           'latitude': loc.latitude.toString(),
//           'longitude': loc.longitude.toString(),
//           if (loc.accuracy != null) 'accuracy': loc.accuracy.toString(),
//           'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(),
//         },
//       );
//     } catch (_) {
//     } finally {
//       _isUpdatingLocation = false;
//     }
//   }
//
//   // ────────────────────────────────────────────────
//   //  UI – Quick Actions Grid
//   // ────────────────────────────────────────────────
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: const Text(
//           "Alzheimer's Detections",
//           style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
//         ),
//         leading: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: CircleAvatar(
//             backgroundColor: Colors.grey[300],
//             child: const Icon(Icons.account_circle, color: Colors.grey),
//           ),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.notifications_outlined, color: Colors.black),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: AnimatedBuilder(
//         animation: _animation,
//         builder: (context, _) {
//           return Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight,
//                 colors: [Colors.purple[100]!, Colors.purple[50]!, Colors.purple[100]!],
//               ),
//             ),
//             child: WillPopScope(
//               onWillPop: () async {
//                 Navigator.pushReplacement(
//                   context,
//                   MaterialPageRoute(builder: (_) => const Patient_home()),
//                 );
//                 return false;
//               },
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.fromLTRB(
//                   16,
//                   MediaQuery.of(context).padding.top + 80,
//                   16,
//                   16,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         const Icon(Icons.masks, color: Colors.purple),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             "Welcome Back, $companionName",
//                             style: const TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     if (_lastUpdateTime != null)
//                       Text(
//                         'Last location: ${_lastUpdateTime!.toString().substring(11, 16)}',
//                         style: const TextStyle(color: Colors.grey, fontSize: 14, fontStyle: FontStyle.italic),
//                       ),
//                     const SizedBox(height: 24),
//                     const Text(
//                       "Quick Actions",
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 16),
//                     GridView.count(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 16,
//                       mainAxisSpacing: 16,
//                       childAspectRatio: 1.1,
//                       children: [
//                         _buildCard("Profile", Icons.person, Colors.purple, () => Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => PatientProfilePage()),
//                         )),
//                         _buildCard("Alerts", Icons.camera, Colors.green, () => Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) =>  Patient_view_safezone_alerts()),
//                         )),
//                         _buildCard("Notification", Icons.notification_add, Colors.blue, () => Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => const PillsReminder()),
//                         )),
//                         _buildCard("Messages", Icons.message, Colors.pink, () => Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => PatientViewOwnMessage()),
//                         )),
//           _buildCard(
//           "Face",
//           Icons.face,
//           Colors.blue[700]!,
//           () async {
//           await Future.delayed(Duration(milliseconds: 1500));
//
//           final cameras = await availableCameras();
//           final firstCamera = cameras.first;
//
//           Navigator.push(
//           context,
//           MaterialPageRoute(
//           builder: (_) => BlindDetectionPage_new(camera: firstCamera),
//           ),
//           );
//           },
//           ),
//                         _buildCard("Familiar", Icons.person, Colors.blue[700]!, () => Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => View_Patient_FamiliarPerson(title: '')),
//                         )),
//                         _buildCard("Logout", Icons.logout, Colors.blue, () => Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
//                         )),
//                       ],
//                     ),
//                     const SizedBox(height: 24),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildCard(String title, IconData icon, Color? color, VoidCallback onTap) {
//     return Card(
//       color: Colors.purple[50],
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircleAvatar(
//                 radius: 25,
//                 backgroundColor: color?.withOpacity(0.2),
//                 child: Icon(icon, color: color, size: 30),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 title,
//                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
















import 'dart:async';
import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/patient/view%20safe%20zone%20alert%20new.dart';

import '../blind/blind face.dart';
import '../login.dart';
import '../reminder/medicine reminder.dart';
import 'View profile and caretaer.dart';

import 'patient view familiar.dart';
import 'view_own_message.dart';

class Patient_home extends StatefulWidget {
  const Patient_home({super.key});

  @override
  State<Patient_home> createState() => _Patient_homeState();
}

class _Patient_homeState extends State<Patient_home> with TickerProviderStateMixin {
  String companionName = "Welcome User";

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final Location _location = Location();

  Timer? _locationTimer;
  Timer? _medicineCheckTimer;
  Timer? _safeZoneTimer;

  bool _isUpdatingLocation = false;
  DateTime? _lastUpdateTime;

  late AnimationController _controller;
  late Animation<double> _animation;

  // Medicine reminders
  List<Map<String, dynamic>> _medicines = [];
  bool _hasShownMedicineWelcome = false;

  // Safe zone alerts deduplication
  final Set<String> _seenSafeZoneAlertKeys = {};

  @override
  void initState() {
    super.initState();

    _initNotifications();
    _startMedicineReminderSystem();
    _startSafeZoneAlertNotifications();   // ← Safe Zone Alert Started
    _startPeriodicLocationUpdates();

    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _medicineCheckTimer?.cancel();
    _safeZoneTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ────────────────────────────────────────────────
  //  Notification Setup
  // ────────────────────────────────────────────────

  Future<void> _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _notifications.initialize(initSettings);

    // Medicine channel
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
      'medicine_reminders',
      'Medicine Reminders',
      description: 'Reminders to take medicines',
      importance: Importance.max,
      playSound: true,
    ));

    // Safe zone emergency channel
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
      'safezone_emergency',
      'Safe Zone Emergency Alerts',
      description: 'Urgent alerts when leaving safe zone',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      ledColor: Color(0xFFD32F2F),
    ));
  }

  // ────────────────────────────────────────────────
  //  Medicine Reminders (Existing - No Change)
  // ────────────────────────────────────────────────

  Future<void> _startMedicineReminderSystem() async {
    await _loadMedicinesAndShowInitial();
    _medicineCheckTimer = Timer.periodic(
      const Duration(seconds: 30),
          (_) => _checkAndNotifyMedicines(),
    );
  }

  Future<void> _loadMedicinesAndShowInitial() async {
    final meds = await _fetchMedicines();
    if (meds.isEmpty) return;

    setState(() => _medicines = meds);

    if (!_hasShownMedicineWelcome) {
      await _showWelcomeNotification();
      await Future.delayed(const Duration(seconds: 2));
      await _showMedicineSummary(meds);
      _hasShownMedicineWelcome = true;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchMedicines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final base = prefs.getString('url')?.trim();
      final lid = prefs.getString('lid');

      if (base == null || lid == null) return [];

      final resp = await http.post(
        Uri.parse('$base/view_my_medicines/'),
        body: {'lid': lid},
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      if (resp.statusCode != 200) return [];

      final json = jsonDecode(resp.body);
      if (json['status'] != 'success') return [];

      return (json['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<void> _checkAndNotifyMedicines() async {
    final now = DateTime.now();
    for (final med in _medicines) {
      final timeStr = med['taking_time'] as String?;
      final scheduled = _parseMedicineTime(timeStr);
      if (scheduled == null) continue;

      final remindAt = scheduled.subtract(const Duration(minutes: 5));
      if (!_isSameMinute(remindAt, now)) continue;

      final name = med['medicine_name'] as String? ?? 'Medicine';
      final dosage = med['dosage'] as String? ?? '-';
      final food = med['after_food_or_before_food'] as String? ?? '';

      await _notifications.show(
        name.hashCode ^ timeStr.hashCode,
        '⏰ Time to take $name',
        'In 5 min • $dosage • $food',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'medicine_reminders',
            'Medicine Reminders',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
        ),
      );
    }
  }

  DateTime? _parseMedicineTime(String? str) {
    if (str == null || str.trim().isEmpty) return null;
    try {
      var clean = str.trim().toUpperCase();
      final match = RegExp(r'^(\d{1,2})[:.]?(\d{2})\s*(AM|PM)?$').firstMatch(clean);
      if (match == null) return null;

      var h = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      final p = match.group(3)?.toUpperCase();

      if (p == 'PM' && h != 12) h += 12;
      if (p == 'AM' && h == 12) h = 0;

      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day, h, m);
    } catch (_) {
      return null;
    }
  }

  bool _isSameMinute(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day && a.hour == b.hour && a.minute == b.minute;

  Future<void> _showWelcomeNotification() async {
    await _notifications.show(
      1000,
      '👋 Welcome back',
      'Medicine reminders are active',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          'Medicine Reminders',
          importance: Importance.high,
        ),
      ),
    );
  }

  Future<void> _showMedicineSummary(List<Map<String, dynamic>> meds) async {
    if (meds.isEmpty) return;
    final sb = StringBuffer('You have ${meds.length} medicine(s):\n');
    for (final m in meds) {
      sb.writeln('• ${m['medicine_name']} – ${m['taking_time']}');
    }
    await _notifications.show(
      3000,
      '📅 Medicine Schedule',
      sb.toString().trim(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          'Medicine Reminders',
          importance: Importance.high,
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────
  //  Safe Zone Boundary Cross Alert (Improved)
  // ────────────────────────────────────────────────

  void _startSafeZoneAlertNotifications() {
    _safeZoneTimer = Timer.periodic(
      const Duration(seconds: 45),
          (_) => _checkNewSafeZoneAlerts(),
    );
  }

  Future<void> _checkNewSafeZoneAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final base = prefs.getString('url')?.trim();
      final lid = prefs.getString('lid');

      if (base == null || lid == null) return;

      final response = await http.post(
        Uri.parse('$base/patient_safezone_alerts/'),
        body: {'pid': lid},   // Change to 'lid' if your backend expects 'lid'
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      if (response.statusCode != 200) return;

      final json = jsonDecode(response.body);
      if (json['status'] != 'ok') return;

      final List<dynamic> alerts = json['alerts'] ?? [];

      for (final item in alerts) {
        final key = '${item['date']}_${item['time']}_${item['latitude']}_${item['longitude']}';

        if (_seenSafeZoneAlertKeys.contains(key)) continue;

        final message = item['message'] ?? 'You Are Outside of safe zone';
        final place = item['place'] ?? 'unknown';

        await _notifications.show(
          key.hashCode,
          '🚨 Safe Zone Alert',
          '$message\nplace: $place',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'safezone_emergency',
              'Safe Zone Emergency Alerts',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              enableLights: true,
              fullScreenIntent: true,
              color: Color(0xFFD32F2F),
              ledColor: Color(0xFFD32F2F),
              ledOnMs: 1000,
              ledOffMs: 500,
            ),
          ),
        );

        _seenSafeZoneAlertKeys.add(key);

        // In-app alert also
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🚨 $message', style: const TextStyle(color: Colors.white)),
              backgroundColor: Colors.red[700],
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Safe Zone Alert Error: $e');
    }
  }

  // ────────────────────────────────────────────────
  //  Location Updates (Existing - No Change)
  // ────────────────────────────────────────────────

  Future<void> _startPeriodicLocationUpdates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      final lid = prefs.getString('lid');

      if (baseUrl == null || lid == null) return;

      await _updateLocationSilent();

      final hasPerm = await _checkLocationPermission();
      if (!hasPerm) return;

      _locationTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
        if (_isUpdatingLocation) return;
        await _updateLocationSilent();
      });
    } catch (_) {}
  }

  Future<bool> _checkLocationPermission() async {
    bool service = await _location.serviceEnabled();
    if (!service) return false;

    PermissionStatus perm = await _location.hasPermission();
    if (perm == PermissionStatus.denied) {
      perm = await _location.requestPermission();
      if (perm != PermissionStatus.granted) return false;
    }
    return perm != PermissionStatus.deniedForever;
  }

  Future<void> _updateLocationSilent() async {
    if (_isUpdatingLocation) return;
    _isUpdatingLocation = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');
      final lid = prefs.getString('lid');

      if (baseUrl == null || lid == null) return;

      final loc = await _location.getLocation().timeout(const Duration(seconds: 15));

      _lastUpdateTime = DateTime.now();

      await http.post(
        Uri.parse('$baseUrl/update_patient_location/'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'lid': lid,
          'latitude': loc.latitude.toString(),
          'longitude': loc.longitude.toString(),
          if (loc.accuracy != null) 'accuracy': loc.accuracy.toString(),
          'timestamp': _lastUpdateTime!.millisecondsSinceEpoch.toString(),
        },
      );
    } catch (_) {
    } finally {
      _isUpdatingLocation = false;
    }
  }

  // ────────────────────────────────────────────────
  //  UI (Existing - No Change)
  // ────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Alzheimer's Detections",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.account_circle, color: Colors.grey),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.purple[100]!, Colors.purple[50]!, Colors.purple[100]!],
              ),
            ),
            child: WillPopScope(
              onWillPop: () async {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Patient_home()),
                );
                return false;
              },
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  MediaQuery.of(context).padding.top + 80,
                  16,
                  16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.masks, color: Colors.purple),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Welcome Back, $companionName",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_lastUpdateTime != null)
                      Text(
                        'Last location: ${_lastUpdateTime!.toString().substring(11, 16)}',
                        style: const TextStyle(color: Colors.grey, fontSize: 14, fontStyle: FontStyle.italic),
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      "Quick Actions",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        _buildCard("Profile", Icons.person, Colors.purple, () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PatientProfilePage()),
                        )),
                        _buildCard("Alerts", Icons.camera, Colors.green, () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Patient_alerts_new2222()),
                        )),
                        _buildCard("Notification", Icons.notification_add, Colors.blue, () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PillsReminder()),
                        )),
                        _buildCard("Messages", Icons.message, Colors.pink, () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => PatientViewOwnMessage()),
                        )),
                        _buildCard(
                          "Face",
                          Icons.face,
                          Colors.blue[700]!,
                              () async {
                            final cameras = await availableCameras();
                            final firstCamera = cameras.first;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlindDetectionPage_new(camera: firstCamera),
                              ),
                            );
                          },
                        ),
                        _buildCard("Familiar", Icons.person, Colors.blue[700]!, () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => View_Patient_FamiliarPerson(title: '')),
                        )),
                        _buildCard("Logout", Icons.logout, Colors.blue, () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => MyLoginPage(title: '')),
                        )),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(String title, IconData icon, Color? color, VoidCallback onTap) {
    return Card(
      color: Colors.purple[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color?.withOpacity(0.2),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}