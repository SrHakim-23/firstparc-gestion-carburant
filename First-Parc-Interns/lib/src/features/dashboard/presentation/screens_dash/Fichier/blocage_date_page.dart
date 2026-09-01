// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class BlocageDatePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Blocage date',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Configurer les blocages basés sur les dates.',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               color: Colors.black54,
//             ),
//           ),
//           const SizedBox(height: 20),
//           TextField(
//             decoration: InputDecoration(
//               labelText: 'Date limite',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               suffixIcon: const Icon(Icons.calendar_today),
//             ),
//             onTap: () async {
//               // Add date picker logic here
//             },
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
//             onPressed: () {
//               // Add save date blockage logic here
//             },
//             child: Text(
//               'Sauvegarder',
//               style: GoogleFonts.poppins(color: whiteColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/utils/responsive.dart';
import 'package:google_fonts/google_fonts.dart';

class BlocageDatePage extends StatefulWidget {
  @override
  _BlocageDatePageState createState() => _BlocageDatePageState();
}

class _BlocageDatePageState extends State<BlocageDatePage> {
  List<UserDate> users = [
    UserDate(login: 'Admin', dateReparation: false, dateCarburant: false),
    UserDate(login: 'DGA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'SAIDA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'OMAR', dateReparation: false, dateCarburant: false),
    UserDate(login: 'NADIA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'ISMAIL', dateReparation: false, dateCarburant: false),
    UserDate(login: 'ZAHRA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'FERIEL', dateReparation: false, dateCarburant: false),
    UserDate(login: 'OUMAIMA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'MAHER', dateReparation: false, dateCarburant: false),
    UserDate(login: 'WALID', dateReparation: false, dateCarburant: false),
    UserDate(login: 'THOURAYA', dateReparation: false, dateCarburant: false),
    UserDate(login: 'HICHEM', dateReparation: false, dateCarburant: false),
  ];

  // Scroll controllers for synchronizing header and body scrolling
  final ScrollController _headerScrollController = ScrollController();
  final ScrollController _bodyScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Synchronize header and body scrolling
    _headerScrollController.addListener(() {
      if (_bodyScrollController.hasClients &&
          _bodyScrollController.offset != _headerScrollController.offset) {
        _bodyScrollController.jumpTo(_headerScrollController.offset);
      }
    });
    _bodyScrollController.addListener(() {
      if (_headerScrollController.hasClients &&
          _headerScrollController.offset != _bodyScrollController.offset) {
        _headerScrollController.jumpTo(_bodyScrollController.offset);
      }
    });
  }

  @override
  void dispose() {
    _headerScrollController.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  void _handleValidation() {
    for (var user in users) {
      print(
        '${user.login}: Rép=${user.dateReparation}, Carb=${user.dateCarburant}',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Modifications enregistrées avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Common Header
  Widget _buildHeader({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.black54),
        ),
      ],
    );
  }

  // Validation Button
  Widget _buildValidateButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: _handleValidation,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1976D2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: const Icon(Icons.check_circle_outline, size: 20),
        label: Text(
          "Valider",
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // Mobile Table
  Widget _buildMobileTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _headerScrollController,
              physics: const ClampingScrollPhysics(),
              child: Row(
                children: [
                  _buildMobileHeaderCell('Login', 110),
                  _buildMobileHeaderCell('Date Rép.', 100),
                  _buildMobileHeaderCell('Nbr jour OR', 100),
                  _buildMobileHeaderCell('Date Carb.', 100),
                  _buildMobileHeaderCell('Nbr jour OC', 100),
                ],
              ),
            ),
          ),

          // Scrollable body
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: _bodyScrollController,
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width:
                      510, // Sum of column widths: 110 + 100 + 100 + 100 + 100
                  child: ListView.builder(
                    physics: const ClampingScrollPhysics(),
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
                            _buildMobileDataCell(user.login, 110),
                            _buildMobileCheckboxCell(user.dateReparation, (v) {
                              setState(() {
                                users[index] = user.copyWith(
                                  dateReparation: v ?? false,
                                );
                              });
                            }, 100),
                            _buildMobileDataCell('', 100),
                            _buildMobileCheckboxCell(user.dateCarburant, (v) {
                              setState(() {
                                users[index] = user.copyWith(
                                  dateCarburant: v ?? false,
                                );
                              });
                            }, 100),
                            _buildMobileDataCell('', 100),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            alignment: Alignment.centerRight,
            child: Text(
              'Total utilisateurs: ${users.length}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHeaderCell(String text, double width) => Container(
    width: width,
    padding: const EdgeInsets.all(10.0),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    ),
  );

  Widget _buildMobileDataCell(String text, double width) => Container(
    width: width,
    padding: const EdgeInsets.all(10.0),
    child: Text(
      text,
      style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
    ),
  );

  Widget _buildMobileCheckboxCell(
    bool value,
    Function(bool?) onChanged,
    double width,
  ) => Container(
    width: width,
    alignment: Alignment.center,
    child: Checkbox(
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF1976D2),
    ),
  );

  // Tablet Layout
  Widget _buildTabletLayout() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            title: 'Blocage date',
            subtitle: 'Configurer les blocages basés sur les dates.',
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildTabletHeader(),
                  Expanded(child: _buildTabletBody()),
                  _buildFooter(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildValidateButton(),
        ],
      ),
    );
  }

  Widget _buildTabletHeader() => Container(
    color: Colors.grey[100],
    child: Row(
      children: [
        _buildFlexHeader('Login', 2),
        _buildFlexHeader('Date Rép.', 1),
        _buildFlexHeader('Nbr jour OR', 1),
        _buildFlexHeader('Date Carb.', 1),
        _buildFlexHeader('Nbr jour OC', 1),
      ],
    ),
  );

  Widget _buildTabletBody() => ListView.builder(
    itemCount: users.length,
    itemBuilder: (context, index) {
      final user = users[index];
      return Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
        ),
        child: Row(
          children: [
            _buildFlexCell(user.login, 2),
            _buildFlexCheckbox(user.dateReparation, (v) {
              setState(
                () => users[index] = user.copyWith(dateReparation: v ?? false),
              );
            }, 1),
            _buildFlexCell('', 1),
            _buildFlexCheckbox(user.dateCarburant, (v) {
              setState(
                () => users[index] = user.copyWith(dateCarburant: v ?? false),
              );
            }, 1),
            _buildFlexCell('', 1),
          ],
        ),
      );
    },
  );

  Widget _buildFlexHeader(String text, int flex) => Expanded(
    flex: flex,
    child: Padding(
      padding: const EdgeInsets.all(10.0),
      child: Text(
        text,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _buildFlexCell(String text, int flex) => Expanded(
    flex: flex,
    child: Padding(
      padding: const EdgeInsets.all(10.0),
      child: Text(text, style: GoogleFonts.poppins()),
    ),
  );

  Widget _buildFlexCheckbox(bool value, Function(bool?) onChanged, int flex) =>
      Expanded(
        flex: flex,
        child: Center(
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF1976D2),
          ),
        ),
      );

  Widget _buildFooter() => Container(
    padding: const EdgeInsets.all(12.0),
    color: Colors.grey[50],
    alignment: Alignment.centerRight,
    child: Text(
      'Total utilisateurs: ${users.length}',
      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
    ),
  );

  // Desktop Layout
  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildHeader(
          //   title: 'Blocage date',
          //   subtitle: 'Configurer les blocages basés sur les dates.',
          // ),
          // const SizedBox(height: 24),
          Expanded(child: _buildTabletLayout()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Responsive(
        mobile: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                _buildHeader(
                  title: 'Blocage date',
                  subtitle: 'Configurer les blocages basés sur les dates.',
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildMobileTable()),
                const SizedBox(height: 16),
                _buildValidateButton(),
              ],
            ),
          ),
        ),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }
}

