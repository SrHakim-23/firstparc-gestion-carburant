// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class NotificationPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Notification',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Gérer les notifications pour les utilisateurs.',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               color: Colors.black54,
//             ),
//           ),
//           const SizedBox(height: 20),
//           ListTile(
//             leading: const Icon(Icons.notifications, color: primaryColor),
//             title: Text(
//               'Nouvelle mise à jour',
//               style: GoogleFonts.poppins(),
//             ),
//             subtitle: Text(
//               '11:01 AM, 06/10/2025',
//               style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
//             ),
//           ),
//           const SizedBox(height: 10),
//           SwitchListTile(
//             title: Text(
//               'Activer les notifications',
//               style: GoogleFonts.poppins(),
//             ),
//             value: true,
//             onChanged: (value) {
//               // Add toggle notification logic here
//             },
//             activeColor: primaryColor,
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class NotificationPage extends StatefulWidget {
//   @override
//   _NotificationPageState createState() => _NotificationPageState();
// }

// class _NotificationPageState extends State<NotificationPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   // Define all the tabs
//   final List<String> _tabs = [
//     'Demande d\'intervention',
//     'Entretien préventif',
//     'Visite préventif',
//     'Assurance',
//     'Document administratif',
//     'Taxe vignette',
//     'Formation',
//   ];

//   // Store separate user lists for each tab
//   late Map<String, List<NotificationUser>> _usersByTab;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: _tabs.length, vsync: this);

//     // Initialize data for each tab
//     _initializeData();
//   }

//   void _initializeData() {
//     _usersByTab = {};
//     for (var tab in _tabs) {
//       _usersByTab[tab] = [
//         NotificationUser(login: '*', envoi: false),
//         NotificationUser(login: 'Admin', envoi: false),
//         NotificationUser(login: 'DGA', envoi: false),
//         NotificationUser(login: 'SAIDA', envoi: false),
//         NotificationUser(login: 'OMAR', envoi: false),
//         NotificationUser(login: 'NADIA', envoi: false),
//         NotificationUser(login: 'ISMAIL', envoi: false),
//         NotificationUser(login: 'ZAHRA', envoi: false),
//         NotificationUser(login: 'FERIEL', envoi: false),
//         NotificationUser(login: 'OUMAIMA', envoi: false),
//         NotificationUser(login: 'MAHER', envoi: false),
//         NotificationUser(login: 'WALID', envoi: false),
//         NotificationUser(login: 'THOURAYA', envoi: false),
//         NotificationUser(login: 'HICHEM', envoi: false),
//       ];
//     }
//   }

//   void _handleValidation() {
//     final currentTab = _tabs[_tabController.index];
//     final currentUsers = _usersByTab[currentTab]!;

//     print('Validation pressed for $currentTab');
//     for (var user in currentUsers) {
//       print('${user.login}: Envoi - ${user.envoi}');
//     }

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Modifications enregistrées avec succès pour $currentTab',
//         ),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   void _handleSelectAll(bool? value, String tabName) {
//     setState(() {
//       final users = _usersByTab[tabName]!;
//       for (int i = 0; i < users.length; i++) {
//         users[i] = users[i].copyWith(envoi: value ?? false);
//       }
//     });
//   }

//   void _handleUserToggle(int index, bool? value, String tabName) {
//     setState(() {
//       final users = _usersByTab[tabName]!;
//       users[index] = users[index].copyWith(envoi: value ?? false);
//     });
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(12.0), // Reduced from 16
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header
//                 Text(
//                   'Notification',
//                   style: GoogleFonts.poppins(
//                     fontSize: 20, // Reduced from 24
//                     fontWeight: FontWeight.w700,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 6), // Reduced from 8
//                 Text(
//                   'Gérer les notifications pour les utilisateurs.',
//                   style: GoogleFonts.poppins(
//                     fontSize: 14, // Reduced from 16
//                     color: Colors.black54,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//                 const SizedBox(height: 12), // Reduced from 24
//                 // Modern Tab Bar
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10), // Reduced from 12
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 6, // Reduced from 8
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                     border: Border.all(color: Colors.grey[200]!, width: 1),
//                   ),
//                   child: Column(
//                     children: [
//                       // Tab Bar
//                       Container(
//                         height: 40, // Reduced from 48
//                         child: TabBar(
//                           controller: _tabController,
//                           isScrollable: true,
//                           labelColor: Color(0xFF1976D2),
//                           unselectedLabelColor: Colors.black54,
//                           labelStyle: GoogleFonts.poppins(
//                             fontSize: 12, // Reduced from 13
//                             fontWeight: FontWeight.w600,
//                           ),
//                           unselectedLabelStyle: GoogleFonts.poppins(
//                             fontSize: 12, // Reduced from 13
//                             fontWeight: FontWeight.w500,
//                           ),
//                           indicator: UnderlineTabIndicator(
//                             borderSide: BorderSide(
//                               width: 2, // Reduced from 3
//                               color: Color(0xFF1976D2),
//                             ),
//                             insets: EdgeInsets.symmetric(
//                               horizontal: 12,
//                             ), // Reduced from 16
//                           ),
//                           indicatorSize: TabBarIndicatorSize.label,
//                           indicatorWeight: 2, // Reduced from 3
//                           indicatorPadding: EdgeInsets.only(bottom: 2),
//                           labelPadding: EdgeInsets.symmetric(
//                             horizontal: 16,
//                           ), // Reduced from 20
//                           tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
//                         ),
//                       ),

