import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/patient/patient%20homepage.dart';

class Patient_alerts_new2222 extends StatefulWidget {
  const Patient_alerts_new2222({super.key});

  @override
  State<Patient_alerts_new2222> createState() => _Patient_alerts_new2222State();
}

class _Patient_alerts_new2222State extends State<Patient_alerts_new2222> {
  List<dynamic> alerts = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchSafeZoneAlerts();
  }

  // Fetch alerts from your Django view
  Future<void> fetchSafeZoneAlerts() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url')?.trim();
      final lid = prefs.getString('lid');

      if (baseUrl == null || lid == null) {
        setState(() {
          errorMessage = "Login information not found";
          isLoading = false;
        });
        return;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/patient_safezone_alerts/'),
        body: {'lid': lid},
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['status'] == 'ok') {
          setState(() {
            alerts = jsonData['alerts'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = jsonData['message'] ?? 'Failed to load alerts';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Connection error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (context) => Patient_home(),));
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Safe Zone Alerts"),
          backgroundColor: Colors.red[700],
          foregroundColor: Colors.white,
        ),
        body: RefreshIndicator(
          onRefresh: fetchSafeZoneAlerts,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage.isNotEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 60, color: Colors.red),
                const SizedBox(height: 16),
                Text(errorMessage, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: fetchSafeZoneAlerts,
                  child: const Text("Retry"),
                )
              ],
            ),
          )
              : alerts.isEmpty
              ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                SizedBox(height: 16),
                Text("You are inside Safe Zone", style: TextStyle(fontSize: 18)),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 40),
                  title: Text(
                    alert['message'] ?? 'Safe Zone Breach',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("📍 Place: ${alert['place'] ?? 'Unknown'}"),
                      Text("🕒 ${alert['date']}  ${alert['time']}"),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}