class UserDate {
  final String login;
  final bool dateReparation;
  final bool dateCarburant;

  UserDate({
    required this.login,
    required this.dateReparation,
    required this.dateCarburant,
  });

  UserDate copyWith({
    String? login,
    bool? dateReparation,
    bool? dateCarburant,
  }) {
    return UserDate(
      login: login ?? this.login,
      dateReparation: dateReparation ?? this.dateReparation,
      dateCarburant: dateCarburant ?? this.dateCarburant,
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:First_Parc_Web/src/core/utils/responsive.dart';
// import 'package:google_fonts/google_fonts.dart';

// class BlocageDatePage extends StatefulWidget {
//   @override
//   _BlocageDatePageState createState() => _BlocageDatePageState();
// }

// class _BlocageDatePageState extends State<BlocageDatePage> {
//   List<UserDate> users = [
//     UserDate(login: 'Admin', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'DGA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'SAIDA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'OMAR', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'NADIA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'ISMAIL', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'ZAHRA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'FERIEL', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'OUMAIMA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'MAHER', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'WALID', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'THOURAYA', dateReparation: false, dateCarburant: false),
//     UserDate(login: 'HICHEM', dateReparation: false, dateCarburant: false),
//   ];

//   void _handleValidation() {
//     print('Validation pressed');
//     for (var user in users) {
//       print(
//         '${user.login}: Date Réparation - ${user.dateReparation}, Date Carburant - ${user.dateCarburant}',
//       );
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

//   // Mobile Layout
//   Widget _buildMobileLayout() {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12.0),
//           child: Column(
//             children: [
//               // Header
//               _buildHeader(
//                 title: 'Blocage date',
//                 subtitle: 'Configurer les blocages basés sur les dates.',
//                 isMobile: true,
//               ),
              
//               const SizedBox(height: 16),
              
//               // Table Section - FIXED: Use flexible column widths
//               Expanded(
//                 child: _buildResponsiveTable(
//                   context: context,
//                   isMobile: true,
//                 ),
//               ),
              
//               const SizedBox(height: 16),
              
//               // Button
//               _buildValidateButton(isMobile: true),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Tablet Layout
//   Widget _buildTabletLayout() {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             children: [
//               // Header
//               _buildHeader(
//                 title: 'Blocage date',
//                 subtitle: 'Configurer les blocages basés sur les dates.',
//                 isMobile: false,
//               ),
              
//               const SizedBox(height: 20),
              
//               // Table Section
//               Expanded(
//                 child: _buildResponsiveTable(
//                   context: context,
//                   isMobile: false,
//                   isTablet: true,
//                 ),
//               ),
              
//               const SizedBox(height: 20),
              
//               // Button
//               _buildValidateButton(isMobile: false),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Desktop Layout
//   Widget _buildDesktopLayout() {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             children: [
//               // Header
//               _buildHeader(
//                 title: 'Blocage date',
//                 subtitle: 'Configurer les blocages basés sur les dates.',
//                 isMobile: false,
//               ),
              
//               const SizedBox(height: 24),
              
//               // Table Section
//               Expanded(
//                 child: _buildResponsiveTable(
//                   context: context,
//                   isMobile: false,
//                   isDesktop: true,
//                 ),
//               ),
              
//               const SizedBox(height: 24),
              
//               // Button
//               _buildValidateButton(isMobile: false),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Reusable Header Widget
//   Widget _buildHeader({required String title, required String subtitle, required bool isMobile}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: GoogleFonts.poppins(
//             fontSize: isMobile ? 20 : 24,
//             fontWeight: FontWeight.w600,
//             color: Colors.black87,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           subtitle,
//           style: GoogleFonts.poppins(
//             fontSize: isMobile ? 14 : 16,
//             color: Colors.black54,
//           ),
//         ),
//       ],
//     );
//   }

//   // Reusable Responsive Table Widget - FIXED: Dynamic column widths
//   Widget _buildResponsiveTable({
//     required BuildContext context,
//     bool isMobile = false,
//     bool isTablet = false,
//     bool isDesktop = false,
//   }) {
//     final screenWidth = MediaQuery.of(context).size.width;
    
//     // Calculate dynamic column widths based on screen size
//     double loginWidth, checkboxWidth, emptyWidth;
    
//     if (isMobile) {
//       // For mobile, use percentage of screen width
//       loginWidth = screenWidth * 0.25;
//       checkboxWidth = screenWidth * 0.15;
//       emptyWidth = screenWidth * 0.15;
//     } else if (isTablet) {
//       loginWidth = 120;
//       checkboxWidth = 100;
//       emptyWidth = 100;
//     } else {
//       // Desktop
//       loginWidth = 150;
//       checkboxWidth = 120;
//       emptyWidth = 120;
//     }
    
//     // Calculate total table width
//     final totalTableWidth = loginWidth + (checkboxWidth * 2) + (emptyWidth * 2);
    
//     Widget tableContent = Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey.shade300),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         children: [
//           // Table Header
//           Container(
//             width: isMobile ? totalTableWidth : double.infinity,
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(8),
//                 topRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               children: [
//                 _buildHeaderCell('Login', loginWidth, isMobile),
//                 _buildHeaderCell('Date Rép.', checkboxWidth, isMobile),
//                 _buildHeaderCell('Nbr jour OR', emptyWidth, isMobile),
//                 _buildHeaderCell('Date Carb.', checkboxWidth, isMobile),
//                 _buildHeaderCell('Nbr jour OC', emptyWidth, isMobile),
//               ],
//             ),
//           ),

//           // Table Body - FIXED: Properly constrained ListView
//           Expanded(
//             child: Container(
//               width: isMobile ? totalTableWidth : double.infinity,
//               child: ListView.builder(
//                 itemCount: users.length,
//                 itemBuilder: (context, index) {
//                   final user = users[index];
//                   return Container(
//                     decoration: BoxDecoration(
//                       border: Border(
//                         bottom: BorderSide(color: Colors.grey[300]!),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         // Login
//                         _buildDataCell(user.login, loginWidth, isMobile),
//                         // Date Réparation Checkbox
//                         _buildCheckboxCell(
//                           user.dateReparation,
//                           (value) {
//                             setState(() {
//                               users[index] = user.copyWith(
//                                 dateReparation: value ?? false,
//                               );
//                             });
//                           },
//                           checkboxWidth,
//                           isMobile,
//                         ),
//                         // Nbr de jour OR
//                         _buildDataCell('', emptyWidth, isMobile),
//                         // Date Carburant Checkbox
//                         _buildCheckboxCell(
//                           user.dateCarburant,
//                           (value) {
//                             setState(() {
//                               users[index] = user.copyWith(
//                                 dateCarburant: value ?? false,
//                               );
//                             });
//                           },
//                           checkboxWidth,
//                           isMobile,
//                         ),
//                         // Nbr de jour OC
//                         _buildDataCell('', emptyWidth, isMobile),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),

//           // Footer with total count
//           Container(
//             width: isMobile ? totalTableWidth : double.infinity,
//             padding: EdgeInsets.all(isMobile ? 10.0 : 12.0),
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(8),
//                 bottomRight: Radius.circular(8),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   users.length.toString(),
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );

//     // For mobile, wrap in horizontal scroll only if needed
//     if (isMobile && totalTableWidth > screenWidth) {
//       return SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: tableContent,
//       );
//     }

//     return tableContent;
//   }

//   // Helper method for header cells
//   Widget _buildHeaderCell(String text, double width, bool isMobile) {
//     return Container(
//       width: width,
//       padding: EdgeInsets.all(isMobile ? 8.0 : 12.0),
//       child: Text(
//         text,
//         style: GoogleFonts.poppins(
//           fontSize: isMobile ? 11 : 12,
//           fontWeight: FontWeight.w600,
//           color: Colors.black87,
//         ),
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }

//   // Helper method for data cells
//   Widget _buildDataCell(String text, double width, bool isMobile) {
//     return Container(
//       width: width,
//       padding: EdgeInsets.all(isMobile ? 8.0 : 12.0),
//       child: Text(
//         text,
//         style: GoogleFonts.poppins(
//           fontSize: isMobile ? 11 : 12,
//           color: Colors.black87,
//         ),
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }

