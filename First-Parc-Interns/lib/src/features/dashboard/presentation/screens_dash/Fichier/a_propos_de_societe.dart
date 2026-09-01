// // import 'package:flutter/material.dart';
// // import 'package:First_Parc_Web/src/core/constants/constants.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/blocage_date_page.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/blocage_difference_kms_page.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/client_page.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/configuration_etats_page.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/notification_page.dart';
// // import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/nouvelle_requete_page.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:First_Parc_Web/src/core/utils/responsive.dart';

// // // Color scheme
// // const Color customPrimaryColor = Color(0xFF1565C0);
// // const Color customSecondaryColor = Color(0xFF1976D2);
// // const Color customAccentColor = Color(0xFF2196F3);
// // const Color customBackgroundColor = Color(0xFFF8F9FA);
// // const Color customSurfaceColor = Color(0xFFFFFFFF);
// // const Color customTextColor = Color(0xFF212121);
// // const Color customSubtextColor = Color(0xFF757575);

// // class AboutCompanyScreen extends StatelessWidget {
// //   const AboutCompanyScreen({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return DefaultTabController(
// //       length: 6,
// //       child: Scaffold(
// //         backgroundColor: customBackgroundColor,
// //         body: SafeArea(
// //           child: Builder(
// //             builder: (context) {
// //               if (Responsive.isMobile(context)) {
// //                 return _buildMobileLayout(context);
// //               } else if (Responsive.isTablet(context)) {
// //                 return _buildTabletLayout(context);
// //               } else {
// //                 return _buildDesktopLayout(context);
// //               }
// //             },
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ==================== MOBILE LAYOUT (< 620px) ====================
// //   Widget _buildMobileLayout(BuildContext context) {
// //     return Column(
// //       children: [
// //         // Just the TabBar without any additional elements
// //         Container(
// //           color: customBackgroundColor,
// //           child: TabBar(
// //             isScrollable: true,
// //             labelColor: customPrimaryColor,
// //             unselectedLabelColor: Colors.grey[600],
// //             indicatorColor: customSecondaryColor,
// //             indicatorWeight: 3,
// //             labelStyle: GoogleFonts.poppins(
// //               fontWeight: FontWeight.bold,
// //               fontSize: 13,
// //             ),
// //             unselectedLabelStyle: GoogleFonts.poppins(
// //               fontWeight: FontWeight.w500,
// //               fontSize: 12,
// //             ),
// //             tabs: const [
// //               Tab(text: 'Client'),
// //               Tab(text: 'Configuration'),
// //               Tab(text: 'Blocage KMS'),
// //               Tab(text: 'Blocage date'),
// //               Tab(text: 'Notification'),
// //               Tab(text: 'Nouvelle requête'),
// //             ],
// //           ),
// //         ),
// //         // Tab content
// //         Expanded(
// //           child: TabBarView(
// //             children: [
// //               ClientPage(),
// //               ConfigurationEtatsPage(),
// //               BlocageDifferenceKMSPage(),
// //               BlocageDatePage(),
// //               NotificationPage(),
// //               NouvelleRequetePage(),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ==================== TABLET LAYOUT (620px - 992px) ====================
// //   Widget _buildTabletLayout(BuildContext context) {
// //     return Column(
// //       children: [
// //         // Tablet Header
// //         Container(
// //           color: customSurfaceColor,
// //           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
// //           child: Column(
// //             children: [
// //               // Logo and Title Row
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Row(
// //                     children: [
// //                       Image.asset(
// //                         'assets/images/logo_FirstParc-bg.png',
// //                         height: 55,
// //                         width: 55,
// //                       ),
// //                       const SizedBox(width: 16),
// //                       Text(
// //                         'À propos de votre société',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 20,
// //                           fontWeight: FontWeight.bold,
// //                           color: customPrimaryColor,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   Image.asset(
// //                     'assets/images/logo_simsoft.png',
// //                     height: 55,
// //                     width: 55,
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 20),
// //               // Tabs Container
// //               Container(
// //                 decoration: BoxDecoration(
// //                   color: customSurfaceColor,
// //                   borderRadius: BorderRadius.circular(10),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.black.withOpacity(0.08),
// //                       blurRadius: 6,
// //                       offset: const Offset(0, 2),
// //                     ),
// //                   ],
// //                 ),
// //                 child: TabBar(
// //                   isScrollable: true,
// //                   labelColor: customPrimaryColor,
// //                   unselectedLabelColor: customSubtextColor,
// //                   indicatorColor: customSecondaryColor,
// //                   indicatorWeight: 3,
// //                   indicatorSize: TabBarIndicatorSize.tab,
// //                   labelStyle: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14,
// //                   ),
// //                   unselectedLabelStyle: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.w500,
// //                     fontSize: 13,
// //                   ),
// //                   tabs: const [
// //                     Tab(text: 'Client'),
// //                     Tab(text: 'Configuration états'),
// //                     Tab(text: 'Blocage KMS'),
// //                     Tab(text: 'Blocage date'),
// //                     Tab(text: 'Notification'),
// //                     Tab(text: 'Nouvelle requête'),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //         // Tablet Content Area
// //         Expanded(
// //           child: Container(
// //             margin: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: customSurfaceColor,
// //               borderRadius: BorderRadius.circular(12),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.06),
// //                   blurRadius: 8,
// //                   offset: const Offset(0, 3),
// //                 ),
// //               ],
// //             ),
// //             child: TabBarView(
// //               children: [
// //                 ClientPage(),
// //                 ConfigurationEtatsPage(),
// //                 BlocageDifferenceKMSPage(),
// //                 BlocageDatePage(),
// //                 NotificationPage(),
// //                 NouvelleRequetePage(),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ==================== DESKTOP LAYOUT (> 992px) ====================
// //   Widget _buildDesktopLayout(BuildContext context) {
// //     return Column(
// //       children: [
// //         // Desktop Header with integrated tabs
// //         Container(
// //           color: customSurfaceColor,
// //           padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
// //           child: Column(
// //             children: [
// //               // Top row with logos and title
// //               Row(
// //                 children: [
// //                   Image.asset(
// //                     'assets/images/logo_FirstParc-bg.png',
// //                     height: 70,
// //                     width: 70,
// //                   ),
// //                   const SizedBox(width: 20),
// //                   Expanded(
// //                     child: Text(
// //                       'À propos de votre société',
// //                       style: GoogleFonts.poppins(
// //                         fontSize: 24,
// //                         fontWeight: FontWeight.bold,
// //                         color: customPrimaryColor,
// //                       ),
// //                     ),
// //                   ),
// //                   Image.asset(
// //                     'assets/images/logo_simsoft.png',
// //                     height: 70,
// //                     width: 70,
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 20),
// //               // Tabs placed below the header
// //               Container(
// //                 decoration: BoxDecoration(
// //                   color: customSurfaceColor,
// //                   borderRadius: BorderRadius.circular(12),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.black.withOpacity(0.1),
// //                       blurRadius: 8,
// //                       offset: const Offset(0, 2),
// //                     ),
// //                   ],
// //                 ),
// //                 child: TabBar(
// //                   isScrollable: true,
// //                   labelColor: customPrimaryColor,
// //                   unselectedLabelColor: customSubtextColor,
// //                   indicatorColor: customSecondaryColor,
// //                   indicatorWeight: 3,
// //                   indicatorSize: TabBarIndicatorSize.tab,
// //                   labelStyle: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 15,
// //                   ),
// //                   unselectedLabelStyle: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.w500,
// //                   ),
// //                   tabs: const [
// //                     Tab(text: 'Client'),
// //                     Tab(text: 'Configuration des états'),
// //                     Tab(text: 'Blocage différence KMS'),
// //                     Tab(text: 'Blocage date'),
// //                     Tab(text: 'Notification'),
// //                     Tab(text: 'Nouvelle requête'),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //         // Tab content area
// //         Expanded(
// //           child: Container(
// //             margin: const EdgeInsets.all(20),
// //             decoration: BoxDecoration(
// //               color: customSurfaceColor,
// //               borderRadius: BorderRadius.circular(12),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.05),
// //                   blurRadius: 6,
// //                   offset: const Offset(0, 2),
// //                 ),
// //               ],
// //             ),
// //             child: TabBarView(
// //               children: [
// //                 ClientPage(),
// //                 ConfigurationEtatsPage(),
// //                 BlocageDifferenceKMSPage(),
// //                 BlocageDatePage(),
// //                 NotificationPage(),
// //                 NouvelleRequetePage(),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/blocage_date_page.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/blocage_difference_kms_page.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/client_page.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/configuration_etats_page.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/notification_page.dart';
// import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/nouvelle_requete_page.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:First_Parc_Web/src/core/utils/responsive.dart';

