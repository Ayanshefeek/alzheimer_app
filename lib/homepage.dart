

//
//
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:vlm/patient/view%20patient%20alert%202.dart';
// import 'package:vlm/send%20complaint.dart';
// import 'package:vlm/send%20feedback.dart';
// import 'package:vlm/view%20User.dart';
// import 'package:vlm/view%20profile.dart';
// import 'package:vlm/view%20reply.dart';
//
// import 'add User.dart';
// import 'login.dart';
//
// class CompanionHomePage extends StatefulWidget {
//   @override
//   _CompanionHomePageState createState() => _CompanionHomePageState();
// }
//
// class _CompanionHomePageState extends State<CompanionHomePage> {
//   String companionName = "Welcome CareTaker";
//   int _alertCount = 0; // Live alert badge count
//   bool _isPolling = false;
//   Timer? _pollingTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _startLiveAlertPolling(); // Start live polling for alerts
//   }
//
//   @override
//   void dispose() {
//     _pollingTimer?.cancel();
//     super.dispose();
//   }
//
//   // Start live polling for alerts (every 30 seconds)
//   void _startLiveAlertPolling() {
//     _fetchAlertCount(); // Initial fetch
//     _pollingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
//       _fetchAlertCount();
//     });
//   }
//
//   // Fetch live alert count from backend (simplified call to caretaker_view_alert)
//   Future<void> _fetchAlertCount() async {
//     if (_isPolling) return;
//     _isPolling = true;
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final String? baseUrl = prefs.getString('url');
//       final String? lid = prefs.getString('lid'); // Caretaker's lid
//
//       if (baseUrl == null || lid == null) {
//         print('Polling skipped: URL or LID not found');
//         return;
//       }
//
//       final Uri url = Uri.parse('$baseUrl/caretaker_view_alert/');
//
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: {'lid': lid},
//       ).timeout(const Duration(seconds: 10));
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           final newCount = data['total_alerts'] as int;
//           if (newCount != _alertCount && mounted) {
//             setState(() {
//               _alertCount = newCount;
//             });
//             // Optional: Show snackbar for new alerts
//             if (newCount > 0) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('New alert! $newCount patients outside safe zone 🚨'),
//                   backgroundColor: Colors.red,
//                   duration: const Duration(seconds: 3),
//                 ),
//               );
//             }
//           }
//         }
//       }
//     } catch (e) {
//       print('Polling error: $e');
//     } finally {
//       _isPolling = false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Header Section
//             _buildHeader(),
//             SizedBox(height: 20),
//
//             // Quick Actions Grid
//             Expanded(
//               child: _buildQuickActions(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.blue[700]!, Colors.purple[700]!],
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Welcome Back,",
//                     style: TextStyle(
//                       color: Colors.white70,
//                       fontSize: 16,
//                     ),
//                   ),
//                   Text(
//                     companionName,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//               Stack(
//                 children: [
//                   CircleAvatar(
//                     radius: 25,
//                     backgroundColor: Colors.white,
//                     child: Icon(
//                       Icons.notifications,
//                       color: Colors.blue[700],
//                       size: 30,
//                     ),
//                   ),
//                   if (_alertCount > 0)
//                     Positioned(
//                       right: 0,
//                       top: 0,
//                       child: Container(
//                         padding: EdgeInsets.all(2),
//                         decoration: BoxDecoration(
//                           color: Colors.red,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         constraints: BoxConstraints(
//                           minWidth: 12,
//                           minHeight: 12,
//                         ),
//                         child: Text(
//                           '$_alertCount',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 8,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ],
//           ),
//           SizedBox(height: 20),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQuickActions() {
//     return Padding(
//       padding: EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Quick Actions",
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           SizedBox(height: 15),
//           Expanded(
//             child: GridView(
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 childAspectRatio: 1.1,
//               ),
//               children: [
//                 _buildActionCard(
//                   "Profile",
//                   Icons.chat,
//                   Colors.purple,
//                       () => _navigateToViewCompanionProfile(),
//                 ),
//                 _buildActionCard(
//                   " Users",
//                   Icons.people,
//                   Colors.green,
//                       () => _navigateToViewBlind(),
//                 ),
//                 _buildActionCard(
//                   "Send Feedback",
//                   Icons.feedback,
//                   Colors.orange,
//                       () => _navigateToSendFeedback(),
//                 ),
//
//                 _buildActionCard(
//                   "Complaint",
//                   Icons.chat,
//                   Colors.purple,
//                       () => _navigateToViewReplies(),
//                 ),
//
//
//                 _buildActionCard(
//                   "Emergency Help",
//                   Icons.emergency,
//                   Colors.red[700]!,
//                       () => _handleEmergency(),
//                 ),
//
//                 _buildLiveAlertCard(), // Updated alert card with live badge
//
//                 _buildActionCard(
//                   "Logout",
//                   Icons.logout,
//                   Colors.blue[700]!,
//                       () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => MyLoginPage(title: ''),
//                       ),
//                     );
//                   },
//                 ),
//
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Live Alert Card with Badge (without external package)
//   Widget _buildLiveAlertCard() {
//     return Stack(
//       children: [
//         _buildActionCard(
//           "Alert",
//           Icons.add_alert,
//           Colors.blue[700]!,
//               () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 // builder: (context) => CaretakerAlerts_Patient_notification(),
//                 builder: (context) => CaretakerAlertsPatientNotification(),
//               ),
//             );
//           },
//         ),
//         if (_alertCount > 0)
//           Positioned(
//             right: 8,
//             top: 8,
//             child: Container(
//               padding: EdgeInsets.all(2),
//               decoration: BoxDecoration(
//                 color: Colors.red,
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               constraints: BoxConstraints(
//                 minWidth: 16,
//                 minHeight: 16,
//               ),
//               child: Text(
//                 '$_alertCount',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 10,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Container(
//           padding: EdgeInsets.all(15),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
//             ),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   icon,
//                   color: color,
//                   size: 30,
//                 ),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 title,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey[800],
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Navigation Methods (unchanged)
//   void _navigateToViewBlind() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewUser(title: '',)),
//     );
//   }
//
//   void _navigateToSendFeedback() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => Sendreview(title: '',)),
//     );
//   }
//
//   void _navigateToViewReplies() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewReply(title: '',)),
//     );
//   }
//
//   void _navigateToViewCompanionProfile() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewCompanionProfile()),
//     );
//   }
//
//   void _handleEmergency() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Emergency Help"),
//         content: Text("Are you sure you want to send an emergency alert?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _sendEmergencyAlert();
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: Text("Send Alert"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _sendEmergencyAlert() {
//     // Implement emergency alert functionality
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text("Emergency alert sent successfully!"),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }
// }
//
// // Placeholder pages (unchanged)
// class AddBlindUserPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Add  User")),
//       body: Center(child: Text("Add  User Page")),
//     );
//   }
// }
//
// class ViewBlindUsersPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("View  Users")),
//       body: Center(child: Text("View  Users Page")),
//     );
//   }
// }
//
// class SendFeedbackPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Send Feedback")),
//       body: Center(child: Text("Send Feedback Page")),
//     );
//   }
// }
//
// class SendComplaintPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Send Complaint")),
//       body: Center(child: Text("Send Complaint Page")),
//     );
//   }
// }
//
// class ViewRepliesPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("View Replies")),
//       body: Center(child: Text("View Replies Page")),
//     );
//   }
// }
//
// void main() {
//   runApp(MaterialApp(
//     home: CompanionHomePage(),
//     theme: ThemeData(
//       primarySwatch: Colors.blue,
//       fontFamily: 'Inter',
//     ),
//   ));
// }








//
//
//
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/painting.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:vlm/patient/face%20detection%20new.dart';
// import 'package:vlm/patient/view%20patient%20alert%202.dart';
// import 'package:vlm/send%20complaint.dart';
// import 'package:vlm/send%20feedback.dart';
// import 'package:vlm/view%20User.dart';
// import 'package:vlm/view%20caretaker_safezone%20emergency%20alert%20.dart';
// import 'package:vlm/view%20profile.dart';
// import 'package:vlm/view%20reply.dart';
//
// import 'add User.dart';
// import 'login.dart';
//
// class CompanionHomePage extends StatefulWidget {
//   @override
//   _CompanionHomePageState createState() => _CompanionHomePageState();
// }
//
// class _CompanionHomePageState extends State<CompanionHomePage> with TickerProviderStateMixin {
//   String companionName = "Welcome CareTaker";
//   int _alertCount = 0; // Live alert badge count
//   bool _isPolling = false;
//   Timer? _pollingTimer;
//
//   late AnimationController _controller;
//   late Animation<double> _animation;
//   int _currentIndex = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     _startLiveAlertPolling(); // Start live polling for alerts
//
//     _controller = AnimationController(
//       duration: const Duration(seconds: 4),
//       vsync: this,
//     )..repeat(reverse: true);
//     _animation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeInOut,
//     ));
//   }
//
//   @override
//   void dispose() {
//     _pollingTimer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   // Start live polling for alerts (every 30 seconds)
//   void _startLiveAlertPolling() {
//     _fetchAlertCount(); // Initial fetch
//     _pollingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
//       _fetchAlertCount();
//     });
//   }
//
//   // Fetch live alert count from backend (simplified call to caretaker_view_alert)
//   Future<void> _fetchAlertCount() async {
//     if (_isPolling) return;
//     _isPolling = true;
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final String? baseUrl = prefs.getString('url');
//       final String? lid = prefs.getString('lid'); // Caretaker's lid
//
//       if (baseUrl == null || lid == null) {
//         print('Polling skipped: URL or LID not found');
//         return;
//       }
//
//       final Uri url = Uri.parse('$baseUrl/caretaker_view_alert/');
//
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: {'lid': lid},
//       ).timeout(const Duration(seconds: 10));
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           final newCount = data['total_alerts'] as int;
//           if (newCount != _alertCount && mounted) {
//             setState(() {
//               _alertCount = newCount;
//             });
//             // Optional: Show snackbar for new alerts
//             if (newCount > 0) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('New alert! $newCount patients outside safe zone 🚨'),
//                   backgroundColor: Colors.red,
//                   duration: const Duration(seconds: 3),
//                 ),
//               );
//             }
//           }
//         }
//       }
//     } catch (e) {
//       print('Polling error: $e');
//     } finally {
//       _isPolling = false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Text(
//           "Alzheimer's Detections",
//           style: TextStyle(
//             color: Colors.black,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         leading: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: CircleAvatar(
//             backgroundColor: Colors.grey[300],
//             child: Icon(Icons.account_circle, color: Colors.grey),
//           ),
//         ),
//         actions: [
//           Stack(
//             children: [
//               IconButton(
//                 icon: Icon(Icons.notifications_outlined, color: Colors.black),
//                 onPressed: () {
//
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => Caretaker_view_safezone_alerts(),
//                     ),
//                   );
//                 },
//               ),
//               if (_alertCount > 0)
//                 Positioned(
//                   right: 0,
//                   top: 0,
//                   child: Container(
//                     padding: EdgeInsets.all(2),
//                     decoration: BoxDecoration(
//                       color: Colors.red,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     constraints: BoxConstraints(
//                       minWidth: 12,
//                       minHeight: 12,
//                     ),
//                     child: Text(
//                       '$_alertCount',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 8,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ],
//       ),
//       body: AnimatedBuilder(
//         animation: _animation,
//         builder: (context, child) {
//           return Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight,
//                 colors: [
//                   Colors.purple[100]!,
//                   Colors.purple[50]!,
//                   Colors.purple[100]!,
//                 ],
//
//               ),
//             ),
//             child: WillPopScope(
//               onWillPop: ()async{
//                 Navigator.push(context, MaterialPageRoute(builder: (context) => CompanionHomePage()));
//                 return false;
//               },
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.fromLTRB(16.0, MediaQuery.of(context).padding.top + 80, 16.0, 16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Title
//                     Row(
//                       children: [
//                         Icon(Icons.support_agent, color: Colors.purple),
//                         SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             "Welcome Back, $companionName",
//                             style: TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 24),
//
//                     // Alert Count Display
//                     if (_alertCount > 0)
//                       Text(
//                         'Active Alerts: $_alertCount',
//                         style: TextStyle(
//                           color: Colors.red,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     SizedBox(height: 24),
//
//                     // Quick Actions Section
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "Quick Actions",
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 16),
//
//                     // Grid of Action Cards
//                     GridView.count(
//                       shrinkWrap: true,
//                       physics: NeverScrollableScrollPhysics(),
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 16,
//                       mainAxisSpacing: 16,
//                       childAspectRatio: 1.1,
//                       children: [
//                         _buildActionCard(
//                           "Profile",
//                           Icons.chat,
//                           Colors.purple,
//                               () => _navigateToViewCompanionProfile(),
//                         ),
//                         _buildActionCard(
//                           " Users",
//                           Icons.people,
//                           Colors.green,
//                               () => _navigateToViewBlind(),
//                         ),
//                         _buildActionCard(
//                           "Send Feedback",
//                           Icons.feedback,
//                           Colors.orange,
//                               () => _navigateToSendFeedback(),
//                         ),
//                         _buildActionCard(
//                           "Complaint",
//                           Icons.chat,
//                           Colors.purple,
//                               () => _navigateToViewReplies(),
//                         ),
//
//                         _buildActionCard(
//                           "Patient Alert",
//                           Icons.add_alert,
//                           Colors.green[700]!,
//                               () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => Caretaker_view_safezone_alerts(),
//                               ),
//                             );
//                           },
//                         ),
//
//
//                         // _buildActionCard(
//                         //   "Emergency ",
//                         //   Icons.emergency,
//                         //   Colors.red[700]!,
//                         //       () => _handleEmergency(),
//                         // ),
//
//
//                         _buildActionCard(
//                           "Logout",
//                           Icons.logout,
//                           Colors.blue[700]!,
//                               () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => MyLoginPage(title: ''),
//                               ),
//                             );
//                           },
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 16),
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
//   // Live Alert Card with Badge (without external package)
//   Widget _buildLiveAlertCard() {
//     return Stack(
//       children: [
//         _buildActionCard(
//           "Alert",
//           Icons.add_alert,
//           Colors.blue[700]!,
//               () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => CaretakerAlertsPatientNotification(),
//               ),
//             );
//           },
//         ),
//         if (_alertCount > 0)
//           Positioned(
//             right: 8,
//             top: 8,
//             child: Container(
//               padding: EdgeInsets.all(2),
//               decoration: BoxDecoration(
//                 color: Colors.red,
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               constraints: BoxConstraints(
//                 minWidth: 16,
//                 minHeight: 16,
//               ),
//               child: Text(
//                 '$_alertCount',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 10,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
//     return Card(
//       color: Colors.purple[50],
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircleAvatar(
//                 radius: 25,
//                 backgroundColor: color.withOpacity(.2),
//                 child: Icon(icon, color: color, size: 30),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Navigation Methods (unchanged)
//   void _navigateToViewBlind() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewUser(title: '',)),
//     );
//   }
//
//   void _navigateToSendFeedback() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => Sendreview(title: '',)),
//     );
//   }
//
//   void _navigateToViewReplies() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewReply(title: '',)),
//     );
//   }
//
//   void _navigateToViewCompanionProfile() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ViewCompanionProfile()),
//     );
//   }
//
//   void _handleEmergency() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Emergency Help"),
//         content: Text("Are you sure you want to send an emergency alert?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _sendEmergencyAlert();
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: Text("Send Alert"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _sendEmergencyAlert() {
//     // Implement emergency alert functionality
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text("Emergency alert sent successfully!"),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }
// }
//
//
//
//
//
// void main() {
//   runApp(MaterialApp(
//     title: 'Alzheimer\'s Detections',
//     home: CompanionHomePage(),
//     theme: ThemeData(
//       primarySwatch: Colors.blue,
//       fontFamily: 'Inter',
//     ),
//   ));
// }













//new



import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // ← Added

import 'package:vlm/patient/face%20detection%20new.dart';
import 'package:vlm/patient/view%20patient%20alert%202.dart';
import 'package:vlm/send%20complaint.dart';
import 'package:vlm/send%20feedback.dart';
import 'package:vlm/view%20User.dart';
import 'package:vlm/view%20caretaker_safezone%20emergency%20alert%20.dart';
import 'package:vlm/view%20profile.dart';
import 'package:vlm/view%20reply.dart';

import 'add User.dart';
import 'login.dart';

class CompanionHomePage extends StatefulWidget {
  @override
  _CompanionHomePageState createState() => _CompanionHomePageState();
}

class _CompanionHomePageState extends State<CompanionHomePage> with TickerProviderStateMixin {
  String companionName = "Welcome CareTaker";
  int _alertCount = 0;
  bool _isPolling = false;
  Timer? _pollingTimer;

  // ==================== Added for Local Notifications ====================
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final Set<String> _shownAlertIds = {}; // To avoid duplicate notifications
  // =====================================================================

  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _initNotifications();                    // ← Added
    _startLiveAlertPolling();
    _checkInitialAlerts();                   // ← Added (optional)

    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ==================== NEW: Notification Setup ====================
  Future<void> _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _notifications.initialize(initSettings);

    // Safe Zone Emergency Channel
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
      'safezone_emergency',
      'Safe Zone Emergency Alerts',
      description: 'Urgent alerts for patients leaving safe zone',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    ));
  }

  // Optional: Initial check
  Future<void> _checkInitialAlerts() async {
    await Future.delayed(const Duration(seconds: 2));
    _fetchAlertCount();
  }

  // ==================== Updated Polling with Notification ====================
  void _startLiveAlertPolling() {
    _fetchAlertCount(); // Initial fetch
    _pollingTimer = Timer.periodic(const Duration(seconds: 25), (timer) {  // Slightly faster polling
      _fetchAlertCount();
    });
  }

  Future<void> _fetchAlertCount() async {
    if (_isPolling) return;
    _isPolling = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? baseUrl = prefs.getString('url');
      final String? lid = prefs.getString('lid');

      if (baseUrl == null || lid == null) return;

      // final Uri url = Uri.parse('$baseUrl/caretaker_view_alert/');
      final Uri url = Uri.parse('$baseUrl/caretaker_view__safezone_alerts/');


      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'lid': lid},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          final newCount = data['total_alerts'] as int? ?? 0;

          if (newCount > _alertCount && newCount > 0) {
            // Show Local Notification when new alerts appear
            await _showEmergencyNotification(newCount);
          }

          if (mounted) {
            setState(() {
              _alertCount = newCount;
            });
          }
        }
      }
    } catch (e) {
      print('Polling error: $e');
    } finally {
      _isPolling = false;
    }
  }

  // ==================== NEW: Show Emergency Notification ====================
  Future<void> _showEmergencyNotification(int count) async {
    final id = DateTime.now().millisecondsSinceEpoch % 100000;

    await _notifications.show(
      id,
      '🚨 SAFE ZONE EMERGENCY',
      '$count patient(s) have left their safe zone!',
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Your existing build method remains completely unchanged
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Alzheimer's Detections",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: Icon(Icons.account_circle, color: Colors.grey),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications_outlined, color: Colors.black),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Caretaker_view_safezone_alerts(),
                    ),
                  );
                },
              ),
              if (_alertCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: Text(
                      '$_alertCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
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
                Navigator.push(context, MaterialPageRoute(builder: (context) => CompanionHomePage()));
                return false;
              },
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.0, MediaQuery.of(context).padding.top + 80, 16.0, 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.support_agent, color: Colors.purple),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Welcome Back, $companionName",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),

                    if (_alertCount > 0)
                      Text(
                        'Active Alerts: $_alertCount',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Quick Actions",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        _buildActionCard("Profile", Icons.chat, Colors.purple, () => _navigateToViewCompanionProfile()),
                        _buildActionCard("Users", Icons.people, Colors.green, () => _navigateToViewBlind()),
                        _buildActionCard("Send Feedback", Icons.feedback, Colors.orange, () => _navigateToSendFeedback()),
                        _buildActionCard("Complaint", Icons.chat, Colors.purple, () => _navigateToViewReplies()),
                        _buildActionCard(
                          "Patient Alert",
                          Icons.add_alert,
                          Colors.green[700]!,
                              () => Navigator.push(context, MaterialPageRoute(builder: (_) => Caretaker_view_safezone_alerts())),
                        ),
                        _buildActionCard(
                          "Logout",
                          Icons.logout,
                          Colors.blue[700]!,
                              () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyLoginPage(title: ''))),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // All your existing methods (_buildActionCard, navigation methods, etc.) remain unchanged
  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      color: Colors.purple[50],
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color.withOpacity(.2),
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

  void _navigateToViewBlind() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewUser(title: '',)));
  }

  void _navigateToSendFeedback() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => Sendreview(title: '',)));
  }

  void _navigateToViewReplies() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewReply(title: '',)));
  }

  void _navigateToViewCompanionProfile() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewCompanionProfile()));
  }
}