//                       // Divider
//                       Container(
//                         height: 1,
//                         color: Colors.grey[200],
//                         margin: EdgeInsets.symmetric(
//                           horizontal: 6,
//                         ), // Reduced from 8
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 12), // Reduced from 24
//                 // Tab Content with Card Design
//                 Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(10), // Reduced from 12
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 6, // Reduced from 8
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(10), // Reduced from 12
//                     child: SizedBox(
//                       height:
//                           MediaQuery.of(context).size.height *
//                           0.6, // Constrain height
//                       child: TabBarView(
//                         controller: _tabController,
//                         children:
//                             _tabs.map((tabName) {
//                               return _buildTabContent(tabName);
//                             }).toList(),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTabContent(String tabName) {
//     final users = _usersByTab[tabName]!;

//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           // Table Header with improved styling
//           Container(
//             decoration: BoxDecoration(
//               color: Color(0xFFf8f9fa),
//               border: Border(
//                 bottom: BorderSide(color: Colors.grey[200]!, width: 1),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0), // Reduced from 16
//                     child: Text(
//                       'Login',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                         fontSize: 13, // Reduced from 14
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Padding(
//                     padding: const EdgeInsets.all(12.0), // Reduced from 16
//                     child: Text(
//                       'Envoi',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                         fontSize: 13, // Reduced from 14
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table Rows
//           ListView.builder(
//             shrinkWrap: true, // Added to avoid infinite height
//             physics: NeverScrollableScrollPhysics(), // Prevent nested scrolling
//             itemCount: users.length,
//             itemBuilder: (context, index) {
//               final user = users[index];

//               // Special styling for the '*' row
//               final bool isSelectAllRow = user.login == '*';

//               return Container(
//                 decoration: BoxDecoration(
//                   border: Border(
//                     bottom: BorderSide(color: Colors.grey[100]!, width: 1),
//                   ),
//                   color: isSelectAllRow ? Color(0xFFf0f7ff) : Colors.white,
//                 ),
//                 child: Material(
//                   color: Colors.transparent,
//                   child: InkWell(
//                     onTap: () {},
//                     highlightColor: Color(0xFF1976D2).withOpacity(0.1),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: Padding(
//                             padding: const EdgeInsets.all(
//                               12.0,
//                             ), // Reduced from 16
//                             child: Text(
//                               user.login,
//                               style: GoogleFonts.poppins(
//                                 color: Colors.black87,
//                                 fontWeight:
//                                     isSelectAllRow
//                                         ? FontWeight.w600
//                                         : FontWeight.normal,
//                                 fontSize: 13, // Reduced from 14
//                               ),
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           flex: 1,
//                           child: Padding(
//                             padding: const EdgeInsets.all(
//                               12.0,
//                             ), // Reduced from 16
//                             child: Transform.scale(
//                               scale: 1.1, // Reduced from 1.2
//                               child: Checkbox(
//                                 value: user.envoi,
//                                 onChanged:
//                                     isSelectAllRow
//                                         ? (value) =>
//                                             _handleSelectAll(value, tabName)
//                                         : (value) => _handleUserToggle(
//                                           index,
//                                           value,
//                                           tabName,
//                                         ),
//                                 activeColor: Color(0xFF1976D2),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),

//           // Footer with improved styling
//           Container(
//             padding: const EdgeInsets.all(12.0), // Reduced from 16
//             decoration: BoxDecoration(
//               color: Color(0xFFf8f9fa),
//               border: Border(
//                 top: BorderSide(color: Colors.grey[200]!, width: 1),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 3,
//                   ), // Reduced from 12, 4
//                   // alignment: Alignment.centerRight,
//                   child: Text(
//                     'Total Utilisateurs:${users.length}',
//                     style: GoogleFonts.poppins(
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black,
//                       fontSize: 13, // Reduced from 14
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Valider Button with improved styling
//           Padding(
//             padding: const EdgeInsets.all(12.0), // Reduced from 20
//             child: Row(
//               children: [
//                 Spacer(),
//                 ElevatedButton.icon(
//                   onPressed: _handleValidation,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Color(0xFF1976D2),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 20, // Reduced from 24
//                       vertical: 12, // Reduced from 16
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(6), // Reduced from 8
//                     ),
//                     elevation: 2,
//                     shadowColor: Color(0xFF1976D2).withOpacity(0.3),
//                   ),
//                   icon: Icon(
//                     Icons.check_circle_outline,
//                     size: 18,
//                   ), // Reduced from 20
//                   label: Text(
//                     "Valider",
//                     style: GoogleFonts.poppins(
//                       fontSize: 13, // Reduced from 14
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class NotificationUser {
//   final String login;
//   final bool envoi;

//   NotificationUser({required this.login, required this.envoi});

//   NotificationUser copyWith({String? login, bool? envoi}) {
//     return NotificationUser(
//       login: login ?? this.login,
//       envoi: envoi ?? this.envoi,
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationPage extends StatefulWidget {
  @override
  _NotificationPageState createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Define all the tabs
  final List<String> _tabs = [
    'Demande d\'intervention',
    'Entretien préventif',
    'Visite préventif',
    'Assurance',
    'Document administratif',
    'Taxe vignette',
    'Formation',
  ];

  // Store separate user lists for each tab
  late Map<String, List<NotificationUser>> _usersByTab;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);

    // Initialize data for each tab
    _initializeData();
  }

  void _initializeData() {
    _usersByTab = {};
    for (var tab in _tabs) {
      _usersByTab[tab] = [
        NotificationUser(login: '*', envoi: false),
        NotificationUser(login: 'Admin', envoi: false),
        NotificationUser(login: 'DGA', envoi: false),
        NotificationUser(login: 'SAIDA', envoi: false),
        NotificationUser(login: 'OMAR', envoi: false),
        NotificationUser(login: 'NADIA', envoi: false),
        NotificationUser(login: 'ISMAIL', envoi: false),
        NotificationUser(login: 'ZAHRA', envoi: false),
        NotificationUser(login: 'FERIEL', envoi: false),
        NotificationUser(login: 'OUMAIMA', envoi: false),
        NotificationUser(login: 'MAHER', envoi: false),
        NotificationUser(login: 'WALID', envoi: false),
        NotificationUser(login: 'THOURAYA', envoi: false),
        NotificationUser(login: 'HICHEM', envoi: false),
      ];
    }
  }

  void _handleValidation() {
    final currentTab = _tabs[_tabController.index];
    final currentUsers = _usersByTab[currentTab]!;

    print('Validation pressed for $currentTab');
    for (var user in currentUsers) {
      print('${user.login}: Envoi - ${user.envoi}');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Modifications enregistrées avec succès pour $currentTab',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _handleSelectAll(bool? value, String tabName) {
    setState(() {
      final users = _usersByTab[tabName]!;
      for (int i = 0; i < users.length; i++) {
        users[i] = users[i].copyWith(envoi: value ?? false);
      }
    });
  }

  void _handleUserToggle(int index, bool? value, String tabName) {
    setState(() {
      final users = _usersByTab[tabName]!;
      users[index] = users[index].copyWith(envoi: value ?? false);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Notification',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Gérer les notifications pour les utilisateurs.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black54,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 12),
                // Modern Tab Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                    border: Border.all(color: Colors.grey[200]!, width: 1),
                  ),
                  child: Column(
                    children: [
                      // Tab Bar
                      Container(
                        height: 40,
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: Color(0xFF1976D2),
                          unselectedLabelColor: Colors.black54,
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          unselectedLabelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          indicator: UnderlineTabIndicator(
                            borderSide: BorderSide(
                              width: 2,
                              color: Color(0xFF1976D2),
                            ),
                            insets: EdgeInsets.symmetric(horizontal: 12),
                          ),
                          indicatorSize: TabBarIndicatorSize.label,
                          indicatorWeight: 2,
                          indicatorPadding: EdgeInsets.only(bottom: 2),
                          labelPadding: EdgeInsets.symmetric(horizontal: 16),
                          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
                        ),
                      ),

                      // Divider
                      Container(
                        height: 1,
                        color: Colors.grey[200],
                        margin: EdgeInsets.symmetric(horizontal: 6),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                // Tab Content with Card Design
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: TabBarView(
                        controller: _tabController,
                        children:
                            _tabs.map((tabName) {
                              return _buildTabContent(tabName);
                            }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(String tabName) {
    final users = _usersByTab[tabName]!;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Table Header with improved styling
          Container(
            decoration: BoxDecoration(
              color: Color(0xFFf8f9fa),
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      'Login',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      'Envoi',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        fontSize: 13,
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

              // Special styling for the '*' row
              final bool isSelectAllRow = user.login == '*';

              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[100]!, width: 1),
                  ),
                  color: isSelectAllRow ? Color(0xFFf0f7ff) : Colors.white,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {},
                    highlightColor: Color(0xFF1976D2).withOpacity(0.1),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              user.login,
                              style: GoogleFonts.poppins(
                                color: Colors.black87,
                                fontWeight:
                                    isSelectAllRow
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Transform.scale(
                              scale: 1.1,
                              child: Checkbox(
                                value: user.envoi,
                                onChanged:
                                    isSelectAllRow
                                        ? (value) =>
                                            _handleSelectAll(value, tabName)
                                        : (value) => _handleUserToggle(
                                          index,
                                          value,
                                          tabName,
                                        ),
                                activeColor: Color(0xFF1976D2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Footer with improved styling
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Color(0xFFf8f9fa),
              border: Border(
                top: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ), // Reduced from 10
                    child: Text(
                      'Total Utilisateurs:${users.length}',
                      textAlign: TextAlign.right, // Added for alignment
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Valider Button with improved styling
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Spacer(),
                ElevatedButton.icon(
                  onPressed: _handleValidation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: 2,
                    shadowColor: Color(0xFF1976D2).withOpacity(0.3),
                  ),
                  icon: Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    "Valider",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationUser {
  final String login;
  final bool envoi;

  NotificationUser({required this.login, required this.envoi});

  NotificationUser copyWith({String? login, bool? envoi}) {
    return NotificationUser(
      login: login ?? this.login,
      envoi: envoi ?? this.envoi,
    );
  }
}