// // Color scheme
// const Color customPrimaryColor = Color(0xFF1565C0);
// const Color customSecondaryColor = Color(0xFF1976D2);
// const Color customAccentColor = Color(0xFF2196F3);
// const Color customBackgroundColor = Color(0xFFF8F9FA);
// const Color customSurfaceColor = Color(0xFFFFFFFF);
// const Color customTextColor = Color(0xFF212121);
// const Color customSubtextColor = Color(0xFF757575);

// class AboutCompanyScreen extends StatelessWidget {
//   const AboutCompanyScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 6,
//       child: Scaffold(
//         backgroundColor: customBackgroundColor,
//         body: SafeArea(
//           child: Builder(
//             builder: (context) {
//               if (Responsive.isMobile(context)) {
//                 return _buildMobileLayout(context);
//               } else if (Responsive.isTablet(context)) {
//                 return _buildTabletLayout(context);
//               } else {
//                 return _buildDesktopLayout(context);
//               }
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   // ==================== MOBILE LAYOUT (< 620px) ====================
//   Widget _buildMobileLayout(BuildContext context) {
//     return Column(
//       children: [
//         // Just the TabBar without any additional elements
//         Container(
//           color: customBackgroundColor,
//           child: SizedBox(
//             height: 50, // Uniform tab height
//             child: TabBar(
//               isScrollable: true,
//               labelColor: customPrimaryColor,
//               unselectedLabelColor: Colors.grey[600],
//               indicator: BoxDecoration(
//                 border: Border(
//                   top: BorderSide(color: customSecondaryColor, width: 3),
//                 ),
//               ),
//               indicatorWeight: 3,
//               labelStyle: GoogleFonts.poppins(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 13,
//               ),
//               unselectedLabelStyle: GoogleFonts.poppins(
//                 fontWeight: FontWeight.w500,
//                 fontSize: 12,
//               ),
//               tabs: [
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Client'),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                         ), // Increased padding
//                         child: VerticalDivider(
//                           width: 24, // Wider divider
//                           thickness: 3, // Thicker divider
//                           color: customSecondaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Configuration'),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: VerticalDivider(
//                           width: 24,
//                           thickness: 3,
//                           color: customSecondaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Blocage KMS'),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: VerticalDivider(
//                           width: 24,
//                           thickness: 3,
//                           color: customSecondaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Blocage date'),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: VerticalDivider(
//                           width: 24,
//                           thickness: 3,
//                           color: customSecondaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Notification'),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: VerticalDivider(
//                           width: 24,
//                           thickness: 3,
//                           color: customSecondaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Tab(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text('Nouvelle requête'), // No divider for the last tab
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         // Tab content
//         Expanded(
//           child: TabBarView(
//             children: [
//               ClientPage(),
//               ConfigurationEtatsPage(),
//               BlocageDifferenceKMSPage(),
//               BlocageDatePage(),
//               NotificationPage(),
//               NouvelleRequetePage(),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   // ==================== TABLET LAYOUT (620px - 992px) ====================
//   Widget _buildTabletLayout(BuildContext context) {
//     return Column(
//       children: [
//         // Tablet Header
//         Container(
//           color: customSurfaceColor,
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//           child: Column(
//             children: [
//               // Logo and Title Row
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       Image.asset(
//                         'assets/images/logo_FirstParc-bg.png',
//                         height: 55,
//                         width: 55,
//                       ),
//                       const SizedBox(width: 16),
//                       Text(
//                         'À propos de votre société',
//                         style: GoogleFonts.poppins(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: customPrimaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   Image.asset(
//                     'assets/images/logo_simsoft.png',
//                     height: 55,
//                     width: 55,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               // Tabs Container
//               Container(
//                 decoration: BoxDecoration(
//                   color: customSurfaceColor,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.08),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: SizedBox(
//                   height: 50, // Uniform tab height
//                   child: TabBar(
//                     isScrollable: true,
//                     labelColor: customPrimaryColor,
//                     unselectedLabelColor: customSubtextColor,
//                     indicator: BoxDecoration(
//                       border: Border(
//                         top: BorderSide(color: customSecondaryColor, width: 3),
//                       ),
//                     ),
//                     indicatorWeight: 3,
//                     indicatorSize: TabBarIndicatorSize.tab,
//                     labelStyle: GoogleFonts.poppins(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                     unselectedLabelStyle: GoogleFonts.poppins(
//                       fontWeight: FontWeight.w500,
//                       fontSize: 13,
//                     ),
//                     tabs: [
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Client'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Configuration états'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Blocage KMS'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Blocage date'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Notification'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text(
//                               'Nouvelle requête',
//                             ), // No divider for the last tab
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         // Tablet Content Area
//         Expanded(
//           child: Container(
//             margin: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: customSurfaceColor,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.06),
//                   blurRadius: 8,
//                   offset: const Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: TabBarView(
//               children: [
//                 ClientPage(),
//                 ConfigurationEtatsPage(),
//                 BlocageDifferenceKMSPage(),
//                 BlocageDatePage(),
//                 NotificationPage(),
//                 NouvelleRequetePage(),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ==================== DESKTOP LAYOUT (> 992px) ====================
//   Widget _buildDesktopLayout(BuildContext context) {
//     return Column(
//       children: [
//         // Desktop Header with integrated tabs
//         Container(
//           color: customSurfaceColor,
//           padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//           child: Column(
//             children: [
//               // Top row with logos and title
//               Row(
//                 children: [
//                   Image.asset(
//                     'assets/images/logo_FirstParc-bg.png',
//                     height: 70,
//                     width: 70,
//                   ),
//                   const SizedBox(width: 20),
//                   Expanded(
//                     child: Text(
//                       'À propos de votre société',
//                       style: GoogleFonts.poppins(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: customPrimaryColor,
//                       ),
//                     ),
//                   ),
//                   Image.asset(
//                     'assets/images/logo_simsoft.png',
//                     height: 70,
//                     width: 70,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               // Tabs placed below the header
//               Container(
//                 decoration: BoxDecoration(
//                   color: customSurfaceColor,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: SizedBox(
//                   height: 50, // Uniform tab height
//                   child: TabBar(
//                     isScrollable: true,
//                     labelColor: customPrimaryColor,
//                     unselectedLabelColor: customSubtextColor,
//                     indicator: BoxDecoration(
//                       border: Border(
//                         top: BorderSide(color: customSecondaryColor, width: 3),
//                       ),
//                     ),
//                     indicatorWeight: 3,
//                     indicatorSize: TabBarIndicatorSize.tab,
//                     labelStyle: GoogleFonts.poppins(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 15,
//                     ),
//                     unselectedLabelStyle: GoogleFonts.poppins(
//                       fontWeight: FontWeight.w500,
//                     ),
//                     tabs: [
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Client'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Configuration des états'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Blocage différence KMS'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Blocage date'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text('Notification'),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               child: VerticalDivider(
//                                 width: 24,
//                                 thickness: 3,
//                                 color: customSecondaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Tab(
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text(
//                               'Nouvelle requête',
//                             ), // No divider for the last tab
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         // Tab content area
//         Expanded(
//           child: Container(
//             margin: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: customSurfaceColor,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 6,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: TabBarView(
//               children: [
//                 ClientPage(),
//                 ConfigurationEtatsPage(),
//                 BlocageDifferenceKMSPage(),
//                 BlocageDatePage(),
//                 NotificationPage(),
//                 NouvelleRequetePage(),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/blocage_date_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/blocage_difference_kms_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/client_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/configuration_etats_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/notification_page.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/nouvelle_requete_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:First_Parc_Web/src/core/utils/responsive.dart';

// Color scheme
const Color customPrimaryColor = Color(0xFF1565C0);
const Color customSecondaryColor = Color(0xFF1976D2);
const Color customAccentColor = Color(0xFF2196F3);
const Color customBackgroundColor = Color(0xFFF8F9FA);
const Color customSurfaceColor = Color(0xFFFFFFFF);
const Color customTextColor = Color(0xFF212121);
const Color customSubtextColor = Color(0xFF757575);

class AboutCompanyScreen extends StatelessWidget {
  const AboutCompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: customBackgroundColor,
        body: SafeArea(
          child: Builder(
            builder: (context) {
              if (Responsive.isMobile(context)) {
                return _buildMobileLayout(context);
              } else if (Responsive.isTablet(context)) {
                return _buildTabletLayout(context);
              } else {
                return _buildDesktopLayout(context);
              }
            },
          ),
        ),
      ),
    );
  }

  // Custom Tab widget with built-in divider
  Widget _buildTabWithDivider(String text, {bool isLast = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tab(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (!isLast)
          Container(width: 2, height: 30, color: Colors.grey.shade300),
      ],
    );
  }

  // Build tabs list with dividers
  List<Widget> _buildTabsWithDividers(List<String> tabLabels) {
    List<Widget> tabs = [];
    for (int i = 0; i < tabLabels.length; i++) {
      tabs.add(
        _buildTabWithDivider(tabLabels[i], isLast: i == tabLabels.length - 1),
      );
    }
    return tabs;
  }

  // ==================== MOBILE LAYOUT (< 620px) ====================
  Widget _buildMobileLayout(BuildContext context) {
    final List<String> mobileTabLabels = [
      'Client',
      'Configuration',
      'Blocage KMS',
      'Blocage date',
      'Notification',
      'Nouvelle requête',
    ];

    return Column(
      children: [
        Container(
          color: customBackgroundColor,
          child: SizedBox(
            height: 48,
            child: TabBar(
              isScrollable: true,
              labelColor: customPrimaryColor,
              unselectedLabelColor: Colors.grey[600],
              indicator: BoxDecoration(
                border: Border(
                  top: BorderSide(color: customSecondaryColor, width: 2.5),
                ),
              ),
              labelStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              tabs: _buildTabsWithDividers(mobileTabLabels),
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            children: [
              ClientPage(),
              ConfigurationEtatsPage(),
              BlocageDifferenceKMSPage(),
              BlocageDatePage(),
              NotificationPage(),
              NouvelleRequetePage(),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== TABLET LAYOUT (620px - 992px) ====================
  Widget _buildTabletLayout(BuildContext context) {
    final List<String> tabletTabLabels = [
      'Client',
      'Configuration états',
      'Blocage KMS',
      'Blocage date',
      'Notification',
      'Nouvelle requête',
    ];

    return Column(
      children: [
        Container(
          color: customSurfaceColor,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo_FirstParc-bg.png',
                        height: 55,
                        width: 55,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'À propos de votre société',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: customPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                  Image.asset(
                    'assets/images/logo_simsoft.png',
                    height: 55,
                    width: 55,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: customSurfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 48,
                  child: TabBar(
                    isScrollable: true,
                    labelColor: customPrimaryColor,
                    unselectedLabelColor: customSubtextColor,
                    indicator: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: customSecondaryColor,
                          width: 2.5,
                        ),
                      ),
                    ),
                    labelStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    unselectedLabelStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                    tabs: _buildTabsWithDividers(tabletTabLabels),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: customSurfaceColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TabBarView(
              children: [
                ClientPage(),
                ConfigurationEtatsPage(),
                BlocageDifferenceKMSPage(),
                BlocageDatePage(),
                NotificationPage(),
                NouvelleRequetePage(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==================== DESKTOP LAYOUT (> 992px) ====================
  Widget _buildDesktopLayout(BuildContext context) {
    final List<String> desktopTabLabels = [
      'Client',
      'Configuration des états',
      'Blocage différence KMS',
      'Blocage date',
      'Notification',
      'Nouvelle requête',
    ];

    return Column(
      children: [
        Container(
          color: customSurfaceColor,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo_FirstParc-bg.png',
                    height: 70,
                    width: 70,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      'À propos de votre société',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: customPrimaryColor,
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/images/logo_simsoft.png',
                    height: 70,
                    width: 70,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: customSurfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 48,
                  child: TabBar(
                    isScrollable: true,
                    labelColor: customPrimaryColor,
                    unselectedLabelColor: customSubtextColor,
                    indicator: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: customSecondaryColor,
                          width: 2.5,
                        ),
                      ),
                    ),
                    labelStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    unselectedLabelStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: _buildTabsWithDividers(desktopTabLabels),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: customSurfaceColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBarView(
              children: [
                ClientPage(),
                ConfigurationEtatsPage(),
                BlocageDifferenceKMSPage(),
                BlocageDatePage(),
                NotificationPage(),
                NouvelleRequetePage(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