//   // Helper method for checkbox cells
//   Widget _buildCheckboxCell(
//     bool value,
//     Function(bool?) onChanged,
//     double width,
//     bool isMobile,
//   ) {
//     return Container(
//       width: width,
//       padding: EdgeInsets.all(isMobile ? 8.0 : 12.0),
//       child: Checkbox(
//         value: value,
//         onChanged: onChanged,
//         activeColor: const Color(0xFF1976D2),
//       ),
//     );
//   }

//   // Reusable Validate Button Widget
//   Widget _buildValidateButton({required bool isMobile}) {
//     if (isMobile) {
//       return SizedBox(
//         width: double.infinity,
//         child: ElevatedButton.icon(
//           onPressed: _handleValidation,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF1976D2),
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           icon: const Icon(Icons.check_circle_outline, size: 20),
//           label: Text(
//             "Valider",
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       );
//     } else {
//       return Align(
//         alignment: Alignment.centerRight,
//         child: ElevatedButton.icon(
//           onPressed: _handleValidation,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF1976D2),
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(
//               horizontal: 32,
//               vertical: 16,
//             ),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(6),
//             ),
//           ),
//           icon: const Icon(Icons.check_circle_outline, size: 20),
//           label: Text(
//             "Valider",
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       );
//     }
//   }
// }

// class UserDate {
//   final String login;
//   final bool dateReparation;
//   final bool dateCarburant;

//   UserDate({
//     required this.login,
//     required this.dateReparation,
//     required this.dateCarburant,
//   });

//   UserDate copyWith({
//     String? login,
//     bool? dateReparation,
//     bool? dateCarburant,
//   }) {
//     return UserDate(
//       login: login ?? this.login,
//       dateReparation: dateReparation ?? this.dateReparation,
//       dateCarburant: dateCarburant ?? this.dateCarburant,
//     );
//   }
// }
