//
//
//
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
//
// // --- Original Imports ---
//
//
// // --- SIMPLIFIED NOTIFICATION IMPORTS ---
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// // Global instance
// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
// FlutterLocalNotificationsPlugin();
//
// class GridItemData {
//   final String title;
//   final IconData icon;
//   final Widget targetPage;
//   final bool isViewAll;
//
//   GridItemData(this.title, this.icon, this.targetPage, {this.isViewAll = false});
// }
//
// class Pills_Reminder extends StatefulWidget {
//   const Pills_Reminder({super.key});
//
//   @override
//   State<Pills_Reminder> createState() => _Pills_ReminderState();
// }
//
// class _Pills_ReminderState extends State<Pills_Reminder> {
//   String _currentUserId = '';
//   late final SimpleNotificationService _notificationService;
//   List<Map<String, dynamic>> _medicines = [];
//   bool _notificationsShown = false;
//   Timer? _medicineCheckTimer;
//   Timer? _timeUpdateTimer;
//   String _currentTime = '';
//   List<String> _upcomingMedicines = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _notificationService = SimpleNotificationService();
//     _initializeNotificationSetup();
//     _startTimeUpdateTimer();
//     _startMedicineCheckTimer();
//   }
//
//   @override
//   void dispose() {
//     _medicineCheckTimer?.cancel();
//     _timeUpdateTimer?.cancel();
//     super.dispose();
//   }
//
//   void _startTimeUpdateTimer() {
//     // Update current time every second
//     _updateCurrentTime();
//     _timeUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       _updateCurrentTime();
//     });
//   }
//
//   void _updateCurrentTime() {
//     final now = DateTime.now();
//     setState(() {
//       _currentTime = '${_formatTwoDigits(now.hour)}:${_formatTwoDigits(now.minute)}:${_formatTwoDigits(now.second)}';
//     });
//   }
//
//   String _formatTwoDigits(int n) => n.toString().padLeft(2, '0');
//
//   void _startMedicineCheckTimer() {
//     // Check for medicines every 30 seconds for better accuracy
//     _medicineCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
//       if (_medicines.isNotEmpty) {
//         _checkAndScheduleMedicineNotifications();
//       }
//     });
//   }
//
//   Future<void> _initializeNotificationSetup() async {
//     try {
//       await _notificationService.init();
//
//       final sh = await SharedPreferences.getInstance();
//       _currentUserId = sh.getString('lid') ?? '';
//
//       if (_currentUserId.isNotEmpty) {
//         await _fetchMedicineDataAndShowNotifications();
//       } else {
//         debugPrint("No user ID found in SharedPreferences");
//       }
//     } catch (e) {
//       debugPrint("Error in notification setup: $e");
//     }
//   }
//
//   Future<void> _fetchMedicineDataAndShowNotifications() async {
//     try {
//       _medicines = await _fetchMedicineDataFromAPI(_currentUserId);
//
//       if (_medicines.isEmpty) {
//         debugPrint("No medicine data found for user $_currentUserId");
//         return;
//       }
//
//       debugPrint('Loaded ${_medicines.length} medicines from API');
//
//       // AUTO-SHOW NOTIFICATIONS ON LOGIN
//       if (!_notificationsShown) {
//         await _showWelcomeAndMedicineNotifications();
//         await _checkAndScheduleMedicineNotifications();
//         _notificationsShown = true;
//       }
//
//     } catch (e) {
//       debugPrint("Error fetching medicine data: $e");
//     }
//   }
//
//   Future<void> _checkAndScheduleMedicineNotifications() async {
//     final now = DateTime.now();
//     List<String> upcoming = [];
//
//     for (final medicine in _medicines) {
//       final medicineTime = medicine['time'] as String;
//
//       try {
//         // Parse the time string from backend
//         final scheduledTime = _parseTimeString(medicineTime);
//         if (scheduledTime == null) continue;
//
//         // Calculate notification time (5 minutes before medicine time)
//         final notificationTime = scheduledTime.subtract(const Duration(minutes: 5));
//
//         // Check if we should show notification now (within current minute)
//         if (_shouldShowNotificationNow(now, notificationTime)) {
//           await _notificationService.showMedicineReminderNotification(
//             medicineName: medicine['medicine_name'] as String,
//             dosage: medicine['dosage'] as String,
//             time: medicineTime,
//             instructions: medicine['instructions'] as String,
//             scheduledTime: scheduledTime,
//           );
//           debugPrint('⏰ Scheduled reminder for ${medicine['medicine_name']} at $medicineTime');
//         }
//
//         // Add to upcoming medicines list for UI
//         final timeUntilMedicine = scheduledTime.difference(now);
//         if (timeUntilMedicine.inMinutes <= 60 && timeUntilMedicine.inMinutes > 0) {
//           upcoming.add('${medicine['medicine_name']} at $medicineTime (in ${timeUntilMedicine.inMinutes} min)');
//         }
//
//       } catch (e) {
//         debugPrint("Error scheduling notification for ${medicine['medicine_name']}: $e");
//       }
//     }
//
//     // Update UI with upcoming medicines
//     setState(() {
//       _upcomingMedicines = upcoming;
//     });
//   }
//
//   DateTime? _parseTimeString(String timeStr) {
//     try {
//       // Handle different time formats from backend
//       timeStr = timeStr.trim().toUpperCase();
//
//       // Remove AM/PM and extra spaces
//       final cleanTimeStr = timeStr.replaceAll(RegExp(r'[AP]M'), '').trim();
//
//       // Split by common separators
//       final parts = cleanTimeStr.split(RegExp(r'[\s:\.-]+'));
//       if (parts.length < 2) return null;
//
//       int hour = int.parse(parts[0]);
//       final minute = int.parse(parts[1]);
//
//       // Handle 12-hour format with AM/PM
//       if (timeStr.contains('PM') && hour < 12) {
//         hour += 12;
//       } else if (timeStr.contains('AM') && hour == 12) {
//         hour = 0;
//       }
//
//       // Handle 24-hour format
//       if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
//         debugPrint("Invalid time: $hour:$minute");
//         return null;
//       }
//
//       // Create today's date with the specified time
//       final now = DateTime.now();
//       return DateTime(now.year, now.month, now.day, hour, minute);
//     } catch (e) {
//       debugPrint("Error parsing time string: '$timeStr' - $e");
//       return null;
//     }
//   }
//
//   bool _shouldShowNotificationNow(DateTime now, DateTime notificationTime) {
//     // Check if current time is exactly at notification time (within same minute)
//     final nowRounded = DateTime(now.year, now.month, now.day, now.hour, now.minute);
//     final notificationRounded = DateTime(notificationTime.year, notificationTime.month,
//         notificationTime.day, notificationTime.hour, notificationTime.minute);
//
//     return nowRounded.isAtSameMomentAs(notificationRounded);
//   }
//
//   // NEW: Automatically show notifications on login
//   Future<void> _showWelcomeAndMedicineNotifications() async {
//     // Show welcome notification first
//     await _notificationService.showWelcomeNotification();
//
//     // Wait a bit before showing medicine summary
//     await Future.delayed(const Duration(seconds: 2));
//
//     // Show medicine summary
//     await _notificationService.showMedicineSummaryNotification(_medicines);
//
//     debugPrint('🎉 Auto-displayed medicine notifications on login');
//   }
//
//
//
//   Future<List<Map<String, dynamic>>> _fetchMedicineDataFromAPI(String loginId) async {
//     try {
//       final sh = await SharedPreferences.getInstance();
//       final baseurl = sh.getString('url');
//
//       if (baseurl == null) {
//         debugPrint("Base URL not found in SharedPreferences");
//         return [];
//       }
//
//       final url = Uri.parse('$baseurl/view_my_medicines/');
//       debugPrint("Making API call to: $url");
//       debugPrint("With login_id: $loginId");
//
//       final response = await http.post(
//         url,
//         body: {'lid': loginId},
//         headers: {
//           'Content-Type': 'application/x-www-form-urlencoded',
//         },
//       );
//
//       debugPrint("Response status: ${response.statusCode}");
//       debugPrint("Response body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final jsonData = json.decode(response.body);
//
//         if (jsonData['status'] == 'success') {
//           final data = List<Map<String, dynamic>>.from(jsonData['data']);
//           debugPrint("Fetched ${data.length} medicines from API");
//
//           // Log all medicine times for debugging
//           for (final medicine in data) {
//             debugPrint("Medicine: ${medicine['medicine_name']} - Time: ${medicine['taking_time']}");
//           }
//
//           return data;
//         } else {
//           debugPrint("API returned error status: ${jsonData['status']}");
//           return [];
//         }
//       } else {
//         debugPrint("HTTP Error: ${response.statusCode}");
//         return [];
//       }
//     } catch (e) {
//       debugPrint("API Error: $e");
//       return [];
//     }
//   }
//
//
//
//
//
//
//   Widget _buildGridItem(GridItemData item) {
//     final iconWidget = Icon(item.icon, color: Colors.blue.shade700, size: 36);
//
//     final titleText = Text(
//       item.title,
//       textAlign: TextAlign.center,
//       style: const TextStyle(
//         fontSize: 12,
//         color: Colors.black87,
//       ),
//     );
//
//     return InkWell(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => item.targetPage),
//         );
//       },
//       child: Container(
//         padding: const EdgeInsets.all(8.0),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 1,
//               blurRadius: 5,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             iconWidget,
//             const SizedBox(height: 8),
//             titleText,
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     const String bannerImagePath = "assets/banner.jpg";
//
//     return Container(
//       height: 320, // Increased height to accommodate time display
//       decoration: BoxDecoration(
//         image: DecorationImage(
//           image: AssetImage(bannerImagePath),
//           fit: BoxFit.cover,
//           colorFilter: ColorFilter.mode(
//             Colors.black.withOpacity(0.5),
//             BlendMode.darken,
//           ),
//         ),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: 40,
//             left: 20,
//             right: 20,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//
//
//               ],
//             ),
//           ),
//
//           // CURRENT TIME DISPLAY
//           Positioned(
//             top: 100,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.6),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Column(
//                 children: [
//                   const Text(
//                     "Current Time",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     _currentTime,
//                     style: const TextStyle(
//                       color: Colors.green,
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       fontFamily: 'Monospace',
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Container(
//                 //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 //   decoration: BoxDecoration(
//                 //     color: Colors.blue,
//                 //     borderRadius: BorderRadius.circular(6),
//                 //   ),
//                 //   // child: const Text(
//                 //   //   "YOUR PERSONAL HEALTH ASSISTANT",
//                 //   //   style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
//                 //   // ),
//                 // ),
//                 const SizedBox(height: 10),
//                 const Text(
//                   "SEAMLESS SENIOR CARE",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     shadows: [Shadow(blurRadius: 5, color: Colors.black)],
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   "Manage your health records, medicine schedules, diet plans, and connect with your caretaker all in one secure and easy-to-use platform.",
//                   style: TextStyle(color: Colors.white70, fontSize: 13),
//                 ),
//                 const SizedBox(height: 15),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUpcomingMedicines() {
//     if (_upcomingMedicines.isEmpty) {
//       return Container(); // Return empty container if no upcoming medicines
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.notifications_active, color: Colors.orange),
//                   SizedBox(width: 8),
//                   Text(
//                     'Upcoming Medicines (Next Hour)',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.orange,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               ..._upcomingMedicines.map((medicine) => Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 4.0),
//                 child: Text(
//                   '• $medicine',
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               )).toList(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: ()async{
//         // Navigator.push(context, MaterialPageRoute(builder: (builder)=>LoginPage()));
//         return true;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           toolbarHeight: 0,
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         body: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildHeader(context),
//
//               // Upcoming Medicines Section
//               _buildUpcomingMedicines(),
//
//               const SizedBox(height: 20),
//
//
//               // Keep buttons for manual testing
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// }
//
// // ENHANCED Notification Service with medicine reminders
// class SimpleNotificationService {
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   Future<void> init() async {
//     try {
//       const AndroidNotificationChannel channel = AndroidNotificationChannel(
//         'senocare_medicine_channel',
//         'Medicine Reminders',
//         description: 'Reminder to take medicine',
//         importance: Importance.max,
//         playSound: true,
//         enableVibration: true,
//       );
//
//       const AndroidInitializationSettings initializationSettingsAndroid =
//       AndroidInitializationSettings('@mipmap/ic_launcher');
//
//       const DarwinInitializationSettings initializationSettingsIOS =
//       DarwinInitializationSettings(
//         requestAlertPermission: true,
//         requestBadgePermission: true,
//         requestSoundPermission: true,
//       );
//
//       const InitializationSettings initializationSettings = InitializationSettings(
//         android: initializationSettingsAndroid,
//         iOS: initializationSettingsIOS,
//       );
//
//       await flutterLocalNotificationsPlugin.initialize(initializationSettings);
//
//       final androidPlugin = flutterLocalNotificationsPlugin
//           .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
//       await androidPlugin?.createNotificationChannel(channel);
//
//       debugPrint("✅ Notification service initialized successfully");
//     } catch (e) {
//       debugPrint("❌ Error initializing notification service: $e");
//     }
//   }
//
//   // NEW: Medicine reminder notification (5 minutes before)
//   Future<void> showMedicineReminderNotification({
//     required String medicineName,
//     required String dosage,
//     required String time,
//     required String instructions,
//     required DateTime scheduledTime,
//   }) async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
//       'senocare_medicine_channel',
//       'Medicine Reminders',
//       channelDescription: 'Medicine information and reminders',
//       importance: Importance.max,
//       priority: Priority.high,
//       ticker: 'Medicine Reminder',
//       autoCancel: true,
//       enableLights: true,
//       color: Color(0xFF667EEA),
//       playSound: true,
//       enableVibration: true,
//       timeoutAfter: 300000, // 5 minutes timeout
//     );
//
//     const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//
//     const NotificationDetails platformDetails =
//     NotificationDetails(android: androidDetails, iOS: iosDetails);
//
//     // Generate unique ID based on medicine name and time
//     final notificationId = medicineName.hashCode + time.hashCode;
//
//     await flutterLocalNotificationsPlugin.show(
//       notificationId,
//       '⏰ Medicine Reminder: $medicineName',
//       'Time to take your medicine in 5 minutes!\n💊 Dosage: $dosage\n📝 $instructions',
//       platformDetails,
//     );
//
//     debugPrint('⏰ Reminder notification shown for $medicineName at $time');
//   }
//
//   // NEW: Welcome notification
//   Future<void> showWelcomeNotification() async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
//       'senocare_medicine_channel',
//       'Medicine Reminders',
//       channelDescription: 'Medicine information and reminders',
//       importance: Importance.max,
//       priority: Priority.high,
//       ticker: 'Welcome to Senocare',
//       autoCancel: true,
//       enableLights: true,
//       color: Color(0xFF667EEA),
//       playSound: true,
//       enableVibration: true,
//     );
//
//     const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//
//     const NotificationDetails platformDetails =
//     NotificationDetails(android: androidDetails, iOS: iosDetails);
//
//     await flutterLocalNotificationsPlugin.show(
//       1000,
//       '👋 Welcome to Senocare!',
//       'Your health assistant is ready to help you manage your medicines and health records.',
//       platformDetails,
//     );
//
//     debugPrint('👋 Welcome notification shown');
//   }
//
//   Future<void> showMedicineDetailsNotification({
//     required int id,
//     required String medicineName,
//     required String dosage,
//     required String time,
//     required String instructions,
//     required String caretakerName,
//   }) async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
//       'senocare_medicine_channel',
//       'Medicine Reminders',
//       channelDescription: 'Medicine information and reminders',
//       importance: Importance.max,
//       priority: Priority.high,
//       ticker: 'Medicine Details',
//       autoCancel: true,
//       enableLights: true,
//       color: Color(0xFF667EEA),
//       playSound: true,
//       enableVibration: true,
//     );
//
//     const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//
//     const NotificationDetails platformDetails =
//     NotificationDetails(android: androidDetails, iOS: iosDetails);
//
//     await flutterLocalNotificationsPlugin.show(
//       id,
//       '💊 $medicineName',
//       '🕐 Time: $time\n💊 Dosage: $dosage\n📝 Instructions: $instructions\n👤 Caretaker: $caretakerName',
//       platformDetails,
//     );
//
//     debugPrint('📱 Medicine details notification shown for $medicineName');
//   }
//
//   Future<void> showMedicineSummaryNotification(List<Map<String, dynamic>> medicines) async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
//       'senocare_medicine_channel',
//       'Medicine Reminders',
//       channelDescription: 'Medicine information and reminders',
//       importance: Importance.max,
//       priority: Priority.high,
//       ticker: 'Medicine Summary',
//       autoCancel: true,
//       enableLights: true,
//       color: Color(0xFF667EEA),
//       playSound: true,
//       enableVibration: true,
//     );
//
//     const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//
//     const NotificationDetails platformDetails =
//     NotificationDetails(android: androidDetails, iOS: iosDetails);
//
//     String medicineList = '';
//     for (final medicine in medicines) {
//       medicineList += '• ${medicine['medicine_name']} - ${medicine['time']}\n';
//     }
//
//     await flutterLocalNotificationsPlugin.show(
//       3000,
//       '📋 Your Medicine Schedule',
//       'You have ${medicines.length} medicines:\n$medicineList',
//       platformDetails,
//     );
//
//     debugPrint('📋 Medicine summary notification shown for ${medicines.length} medicines');
//   }
//
//
//
// }


import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Global notification plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class GridItemData {
  final String title;
  final IconData icon;
  final Widget targetPage;
  final bool isViewAll;

  GridItemData(this.title, this.icon, this.targetPage, {this.isViewAll = false});
}

class PillsReminder extends StatefulWidget {
  const PillsReminder({super.key});

  @override
  State<PillsReminder> createState() => _PillsReminderState();
}

class _PillsReminderState extends State<PillsReminder> {
  String _currentUserId = '';
  late final SimpleNotificationService _notificationService;
  List<Map<String, dynamic>> _medicines = [];
  bool _notificationsShown = false;
  Timer? _medicineCheckTimer;
  Timer? _timeUpdateTimer;
  String _currentTime = '';
  List<String> _upcomingMedicines = [];

  @override
  void initState() {
    super.initState();
    _notificationService = SimpleNotificationService();
    _initializeNotificationSetup();
    _startTimeUpdateTimer();
    _startMedicineCheckTimer();
  }

  @override
  void dispose() {
    _medicineCheckTimer?.cancel();
    _timeUpdateTimer?.cancel();
    super.dispose();
  }

  void _startTimeUpdateTimer() {
    _updateCurrentTime();
    _timeUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCurrentTime();
    });
  }

  void _updateCurrentTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime =
      '${_formatTwoDigits(now.hour)}:${_formatTwoDigits(now.minute)}:${_formatTwoDigits(now.second)}';
    });
  }

  String _formatTwoDigits(int n) => n.toString().padLeft(2, '0');

  void _startMedicineCheckTimer() {
    // Check every 30 seconds
    _medicineCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_medicines.isNotEmpty) {
        _checkAndScheduleMedicineNotifications();
      }
    });
  }

  Future<void> _initializeNotificationSetup() async {
    try {
      await _notificationService.init();

      final prefs = await SharedPreferences.getInstance();
      _currentUserId = prefs.getString('lid') ?? '';

      if (_currentUserId.isNotEmpty) {
        await _fetchMedicineDataAndShowNotifications();
      } else {
        debugPrint("No user ID found in SharedPreferences");
      }
    } catch (e) {
      debugPrint("Notification setup error: $e");
    }
  }

  Future<void> _fetchMedicineDataAndShowNotifications() async {
    try {
      _medicines = await _fetchMedicineDataFromAPI(_currentUserId);

      if (_medicines.isEmpty) {
        debugPrint("No medicines found for user $_currentUserId");
        return;
      }

      debugPrint('Loaded ${_medicines.length} medicines');

      if (!_notificationsShown) {
        await _showWelcomeAndMedicineNotifications();
        await _checkAndScheduleMedicineNotifications();
        _notificationsShown = true;
      }
    } catch (e) {
      debugPrint("Fetch medicines error: $e");
    }
  }

  Future<List<Map<String, dynamic>>> _fetchMedicineDataFromAPI(String loginId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url');

      if (baseUrl == null) {
        debugPrint("Base URL not found");
        return [];
      }

      final uri = Uri.parse('$baseUrl/view_my_medicines/');

      final response = await http.post(
        uri,
        body: {'lid': loginId},
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {
          final List<dynamic> rawList = jsonData['data'];
          final data = rawList.cast<Map<String, dynamic>>();

          // Debug print each medicine
          for (var med in data) {
            debugPrint(
              "Medicine: ${med['medicine_name']} | Time: ${med['taking_time']} | "
                  "Dosage: ${med['dosage']} | Food: ${med['after_food_or_before_food']}",
            );
          }

          return data;
        }
      }

      debugPrint("API failed → ${response.statusCode} / ${response.body}");
      return [];
    } catch (e) {
      debugPrint("API fetch exception: $e");
      return [];
    }
  }

  Future<void> _checkAndScheduleMedicineNotifications() async {
    final now = DateTime.now();
    final List<String> upcoming = [];

    for (final medicine in _medicines) {
      final timeStr = medicine['taking_time'] as String?;

      final scheduledTime = _parseTimeString(timeStr);
      if (scheduledTime == null) continue;

      final notifyTime = scheduledTime.subtract(const Duration(minutes: 5));

      if (_shouldShowNotificationNow(now, notifyTime)) {
        await _notificationService.showMedicineReminderNotification(
          medicineName: medicine['medicine_name'] as String? ?? 'Medicine',
          dosage: medicine['dosage'] as String? ?? '-',
          time: timeStr ?? '?',
          foodInstruction: medicine['after_food_or_before_food'] as String? ?? '',
          scheduledTime: scheduledTime,
        );
        debugPrint('→ Reminder sent: ${medicine['medicine_name']} at $timeStr');
      }

      final diff = scheduledTime.difference(now);
      if (diff.inMinutes > 0 && diff.inMinutes <= 60) {
        upcoming.add(
          '${medicine['medicine_name']} – ${timeStr ?? '?'} '
              '(${medicine['dosage'] ?? ''}) (in ${diff.inMinutes} min)',
        );
      }
    }

    setState(() {
      _upcomingMedicines = upcoming;
    });
  }

  DateTime? _parseTimeString(String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty) return null;

    try {
      var cleaned = timeStr.trim().toUpperCase().split(' ')[0];

      final regex = RegExp(r'^(\d{1,2})[:.]?(\d{2})\s*(AM|PM)?$');
      final match = regex.firstMatch(cleaned);

      if (match == null) return null;

      var hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      final period = match.group(3)?.toUpperCase();

      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      if (hour < 0 || hour > 23 || minute > 59) return null;

      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (e) {
      debugPrint("Parse time failed '$timeStr': $e");
      return null;
    }
  }

  bool _shouldShowNotificationNow(DateTime now, DateTime notifyTime) {
    final nowMin = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final notifyMin = DateTime(
      notifyTime.year,
      notifyTime.month,
      notifyTime.day,
      notifyTime.hour,
      notifyTime.minute,
    );
    return nowMin.isAtSameMomentAs(notifyMin);
  }

  Future<void> _showWelcomeAndMedicineNotifications() async {
    await _notificationService.showWelcomeNotification();
    await Future.delayed(const Duration(seconds: 2));
    await _notificationService.showMedicineSummaryNotification(_medicines);
    debugPrint('Auto-showed welcome + summary notifications');
  }

  Widget _buildHeader(BuildContext context) {
    const bannerPath = "assets/banner.jpg";

    return Container(
      height: 320,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(bannerPath),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.5),
            BlendMode.darken,
          ),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 100,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    "Current Time",
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentTime,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Medication Alert",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Manage medicines, health records, diet & caretaker connection — all in one secure app.",
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingMedicines() {
    if (_upcomingMedicines.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.notifications_active, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    "Upcoming Medicines (Next Hour)",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._upcomingMedicines.map(
                    (text) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text("• $text", style: const TextStyle(fontSize: 14.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.blue, elevation: 0),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildUpcomingMedicines(),
              const SizedBox(height: 24),
              // Add more content / buttons here if needed
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────
// Notification Service
// ────────────────────────────────────────────────
class SimpleNotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(initSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'senocare_medicine_reminders',
      'Medicine Reminders',
      description: 'Important reminders to take your medicines',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(channel);

    debugPrint("Notification service initialized");
  }

  Future<void> showMedicineReminderNotification({
    required String medicineName,
    required String dosage,
    required String time,
    required String foodInstruction,
    required DateTime scheduledTime,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'senocare_medicine_reminders',
      'Medicine Reminders',
      channelDescription: 'Medicine reminders',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Medicine Reminder',
      playSound: true,
      enableVibration: true,
      enableLights: true,
      color: Color(0xFF667EEA),
      autoCancel: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
    );

    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final id = medicineName.hashCode ^ time.hashCode;

    await _plugin.show(
      id,
      '⏰ Time to take $medicineName',
      'In 5 minutes • Dosage: $dosage • $foodInstruction',
      details,
    );
  }

  Future<void> showWelcomeNotification() async {
    const android = AndroidNotificationDetails(
      'senocare_medicine_reminders',
      'Medicine Reminders',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const ios = DarwinNotificationDetails(presentAlert: true, presentSound: true);

    await _plugin.show(
      1000,
      '👋 Welcome to Senocare',
      'Your personal health & medicine assistant is ready.',
      const NotificationDetails(android: android, iOS: ios),
    );
  }

  Future<void> showMedicineSummaryNotification(List<Map<String, dynamic>> medicines) async {
    if (medicines.isEmpty) return;

    String summary = 'You have ${medicines.length} medicine${medicines.length == 1 ? '' : 's'} scheduled:\n';
    for (var m in medicines) {
      summary += '• ${m['medicine_name']} – ${m['taking_time']}\n';
    }

    const android = AndroidNotificationDetails(
      'senocare_medicine_reminders',
      'Medicine Reminders',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const ios = DarwinNotificationDetails(presentAlert: true, presentSound: true);

    await _plugin.show(
      3000,
      '📅 Your Medicine Schedule',
      summary.trim(),
      const NotificationDetails(android: android, iOS: ios),
    );
  }
}