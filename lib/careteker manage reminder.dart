// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class CaretakerReminderPage extends StatefulWidget {
//   final String eid; // elderly id
//
//   const CaretakerReminderPage({super.key, required this.eid});
//
//   @override
//   State<CaretakerReminderPage> createState() => _CaretakerReminderPageState();
// }
//
// class _CaretakerReminderPageState extends State<CaretakerReminderPage> {
//   String? baseUrl;
//   String? lid;
//
//   final TextEditingController medicineController = TextEditingController();
//   final TextEditingController dosageController = TextEditingController();
//   final TextEditingController timeController = TextEditingController();
//
//   String foodType = "After Food";
//   String medicineType = "Tablet";
//   DateTime selectedDate = DateTime.now();
//
//   List reminders = [];
//
//   @override
//   void initState() {
//     super.initState();
//     loadPrefs();
//   }
//
//   // 🔑 Load SharedPreferences
//   Future<void> loadPrefs() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     setState(() {
//       baseUrl = sh.getString('url');
//       lid = sh.getString('lid');
//     });
//     fetchReminders();
//   }
//
//   // 📥 View reminders
//   Future<void> fetchReminders() async {
//     if (baseUrl == null || lid == null) return;
//
//     final response = await http.post(
//       Uri.parse("$baseUrl/caretaker_view_reminders/"),
//       body: {'lid': lid!},
//     );
//
//     if (response.statusCode == 200) {
//       final res = jsonDecode(response.body);
//       setState(() {
//         reminders = res['data'];
//       });
//     }
//   }
//
//   // ➕ Add reminder
//   Future<void> addReminder() async {
//     if (baseUrl == null || lid == null) return;
//
//     await http.post(
//       Uri.parse("$baseUrl/caretaker_add_reminder/"),
//       body: {
//         'lid': lid!,
//         'eid': widget.eid,
//         'medicine_name': medicineController.text,
//         'dasage': dosageController.text,
//         'taking_time': timeController.text,
//         'after_food_or_before_food': foodType,
//         'type': medicineType,
//         'date': selectedDate.toString().split(" ")[0],
//       },
//     );
//
//     Fluttertoast.showToast(msg: "Reminder Added");
//
//     medicineController.clear();
//     dosageController.clear();
//     timeController.clear();
//
//     fetchReminders();
//   }
//
//   // 🗑 Delete reminder
//   Future<void> deleteReminder(String pid) async {
//     if (baseUrl == null) return;
//
//     await http.post(
//       Uri.parse("$baseUrl/companion_delete_reminder/"),
//       body: {'pid': pid},
//     );
//
//     Fluttertoast.showToast(msg: "Reminder Deleted");
//     fetchReminders();
//   }
//
//   // 📅 Date picker
//   Future<void> pickDate() async {
//     DateTime? date = await showDatePicker(
//       context: context,
//       initialDate: selectedDate,
//       firstDate: DateTime.now(),
//       lastDate: DateTime(2100),
//     );
//
//     if (date != null) {
//       setState(() => selectedDate = date);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Pill Reminder"),
//         backgroundColor: Colors.green,
//       ),
//       body: baseUrl == null
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           children: [
//
//             // ➕ Add Reminder Card
//             Card(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               elevation: 5,
//               child: Padding(
//                 padding: const EdgeInsets.all(15),
//                 child: Column(
//                   children: [
//                     TextField(
//                       controller: medicineController,
//                       decoration: const InputDecoration(
//                         labelText: "Medicine Name",
//                         prefixIcon: Icon(Icons.medication),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: dosageController,
//                       decoration: const InputDecoration(
//                         labelText: "Dosage",
//                         prefixIcon: Icon(Icons.numbers),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: timeController,
//                       decoration: const InputDecoration(
//                         labelText: "Taking Time (08:00 AM)",
//                         prefixIcon: Icon(Icons.access_time),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//
//                     Row(
//                       children: [
//                         Expanded(
//                           child: DropdownButtonFormField(
//                             value: foodType,
//                             items: ["After Food", "Before Food"]
//                                 .map((e) => DropdownMenuItem(
//                               value: e,
//                               child: Text(e),
//                             ))
//                                 .toList(),
//                             onChanged: (v) =>
//                                 setState(() => foodType = v!),
//                             decoration: const InputDecoration(
//                               labelText: "Food",
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: DropdownButtonFormField(
//                             value: medicineType,
//                             items: ["Tablet", "Syrup", "Injection"]
//                                 .map((e) => DropdownMenuItem(
//                               value: e,
//                               child: Text(e),
//                             ))
//                                 .toList(),
//                             onChanged: (v) =>
//                                 setState(() => medicineType = v!),
//                             decoration: const InputDecoration(
//                               labelText: "Type",
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 10),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             "Date: ${selectedDate.toString().split(" ")[0]}",
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.calendar_month),
//                           onPressed: pickDate,
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 10),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                         ),
//                         onPressed: addReminder,
//                         child: const Text("Add Reminder"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // 📋 Reminder List
//             ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: reminders.length,
//               itemBuilder: (context, index) {
//                 final r = reminders[index];
//                 return Card(
//                   elevation: 3,
//                   child: ListTile(
//                     leading: const Icon(
//                       Icons.medication_outlined,
//                       color: Colors.green,
//                     ),
//                     title: Text(r['medicine_name']),
//                     subtitle: Text(
//                       "Date: ${r['date']}\n"
//                           "Time: ${r['taking_time']}\n"
//                           "Dosage: ${r['dosage']}\n"
//                           "${r['after_food_or_before_food']}",
//                     ),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.delete, color: Colors.red),
//                       onPressed: () =>
//                           deleteReminder(r['id'].toString()),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CaretakerReminderPage extends StatefulWidget {
  final String eid; // elderly id

  const CaretakerReminderPage({super.key, required this.eid});

  @override
  State<CaretakerReminderPage> createState() => _CaretakerReminderPageState();
}

