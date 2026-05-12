import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


class CompanionSendMessage extends StatefulWidget {
  final String bid; // patient id

  const CompanionSendMessage({super.key, required this.bid});

  @override
  State<CompanionSendMessage> createState() => _CompanionSendMessageState();
}

class _CompanionSendMessageState extends State<CompanionSendMessage> {
  final TextEditingController _msgController = TextEditingController();
  bool _loading = false;

  Future<void> sendMessage() async {
    if (_msgController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Enter message");
      return;
    }

    setState(() => _loading = true);

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');

    if (url == null) return;

    final response = await http.post(
      Uri.parse('$url/companion_sent_messages/'),
      body: {
        'bid': widget.bid,
        'message': _msgController.text.trim(),
      },
    );

    final data = json.decode(response.body);

    if (data['status'] == 'ok') {
      Fluttertoast.showToast(msg: "Message sent");
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(msg: "Failed");
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Send Message")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _msgController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Type message...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : sendMessage,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Send"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
