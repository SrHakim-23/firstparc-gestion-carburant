// // import 'package:flutter/material.dart';
// // import 'package:First_Parc_Web/src/core/constants/constants.dart';
// // import 'package:google_fonts/google_fonts.dart';

// // class BlocageDifferenceKMSPage extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(16.0),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             'Blocage différence KMS',
// //             style: GoogleFonts.poppins(
// //               fontSize: 24,
// //               fontWeight: FontWeight.w600,
// //               color: Colors.black87,
// //             ),
// //           ),
// //           const SizedBox(height: 10),
// //           Text(
// //             'Gérer les blocages basés sur les différences de kilomètres.',
// //             style: GoogleFonts.poppins(
// //               fontSize: 16,
// //               color: Colors.black54,
// //             ),
// //           ),
// //           const SizedBox(height: 20),
// //           TextField(
// //             decoration: InputDecoration(
// //               labelText: 'Différence KMS maximale',
// //               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //               suffixText: 'km',
// //             ),
// //             keyboardType: TextInputType.number,
// //             onChanged: (value) {
// //               // Add KMS difference logic here
// //             },
// //           ),
// //           const SizedBox(height: 20),
// //           SwitchListTile(
// //             title: Text(
// //               'Activer le blocage',
// //               style: GoogleFonts.poppins(),
// //             ),
// //             value: false,
// //             onChanged: (value) {
// //               // Add toggle logic here
// //             },
// //             activeColor: primaryColor,
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class BlocageDifferenceKMSPage extends StatefulWidget {
//   @override
//   _BlocageDifferenceKMSPageState createState() =>
//       _BlocageDifferenceKMSPageState();
// }

// class _BlocageDifferenceKMSPageState extends State<BlocageDifferenceKMSPage> {
//   List<User> users = [
//     User(login: 'Admin', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'DGA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'SAIDA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'OMAR', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'NADIA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'ISMAIL', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'ZAHRA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'FERIEL', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'OUMMA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'MAHER', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'WALD', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'THOURAYA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'HICHEM', differenceKMS: 999999999, isBlocked: false),
//   ];

//   bool get isMobile => MediaQuery.of(context).size.width < 600;

//   void _handleValidation() {
//     // Here you can add your validation logic
//     // For example, save the changes to a database or API
//     print('Validation pressed');
//     print('Current user states:');
//     for (var user in users) {
//       print('${user.login}: Blocked - ${user.isBlocked}');
//     }

//     // Show a confirmation dialog or snackbar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Modifications enregistrées avec succès'),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Blocage différence KMS',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Gérer les blocages basés sur les différences de kilomètres.',
//             style: GoogleFonts.poppins(fontSize: 16, color: Colors.black54),
//           ),
//           const SizedBox(height: 20),

//           // Table Header
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(8),
//                 topRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Login',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Différence KMS',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Blocage',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table Rows
//           Expanded(
//             child: ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (context, index) {
//                 final user = users[index];
//                 return Container(
//                   decoration: BoxDecoration(
//                     border: Border(
//                       bottom: BorderSide(color: Colors.grey[300]!),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.login,
//                             style: GoogleFonts.poppins(color: Colors.black87),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.differenceKMS.toString(),
//                             style: GoogleFonts.poppins(color: Colors.black87),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Checkbox(
//                             value: user.isBlocked,
//                             onChanged: (bool? value) {
//                               setState(() {
//                                 users[index] = user.copyWith(
//                                   isBlocked: value ?? false,
//                                 );
//                               });
//                             },
//                             activeColor: Color(0xFF1976D2),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Total count
//           Container(
//             padding: const EdgeInsets.all(12.0),
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(8),
//                 bottomRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   'Total Utilisateurs:${users.length}'.toString(),
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Valider Button
//           const SizedBox(height: 20),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               onPressed: _handleValidation,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF1976D2),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ),
//               icon: Icon(Icons.check_circle_outline, size: 20),
//               label: Text(
//                 "Valider",
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class User {
//   final String login;
//   final int differenceKMS;
//   final bool isBlocked;

//   User({
//     required this.login,
//     required this.differenceKMS,
//     required this.isBlocked,
//   });

//   User copyWith({String? login, int? differenceKMS, bool? isBlocked}) {
//     return User(
//       login: login ?? this.login,
//       differenceKMS: differenceKMS ?? this.differenceKMS,
//       isBlocked: isBlocked ?? this.isBlocked,
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:First_Parc_Web/src/core/utils/responsive.dart';

// class BlocageDifferenceKMSPage extends StatefulWidget {
//   @override
//   _BlocageDifferenceKMSPageState createState() =>
//       _BlocageDifferenceKMSPageState();
// }

// class _BlocageDifferenceKMSPageState extends State<BlocageDifferenceKMSPage> {
//   List<User> users = [
//     User(login: 'Admin', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'DGA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'SAIDA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'OMAR', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'NADIA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'ISMAIL', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'ZAHRA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'FERIEL', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'OUMMA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'MAHER', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'WALD', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'THOURAYA', differenceKMS: 999999999, isBlocked: false),
//     User(login: 'HICHEM', differenceKMS: 999999999, isBlocked: false),
//   ];

//   void _handleValidation() {
//     print('Validation pressed');
//     print('Current user states:');
//     for (var user in users) {
//       print('${user.login}: Blocked - ${user.isBlocked}');
//     }

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Modifications enregistrées avec succès'),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Responsive(
//       mobile: _buildMobileLayout(),
//       tablet: _buildTabletLayout(),
//       desktop: _buildDesktopLayout(),
//     );
//   }

//   Widget _buildMobileLayout() {
//     return Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Text(
//             'Blocage différence KMS',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Gérer les blocages basés sur les différences de kilomètres.',
//             style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
//           ),
//           const SizedBox(height: 16),

//           // Table Header - Smaller text for mobile
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(8),
//                 topRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(
//                       10.0,
//                     ), // Slightly smaller padding
//                     child: Text(
//                       'Login',
//                       style: GoogleFonts.poppins(
//                         fontSize: 10.5, // Smaller font for mobile
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Text(
//                       'Différence KMS',
//                       style: GoogleFonts.poppins(
//                         fontSize: 10.5, // Smaller font for mobile
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Text(
//                       'Blocage',
//                       style: GoogleFonts.poppins(
//                         fontSize: 10.5, // Smaller font for mobile
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table Rows
//           Expanded(
//             child: ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (context, index) {
//                 final user = users[index];
//                 return Container(
//                   decoration: BoxDecoration(
//                     border: Border(
//                       bottom: BorderSide(color: Colors.grey[300]!),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(
//                             10.0,
//                           ), // Smaller padding
//                           child: Text(
//                             user.login,
//                             style: GoogleFonts.poppins(
//                               fontSize: 12, // Slightly smaller for mobile
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(10.0),
//                           child: Text(
//                             user.differenceKMS.toString(),
//                             style: GoogleFonts.poppins(
//                               fontSize: 12, // Slightly smaller for mobile
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Padding(
//                           padding: const EdgeInsets.all(10.0),
//                           child: Checkbox(
//                             value: user.isBlocked,
//                             onChanged: (bool? value) {
//                               setState(() {
//                                 users[index] = user.copyWith(
//                                   isBlocked: value ?? false,
//                                 );
//                               });
//                             },
//                             activeColor: Color(0xFF1976D2),
//                             materialTapTargetSize:
//                                 MaterialTapTargetSize.shrinkWrap,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Total count
//           Container(
//             padding: const EdgeInsets.all(10.0),
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(8),
//                 bottomRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   'Total Utilisateurs: ${users.length}',
//                   style: GoogleFonts.poppins(
//                     fontSize: 12, // Smaller for mobile
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Valider Button
//           const SizedBox(height: 16),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               onPressed: _handleValidation,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF1976D2),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ),
//               icon: Icon(Icons.check_circle_outline, size: 18),
//               label: Text(
//                 "Valider",
//                 style: GoogleFonts.poppins(
//                   fontSize: 14, // Smaller for mobile
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabletLayout() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Blocage différence KMS',
//             style: GoogleFonts.poppins(
//               fontSize: 22,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Gérer les blocages basés sur les différences de kilomètres.',
//             style: GoogleFonts.poppins(fontSize: 15, color: Colors.black54),
//           ),
//           const SizedBox(height: 20),

//           // Table Header
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(8),
//                 topRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Login',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Différence KMS',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Blocage',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table Rows
//           Expanded(
//             child: ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (context, index) {
//                 final user = users[index];
//                 return Container(
//                   decoration: BoxDecoration(
//                     border: Border(
//                       bottom: BorderSide(color: Colors.grey[300]!),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.login,
//                             style: GoogleFonts.poppins(
//                               fontSize: 14,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.differenceKMS.toString(),
//                             style: GoogleFonts.poppins(
//                               fontSize: 14,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Checkbox(
//                             value: user.isBlocked,
//                             onChanged: (bool? value) {
//                               setState(() {
//                                 users[index] = user.copyWith(
//                                   isBlocked: value ?? false,
//                                 );
//                               });
//                             },
//                             activeColor: Color(0xFF1976D2),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Total count
//           Container(
//             padding: const EdgeInsets.all(12.0),
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(8),
//                 bottomRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   'Total Utilisateurs: ${users.length}',
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Valider Button
//           const SizedBox(height: 20),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               onPressed: _handleValidation,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF1976D2),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ),
//               icon: Icon(Icons.check_circle_outline, size: 20),
//               label: Text(
//                 "Valider",
//                 style: GoogleFonts.poppins(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDesktopLayout() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Blocage différence KMS',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Gérer les blocages basés sur les différences de kilomètres.',
//             style: GoogleFonts.poppins(fontSize: 16, color: Colors.black54),
//           ),
//           const SizedBox(height: 20),

//           // Table Header
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(8),
//                 topRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Login',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Différence KMS',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Text(
//                       'Blocage',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table Rows
//           Expanded(
//             child: ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (context, index) {
//                 final user = users[index];
//                 return Container(
//                   decoration: BoxDecoration(
//                     border: Border(
//                       bottom: BorderSide(color: Colors.grey[300]!),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.login,
//                             style: GoogleFonts.poppins(color: Colors.black87),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 2,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Text(
//                             user.differenceKMS.toString(),
//                             style: GoogleFonts.poppins(color: Colors.black87),
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Padding(
//                           padding: const EdgeInsets.all(12.0),
//                           child: Checkbox(
//                             value: user.isBlocked,
//                             onChanged: (bool? value) {
//                               setState(() {
//                                 users[index] = user.copyWith(
//                                   isBlocked: value ?? false,
//                                 );
//                               });
//                             },
//                             activeColor: Color(0xFF1976D2),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Total count
//           Container(
//             padding: const EdgeInsets.all(12.0),
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(8),
//                 bottomRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   'Total Utilisateurs: ${users.length}',
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Valider Button
//           const SizedBox(height: 20),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               onPressed: _handleValidation,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFF1976D2),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ),
//               icon: Icon(Icons.check_circle_outline, size: 20),
//               label: Text(
//                 "Valider",
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class User {
//   final String login;
//   final int differenceKMS;
//   final bool isBlocked;

//   User({
//     required this.login,
//     required this.differenceKMS,
//     required this.isBlocked,
//   });

//   User copyWith({String? login, int? differenceKMS, bool? isBlocked}) {
//     return User(
//       login: login ?? this.login,
//       differenceKMS: differenceKMS ?? this.differenceKMS,
//       isBlocked: isBlocked ?? this.isBlocked,
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:First_Parc_Web/src/core/utils/responsive.dart';

class BlocageDifferenceKMSPage extends StatefulWidget {
  @override
  _BlocageDifferenceKMSPageState createState() =>
      _BlocageDifferenceKMSPageState();
}

class _BlocageDifferenceKMSPageState extends State<BlocageDifferenceKMSPage> {
  List<User> users = [
    User(login: 'Admin', differenceKMS: 999999999, isBlocked: false),
    User(login: 'DGA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'SAIDA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'OMAR', differenceKMS: 999999999, isBlocked: false),
    User(login: 'NADIA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'ISMAIL', differenceKMS: 999999999, isBlocked: false),
    User(login: 'ZAHRA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'FERIEL', differenceKMS: 999999999, isBlocked: false),
    User(login: 'OUMMA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'MAHER', differenceKMS: 999999999, isBlocked: false),
    User(login: 'WALD', differenceKMS: 999999999, isBlocked: false),
    User(login: 'THOURAYA', differenceKMS: 999999999, isBlocked: false),
    User(login: 'HICHEM', differenceKMS: 999999999, isBlocked: false),
  ];

  void _handleValidation() {
    print('Validation pressed');
    print('Current user states:');
    for (var user in users) {
      print('${user.login}: Blocked - ${user.isBlocked}');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Modifications enregistrées avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Responsive(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0), // Reduced from 12
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Blocage différence KMS',
                style: GoogleFonts.poppins(
                  fontSize: 16, // Reduced from 20
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6), // Reduced from 8
              Text(
                'Gérer les blocages basés sur les différences de kilomètres.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.black54,
                ), // Reduced from 14
              ),
              const SizedBox(height: 12), // Reduced from 16
              // Table Header
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6), // Reduced from 8
                    topRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0), // Reduced from 10
                        child: Text(
                          'Login',
                          style: GoogleFonts.poppins(
                            fontSize: 10, // Reduced from 10.5
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(
                          'Différence KMS',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(
                          'Blocage',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Table Rows
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(
                              6.0,
                            ), // Reduced from 10
                            child: Text(
                              user.login,
                              style: GoogleFonts.poppins(
                                fontSize: 10, // Reduced from 12
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Text(
                              user.differenceKMS.toString(),
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Checkbox(
                              value: user.isBlocked,
                              onChanged: (bool? value) {
                                setState(() {
                                  users[index] = user.copyWith(
                                    isBlocked: value ?? false,
                                  );
                                });
                              },
                              activeColor: Color(0xFF1976D2),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Total count
              Container(
                padding: const EdgeInsets.all(6.0), // Reduced from 10
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(6), // Reduced from 8
                    bottomRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Total Utilisateurs: ${users.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 10, // Reduced from 12
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Valider Button
              const SizedBox(height: 12), // Reduced from 16
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _handleValidation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, // Reduced from 20
                      vertical: 6, // Reduced from 10
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4), // Reduced from 6
                    ),
                  ),
                  icon: Icon(
                    Icons.check_circle_outline,
                    size: 14,
                  ), // Reduced from 18
                  label: Text(
                    "Valider",
                    style: GoogleFonts.poppins(
                      fontSize: 12, // Reduced from 14
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0), // Reduced from 16
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blocage différence KMS',
                style: GoogleFonts.poppins(
                  fontSize: 18, // Reduced from 22
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6), // Reduced from 8
              Text(
                'Gérer les blocages basés sur les différences de kilomètres.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.black54,
                ), // Reduced from 15
              ),
              const SizedBox(height: 12), // Reduced from 20
              // Table Header
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6), // Reduced from 8
                    topRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0), // Reduced from 12
                        child: Text(
                          'Login',
                          style: GoogleFonts.poppins(
                            fontSize: 12, // Reduced from 14
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Différence KMS',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Blocage',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Table Rows
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              user.login,
                              style: GoogleFonts.poppins(
                                fontSize: 12, // Reduced from 14
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              user.differenceKMS.toString(),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Checkbox(
                              value: user.isBlocked,
                              onChanged: (bool? value) {
                                setState(() {
                                  users[index] = user.copyWith(
                                    isBlocked: value ?? false,
                                  );
                                });
                              },
                              activeColor: Color(0xFF1976D2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Total count
              Container(
                padding: const EdgeInsets.all(8.0), // Reduced from 12
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(6), // Reduced from 8
                    bottomRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Total Utilisateurs: ${users.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 12, // Reduced from 14
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Valider Button
              const SizedBox(height: 12), // Reduced from 20
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _handleValidation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, // Reduced from 24
                      vertical: 8, // Reduced from 12
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: Icon(
                    Icons.check_circle_outline,
                    size: 16,
                  ), // Reduced from 20
                  label: Text(
                    "Valider",
                    style: GoogleFonts.poppins(
                      fontSize: 14, // Reduced from 15
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0), // Reduced from 16
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blocage différence KMS',
                style: GoogleFonts.poppins(
                  fontSize: 20, // Reduced from 24
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8), // Reduced from 10
              Text(
                'Gérer les blocages basés sur les différences de kilomètres.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.black54,
                ), // Reduced from 16
              ),
              const SizedBox(height: 12), // Reduced from 20
              // Table Header
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6), // Reduced from 8
                    topRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0), // Reduced from 12
                        child: Text(
                          'Login',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Différence KMS',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Blocage',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Table Rows
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              user.login,
                              style: GoogleFonts.poppins(color: Colors.black87),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              user.differenceKMS.toString(),
                              style: GoogleFonts.poppins(color: Colors.black87),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Checkbox(
                              value: user.isBlocked,
                              onChanged: (bool? value) {
                                setState(() {
                                  users[index] = user.copyWith(
                                    isBlocked: value ?? false,
                                  );
                                });
                              },
                              activeColor: Color(0xFF1976D2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Total count
              Container(
                padding: const EdgeInsets.all(8.0), // Reduced from 12
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(6), // Reduced from 8
                    bottomRight: Radius.circular(6), // Reduced from 8
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Total Utilisateurs: ${users.length}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Valider Button
              const SizedBox(height: 12), // Reduced from 20
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _handleValidation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, // Reduced from 24
                      vertical: 8, // Reduced from 12
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: Icon(
                    Icons.check_circle_outline,
                    size: 16,
                  ), // Reduced from 20
                  label: Text(
                    "Valider",
                    style: GoogleFonts.poppins(
                      fontSize: 14, // Reduced from 16
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class User {
  final String login;
  final int differenceKMS;
  final bool isBlocked;

  User({
    required this.login,
    required this.differenceKMS,
    required this.isBlocked,
  });

  User copyWith({String? login, int? differenceKMS, bool? isBlocked}) {
    return User(
      login: login ?? this.login,
      differenceKMS: differenceKMS ?? this.differenceKMS,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
