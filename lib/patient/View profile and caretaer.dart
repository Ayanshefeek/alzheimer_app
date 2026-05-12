import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PatientProfilePage extends StatefulWidget {
  const PatientProfilePage({super.key});

  @override
  State<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends State<PatientProfilePage> {
  bool isLoading = true;
  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? lid = sh.getString('lid');

      if (url == null || lid == null) return;

      final response = await http.post(
        Uri.parse('$url/patient_view_own_profile/'),
        body: {'lid': lid},
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        setState(() {
          profile = data;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildRow(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.blue[700],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),

              /// Patient Details
              buildRow(Icons.person, "Id", profile!['id']),
              buildRow(Icons.person, "Name", profile!['name']),
              buildRow(Icons.cake, "DOB", profile!['dob']),
              buildRow(Icons.phone, "Phone", profile!['phone']),
              buildRow(Icons.home, "House No", profile!['house_no']),
              buildRow(Icons.place, "Place", profile!['place']),
              buildRow(Icons.location_city, "District", profile!['district']),
              buildRow(Icons.map, "State", profile!['state']),
              buildRow(Icons.pin_drop, "PIN", profile!['pin']),

              const Divider(thickness: 1),

              /// Caretaker Details
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  "Caretaker Details",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              buildRow(Icons.person_outline, "Name", profile!['caretaker_name']),
              buildRow(Icons.phone_android, "Phone", profile!['caretaker_phone']),
              buildRow(Icons.email, "Email", profile!['caretaker_email']),
              buildRow(Icons.wc, "Gender", profile!['caretaker_gender']),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
