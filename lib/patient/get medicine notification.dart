import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class MedicationReminderPage extends StatefulWidget {
  const MedicationReminderPage({super.key});

  @override
  State<MedicationReminderPage> createState() => _MedicationReminderPageState();
}

class _MedicationReminderPageState extends State<MedicationReminderPage> {
  List<Map<String, dynamic>> reminders = [];
  bool isLoading = true;
  String? baseUrl;
  String? loginId;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _loadPreferences();
    if (baseUrl != null && loginId != null) {
      await _initializeNotifications();
      await _fetchAndScheduleReminders();
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      baseUrl = prefs.getString('url');
      loginId = prefs.getString('lid');
    });

    if (baseUrl == null || loginId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please login again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _initializeNotifications() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings android =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings =
    InitializationSettings(android: android, iOS: ios);

    await notificationsPlugin.initialize(initSettings);

    final androidPlugin = notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestExactAlarmsPermission();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _fetchAndScheduleReminders() async {
    if (baseUrl == null || loginId == null) {
      setState(() => isLoading = false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final uri = Uri.parse('$baseUrl/patient_view_own_Medication_reminder/');
      final response = await http.post(uri, body: {'lid': loginId});

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == 'ok') {
          final List data = jsonData['data'];
          setState(() {
            reminders = data.cast<Map<String, dynamic>>();
            isLoading = false;
          });
          await _scheduleAllNotifications();
        } else {
          _showError('No reminders found.');
        }
      } else {
        _showError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Connection failed: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
      setState(() => isLoading = false);
    }
  }

  Future<void> _scheduleAllNotifications() async {
    await notificationsPlugin.cancelAll();
    final now = DateTime.now();
    int id = 1000;

    for (var r in reminders) {
      try {
        final timeStr = (r['taking_time'] as String).trim();
        final dateStr = r['date'] as String;

        final parts = timeStr.split(':');
        if (parts.length != 2) continue;

        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final medDate = DateTime.parse(dateStr);

        final medicationTime = DateTime(medDate.year, medDate.month, medDate.day, hour, minute);
        final notifyTime = medicationTime.subtract(const Duration(minutes: 2));

        if (notifyTime.isBefore(now)) continue;

        final scheduled = tz.TZDateTime.from(notifyTime, tz.local);

        await notificationsPlugin.zonedSchedule(
          id++,
          '⏰ Medication Reminder',
          'In 2 minutes: Take ${r['dasage']} ${r['medicine_name']} (${r['after_food_or_before_food']} food)',
          scheduled,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'medication_channel',
              'Medication Reminders',
              channelDescription: '2 minutes before medicine time',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true, presentBadge: true),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('Scheduling failed: $e');
      }
    }
  }

  String _getStatusChip(DateTime dateTime) {
    final today = DateTime.now();
    final diff = dateTime.difference(today).inDays;
    if (diff < 0) return 'Past';
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return 'Upcoming';
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Today':
        return Icons.notifications_active_rounded;
      case 'Tomorrow':
        return Icons.schedule_rounded;
      case 'Upcoming':
        return Icons.event_available_rounded;
      default:
        return Icons.history_rounded;
    }
  }

  Color _getChipColor(String status) {
    switch (status) {
      case 'Today':
        return Colors.orange.shade100;
      case 'Tomorrow':
        return Colors.blue.shade100;
      case 'Upcoming':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.medication_liquid_rounded, color: Colors.white, size: 28),
            SizedBox(width: 12),
            Text('Medication Reminders', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        backgroundColor: Colors.indigo[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _fetchAndScheduleReminders),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
          : reminders.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: _fetchAndScheduleReminders,
        color: Colors.indigo,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final r = reminders[index];
            final timeStr = r['taking_time'] as String;
            final dateStr = r['date'] as String;

            final parts = timeStr.split(':');
            final hour = int.parse(parts[0]);
            final minute = int.parse(parts[1]);
            final medDate = DateTime.parse(dateStr);
            final fullDateTime = DateTime(medDate.year, medDate.month, medDate.day, hour, minute);

            final status = _getStatusChip(fullDateTime);

            return Card(
              elevation: 8,
              shadowColor: Colors.indigo.withOpacity(0.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pill Icon
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.indigo[50],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.indigo[200]!, width: 2),
                      ),
                      child: Icon(Icons.medication_liquid_rounded, size: 32, color: Colors.indigo[800]),
                    ),
                    const SizedBox(width: 16),

                    // Main Content - Now Fully Overflow-Safe
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Medicine Name (with ellipsis if too long)
                          Text(
                            r['medicine_name'] ?? 'Medicine',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),

                          // Dosage Row
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _buildInfoChip(Icons.medication_rounded, Colors.red[50]!, Colors.red, 'Dosage: ${r['dasage']}'),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Food Timing Row
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _buildInfoChip(Icons.restaurant_rounded, Colors.green[50]!, Colors.green, '${r['after_food_or_before_food'] ?? 'Anytime'} food'),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Time & Date Row - Wraps on small screens
                          Wrap(
                            spacing: 20,
                            runSpacing: 12,
                            alignment: WrapAlignment.start,
                            children: [
                              _buildTimeDateItem(Icons.access_time_filled_rounded, Colors.indigo[100]!, Colors.indigo, timeStr, 20),
                              _buildTimeDateItem(Icons.calendar_today_rounded, Colors.blue[50]!, Colors.blue, dateStr.substring(5).replaceAll('-', '/'), 18),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Status Chip (Vertical)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      decoration: BoxDecoration(
                        color: _getChipColor(status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getStatusIcon(status), size: 24, color: Colors.black87),
                          const SizedBox(height: 6),
                          Text(
                            status,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _fetchAndScheduleReminders,
        backgroundColor: Colors.indigo[700],
        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
        label: const Text('Refresh', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // Helper: Reusable info chip (dosage, food)
  Widget _buildInfoChip(IconData icon, Color bgColor, Color iconColor, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: 16, color: Colors.grey[800], fontWeight: FontWeight.w500),
            softWrap: true,
          ),
        ),
      ],
    );
  }

  // Helper: Time & Date items
  Widget _buildTimeDateItem(IconData icon, Color bgColor, Color iconColor, String text, double fontSize) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: iconColor),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medication_outlined, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 32),
            Text(
              'No Medication Reminders',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.grey[800]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Your caregiver will add reminders here.\nPull down to refresh.',
              style: TextStyle(fontSize: 17, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}