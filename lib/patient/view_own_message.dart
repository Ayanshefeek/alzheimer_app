import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/patient/patient%20homepage.dart';

class PatientViewOwnMessage extends StatefulWidget {
  const PatientViewOwnMessage({super.key});

  @override
  State<PatientViewOwnMessage> createState() => _PatientViewOwnMessageState();
}

class _PatientViewOwnMessageState extends State<PatientViewOwnMessage> {
  List messages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMessages();
  }

  Future<void> fetchMessages() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? lid = sh.getString('lid');

      if (url == null || lid == null) {
        setState(() => isLoading = false);
        return;
      }

      final response = await http.post(
        Uri.parse('$url/patient_view_own_message/'),
        body: {'lid': lid},
      );

      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        setState(() {
          messages = jsonData['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Messages'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => Patient_home()),
            );
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : messages.isEmpty
          ? const Center(child: Text('No messages found'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final msg = messages[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: const Icon(Icons.message, color: Colors.blue),
              title: Text(
                msg['message'],
                style: const TextStyle(



























                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${msg['date']} | ${msg['time']}',
              ),
            ),
          );
        },
      ),
    );
  }
}
