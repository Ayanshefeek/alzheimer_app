import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:vlm/patient/patient homepage.dart';

class PatientNotificationPage extends StatefulWidget {
  const PatientNotificationPage({super.key});

  @override
  State<PatientNotificationPage> createState() =>
      _PatientNotificationPageState();
}

class _PatientNotificationPageState
    extends State<PatientNotificationPage> {

  List notifications = [];
  bool loading = true;

  final FlutterLocalNotificationsPlugin _notificationPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotification();
    _fetchNotifications();
  }

  /// 🔔 Initialize notifications + timezone
  Future<void> _initNotification() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);

    await _notificationPlugin.initialize(settings);
  }

  /// 🔔 Schedule notification (WORKS IN BACKGROUND)
  Future<void> _scheduleNotification({
    required int id,
    required String medicineName,
    required DateTime notifyTime,
  }) async {
    final AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'med_channel',
      'Medication Reminder',
      importance: Importance.max,
      priority: Priority.high,
    );

    final NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _notificationPlugin.zonedSchedule(
      id,
      '💊 Medication Reminder',
      'Take $medicineName in 2 minutes',
      tz.TZDateTime.from(notifyTime, tz.local),
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  /// 📡 Fetch reminders & schedule notifications
  Future<void> _fetchNotifications() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? lid = sh.getString('lid');

    if (url == null || lid == null) return;

    final response = await http.post(
      Uri.parse('$url/patient_view_own_Medication_reminder/'),
      body: {'lid': lid},
    );

    final data = jsonDecode(response.body);

    if (data['status'] == 'ok') {
      notifications = data['data'];
      loading = false;
      setState(() {});

      int notificationId = 0;

      for (var n in notifications) {
        DateTime date = DateTime.parse(n['date']);
        List<String> timeParts = n['taking_time'].split(':');

        DateTime takingTime = DateTime(
          date.year,
          date.month,
          date.day,
          int.parse(timeParts[0]),
          int.parse(timeParts[1]),
        );

        DateTime notifyTime =
        takingTime.subtract(const Duration(minutes: 2));

        if (notifyTime.isAfter(DateTime.now())) {
          await _scheduleNotification(
            id: notificationId++,
            medicineName: n['medicine_name'],
            notifyTime: notifyTime,
          );
        }
      }
    }
  }

  /// 🧾 UI Card
  Widget _buildCard(Map n) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: const Icon(Icons.notifications, color: Colors.blue),
        title: Text(
          n['medicine_name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📅 Date : ${n['date']}"),
            Text("⏰ Time : ${n['taking_time']}"),
            Text("🍽️ ${n['after_food_or_before_food']}"),
            Text("💊 Dosage : ${n['dasage']}"),
            Text("👨‍⚕️ Caregiver : ${n['CAREGIVER']}"),
          ],
        ),
        trailing: const Icon(Icons.medication, color: Colors.green),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medication Notifications"),
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Patient_home()),
            );
          },
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? const Center(child: Text("No notifications found"))
          : ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) =>
            _buildCard(notifications[index]),
      ),
    );
  }
}