class _CaretakerReminderPageState extends State<CaretakerReminderPage> {
  String? baseUrl;
  String? lid;

  final TextEditingController medicineController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  String foodType = "After Food";
  String medicineType = "Tablet";
  DateTime selectedDate = DateTime.now();
  TimeOfDay? selectedTime; // ✅ added

  List reminders = [];

  @override
  void initState() {
    super.initState();
    loadPrefs();
  }

  // 🔑 Load SharedPreferences
  Future<void> loadPrefs() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    setState(() {
      baseUrl = sh.getString('url');
      lid = sh.getString('lid');
    });
    fetchReminders();
  }

  // 📥 View reminders
  Future<void> fetchReminders() async {
    if (baseUrl == null || lid == null) return;

    final response = await http.post(
      Uri.parse("$baseUrl/caretaker_view_reminders/"),
      body: {'lid': lid!},
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      setState(() {
        reminders = res['data'];
      });
    }
  }

  // ⏰ TIME PICKER FUNCTION  ✅
  Future<void> pickTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
        timeController.text = time.format(context); // AM/PM format
      });
    }
  }

  // ➕ Add reminder
  Future<void> addReminder() async {
    if (baseUrl == null || lid == null || selectedTime == null) {
      Fluttertoast.showToast(msg: "Please select time");
      return;
    }

    await http.post(
      Uri.parse("$baseUrl/caretaker_add_reminder/"),
      body: {
        'lid': lid!,
        'eid': widget.eid,
        'medicine_name': medicineController.text,
        'dasage': dosageController.text,
        'taking_time': timeController.text, // ✅ time picker value
        'after_food_or_before_food': foodType,
        'type': medicineType,
        'date': selectedDate.toString().split(" ")[0],
      },
    );

    Fluttertoast.showToast(msg: "Reminder Added");

    medicineController.clear();
    dosageController.clear();
    timeController.clear();
    selectedTime = null;

    fetchReminders();
  }

  // 🗑 Delete reminder
  Future<void> deleteReminder(String pid) async {
    if (baseUrl == null) return;

    await http.post(
      Uri.parse("$baseUrl/companion_delete_reminder/"),
      body: {'pid': pid},
    );

    Fluttertoast.showToast(msg: "Reminder Deleted");
    fetchReminders();
  }

  // 📅 Date picker
  Future<void> pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pill Reminder"),
        backgroundColor: Colors.green,
      ),
      body: baseUrl == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [

            // ➕ Add Reminder Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    TextField(
                      controller: medicineController,
                      decoration: const InputDecoration(
                        labelText: "Medicine Name",
                        prefixIcon: Icon(Icons.medication),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: dosageController,
                      decoration: const InputDecoration(
                        labelText: "Dosage",
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ⏰ TIME FIELD (UPDATED) ✅
                    TextField(
                      controller: timeController,
                      readOnly: true,
                      onTap: pickTime,
                      decoration: const InputDecoration(
                        labelText: "Taking Time",
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField(
                            value: foodType,
                            items: ["After Food", "Before Food"]
                                .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => foodType = v!),
                            decoration:
                            const InputDecoration(labelText: "Food"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField(
                            value: medicineType,
                            items: ["Tablet", "Syrup", "Injection"]
                                .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => medicineType = v!),
                            decoration:
                            const InputDecoration(labelText: "Type"),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Date: ${selectedDate.toString().split(" ")[0]}",
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.calendar_month),
                          onPressed: pickDate,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        onPressed: addReminder,
                        child: const Text("Add Reminder"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 📋 Reminder List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final r = reminders[index];
                return Card(
                  elevation: 3,
                  child: ListTile(
                    leading: const Icon(
                      Icons.medication_outlined,
                      color: Colors.green,
                    ),
                    title: Text(r['medicine_name']),
                    subtitle: Text(
                      "Date: ${r['date']}\n"
                          "Time: ${r['taking_time']}\n"
                          "Dosage: ${r['dosage']}\n"
                          "${r['after_food_or_before_food']}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          deleteReminder(r['id'].toString()),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
