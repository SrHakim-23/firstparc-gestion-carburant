// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ConfigurationEtatsPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Configuration des états',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Configurer les états et rapports personnalisés.',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               color: Colors.black54,
//             ),
//           ),
//           const SizedBox(height: 20),
//           DropdownButtonFormField<String>(
//             decoration: InputDecoration(
//               labelText: 'Sélectionner un état',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//             value: null,
//             items: ['État 1', 'État 2', 'État 3'].map((String value) {
//               return DropdownMenuItem<String>(
//                 value: value,
//                 child: Text(value, style: GoogleFonts.poppins()),
//               );
//             }).toList(),
//             onChanged: (value) {
//               // Add state selection logic here
//             },
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
//             onPressed: () {
//               // Add configure state logic here
//             },
//             child: Text(
//               'Configurer',
//               style: GoogleFonts.poppins(color: whiteColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:file_picker/file_picker.dart';

// class ConfigurationEtatsPage extends StatefulWidget {
//   const ConfigurationEtatsPage({super.key});

//   @override
//   State<ConfigurationEtatsPage> createState() => _ConfigurationEtatsPageState();
// }

// class _ConfigurationEtatsPageState extends State<ConfigurationEtatsPage> {
//   String? headerPath;
//   String? logoPath;
//   String? footerPath;

//   Future<void> _pickFile(Function(String) onSelected) async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: false,
//     );
//     if (result != null && result.files.single.path != null) {
//       onSelected(result.files.single.path!);
//     }
//   }

//   void _handleValidation() {
//     // Here you can add your validation logic
//     print('Validation pressed');

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Modifications enregistrées avec succès'),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   // Responsive breakpoints
//   bool get isMobile => MediaQuery.of(context).size.width < 600;
//   bool get isTablet =>
//       MediaQuery.of(context).size.width >= 600 &&
//       MediaQuery.of(context).size.width < 1024;
//   bool get isDesktop => MediaQuery.of(context).size.width >= 1024;

//   // Responsive dimensions
//   double get horizontalPadding {
//     if (isMobile) return 16.0;
//     if (isTablet) return 24.0;
//     return 32.0;
//   }

//   double get verticalPadding {
//     if (isMobile) return 16.0;
//     if (isTablet) return 20.0;
//     return 24.0;
//   }

//   double get titleFontSize {
//     if (isMobile) return 20.0;
//     if (isTablet) return 24.0;
//     return 28.0;
//   }

//   double get boxHeight {
//     if (isMobile) return 180.0;
//     if (isTablet) return 200.0;
//     return 220.0;
//   }

//   double get imagePreviewHeight {
//     if (isMobile) return 80.0;
//     if (isTablet) return 100.0;
//     return 120.0;
//   }

//   Widget _buildFileBox({
//     required String title,
//     required String? filePath,
//     required VoidCallback onPick,
//     required VoidCallback onDelete,
//   }) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: Colors.blue.shade100, width: 1),
//       ),
//       child: Container(
//         padding: EdgeInsets.all(isMobile ? 12 : 16),
//         height: boxHeight,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // Title
//             Text(
//               title,
//               style: GoogleFonts.poppins(
//                 fontSize: isMobile ? 14 : 16,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.blue.shade800,
//               ),
//               textAlign: TextAlign.center,
//             ),

//             // Preview box
//             Expanded(
//               child: Container(
//                 width: double.infinity,
//                 height: imagePreviewHeight,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.grey.shade300),
//                 ),
//                 child:
//                     filePath == null
//                         ? Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.image_outlined,
//                               size: isMobile ? 32 : 40,
//                               color: Colors.grey.shade400,
//                             ),
//                             SizedBox(height: 8),
//                             Text(
//                               "Aucune image",
//                               style: GoogleFonts.poppins(
//                                 fontSize: isMobile ? 10 : 12,
//                                 color: Colors.grey.shade600,
//                               ),
//                             ),
//                           ],
//                         )
//                         : ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.file(
//                             File(filePath),
//                             fit: BoxFit.cover,
//                             errorBuilder:
//                                 (_, __, ___) => Center(
//                                   child: Column(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       Icon(
//                                         Icons.error_outline,
//                                         color: Colors.red,
//                                         size: isMobile ? 24 : 32,
//                                       ),
//                                       SizedBox(height: 4),
//                                       Text(
//                                         "Erreur de chargement",
//                                         style: GoogleFonts.poppins(
//                                           fontSize: isMobile ? 10 : 12,
//                                           color: Colors.red,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                           ),
//                         ),
//               ),
//             ),

//             // File info and actions
//             Column(
//               children: [
//                 // File path
//                 Text(
//                   filePath ?? "Aucun fichier sélectionné",
//                   style: GoogleFonts.poppins(
//                     fontSize: isMobile ? 10 : 11,
//                     color: Colors.grey.shade700,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//                 SizedBox(height: 8),

//                 // Buttons
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: onPick,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue.shade700,
//                           foregroundColor: Colors.white,
//                           padding: EdgeInsets.symmetric(
//                             horizontal: isMobile ? 8 : 12,
//                             vertical: isMobile ? 6 : 8,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                         ),
//                         icon: Icon(Icons.folder_open, size: isMobile ? 14 : 16),
//                         label: Text(
//                           "Parcourir",
//                           style: GoogleFonts.poppins(
//                             fontSize: isMobile ? 12 : 13,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: 8),
//                     IconButton(
//                       onPressed: onDelete,
//                       style: IconButton.styleFrom(
//                         backgroundColor: Colors.red.shade50,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                       ),
//                       icon: Icon(
//                         Icons.delete_outline,
//                         color: Colors.red,
//                         size: isMobile ? 18 : 20,
//                       ),
//                       tooltip: "Supprimer",
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFDBE9FA), Color(0xFFFFFFFF)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         padding: EdgeInsets.symmetric(
//           horizontal: horizontalPadding,
//           vertical: verticalPadding,
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // File boxes - Responsive layout
//             Expanded(
//               child: LayoutBuilder(
//                 builder: (context, constraints) {
//                   if (isMobile) {
//                     // Mobile - Single column
//                     return ListView(
//                       children: [
//                         _buildFileBox(
//                           title: "Entête de rapport",
//                           filePath: headerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => headerPath = path);
//                               }),
//                           onDelete: () => setState(() => headerPath = null),
//                         ),
//                         SizedBox(height: 16),
//                         _buildFileBox(
//                           title: "Logo de la société",
//                           filePath: logoPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => logoPath = path);
//                               }),
//                           onDelete: () => setState(() => logoPath = null),
//                         ),
//                         SizedBox(height: 16),
//                         _buildFileBox(
//                           title: "Pied de rapport",
//                           filePath: footerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => footerPath = path);
//                               }),
//                           onDelete: () => setState(() => footerPath = null),
//                         ),
//                       ],
//                     );
//                   } else if (isTablet) {
//                     // Tablet - 2 columns
//                     return GridView.count(
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 16,
//                       mainAxisSpacing: 16,
//                       childAspectRatio: 0.8,
//                       children: [
//                         _buildFileBox(
//                           title: "Entête de rapport",
//                           filePath: headerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => headerPath = path);
//                               }),
//                           onDelete: () => setState(() => headerPath = null),
//                         ),
//                         _buildFileBox(
//                           title: "Logo de la société",
//                           filePath: logoPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => logoPath = path);
//                               }),
//                           onDelete: () => setState(() => logoPath = null),
//                         ),
//                         _buildFileBox(
//                           title: "Pied de rapport",
//                           filePath: footerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => footerPath = path);
//                               }),
//                           onDelete: () => setState(() => footerPath = null),
//                         ),
//                       ],
//                     );
//                   } else {
//                     // Desktop - 3 columns
//                     return GridView.count(
//                       crossAxisCount: 3,
//                       crossAxisSpacing: 20,
//                       mainAxisSpacing: 20,
//                       childAspectRatio: 0.75,
//                       children: [
//                         _buildFileBox(
//                           title: "Entête de rapport",
//                           filePath: headerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => headerPath = path);
//                               }),
//                           onDelete: () => setState(() => headerPath = null),
//                         ),
//                         _buildFileBox(
//                           title: "Logo de la société",
//                           filePath: logoPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => logoPath = path);
//                               }),
//                           onDelete: () => setState(() => logoPath = null),
//                         ),
//                         _buildFileBox(
//                           title: "Pied de rapport",
//                           filePath: footerPath,
//                           onPick:
//                               () => _pickFile((path) {
//                                 setState(() => footerPath = path);
//                               }),
//                           onDelete: () => setState(() => footerPath = null),
//                         ),
//                       ],
//                     );
//                   }
//                 },
//               ),
//             ),

//             const SizedBox(height: 20),

//             // Valider Button - Same design and placement as KMS page
//             Align(
//               alignment: Alignment.centerRight,
//               child: ElevatedButton.icon(
//                 onPressed: _handleValidation,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Color(0xFF1976D2),
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 12,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                 ),
//                 icon: Icon(Icons.check_circle_outline, size: 20),
//                 label: Text(
//                   "Valider",
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';

class ConfigurationEtatsPage extends StatefulWidget {
  const ConfigurationEtatsPage({super.key});

  @override
  State<ConfigurationEtatsPage> createState() => _ConfigurationEtatsPageState();
}

class _ConfigurationEtatsPageState extends State<ConfigurationEtatsPage> {
  String? headerPath;
  String? logoPath;
  String? footerPath;

  Future<void> _pickFile(Function(String) onSelected) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        onSelected(result.files.single.path!);
      }
    } catch (e) {
      print('Error picking file: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection du fichier')),
      );
    }
  }

  void _handleValidation() {
    print('Validation pressed');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Modifications enregistrées avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Responsive breakpoints
  bool get isMobile => MediaQuery.of(context).size.width < 600;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1024;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1024;

  // Responsive dimensions
  double get horizontalPadding {
    if (isMobile) return 8.0;
    if (isTablet) return 16.0;
    return 24.0;
  }

  double get verticalPadding {
    if (isMobile) return 8.0;
    if (isTablet) return 16.0;
    return 20.0;
  }

  double get titleFontSize {
    if (isMobile) return 16.0;
    if (isTablet) return 20.0;
    return 24.0;
  }

  double get boxHeight {
    if (isMobile) return 140.0;
    if (isTablet) return 180.0;
    return 200.0;
  }

  double get imagePreviewHeight {
    if (isMobile) return 60.0;
    if (isTablet) return 80.0;
    return 100.0;
  }

  Widget _buildFileBox({
    required String title,
    required String? filePath,
    required VoidCallback onPick,
    required VoidCallback onDelete,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.blue.shade100, width: 1),
      ),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 8 : 12),
        height: boxHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 12 : 14,
                fontWeight: FontWeight.w600,
                color: Colors.blue.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                height: imagePreviewHeight,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child:
                    filePath == null
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: isMobile ? 24 : 32,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Aucune image",
                              style: GoogleFonts.poppins(
                                fontSize: isMobile ? 8 : 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        )
                        : ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(
                            File(filePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print('Image error: $error');
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: isMobile ? 18 : 24,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      "Erreur de chargement",
                                      style: GoogleFonts.poppins(
                                        fontSize: isMobile ? 8 : 10,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
              ),
            ),
            Column(
              children: [
                Text(
                  filePath ?? "Aucun fichier sélectionné",
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 8 : 10,
                    color: Colors.grey.shade700,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onPick,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 6 : 8,
                            vertical: isMobile ? 4 : 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        icon: Icon(Icons.folder_open, size: isMobile ? 12 : 14),
                        label: Text(
                          "Parcourir",
                          style: GoogleFonts.poppins(
                            fontSize: isMobile ? 10 : 12,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    IconButton(
                      onPressed: onDelete,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      icon: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: isMobile ? 16 : 18,
                      ),
                      tooltip: "Supprimer",
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print(
      'Building ConfigurationEtatsPage with size: ${MediaQuery.of(context).size}',
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFDBE9FA), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (isMobile) {
                      return ListView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: [
                          _buildFileBox(
                            title: "Entête de rapport",
                            filePath: headerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => headerPath = path);
                                }),
                            onDelete: () => setState(() => headerPath = null),
                          ),
                          SizedBox(height: 12),
                          _buildFileBox(
                            title: "Logo de la société",
                            filePath: logoPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => logoPath = path);
                                }),
                            onDelete: () => setState(() => logoPath = null),
                          ),
                          SizedBox(height: 12),
                          _buildFileBox(
                            title: "Pied de rapport",
                            filePath: footerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => footerPath = path);
                                }),
                            onDelete: () => setState(() => footerPath = null),
                          ),
                        ],
                      );
                    } else if (isTablet) {
                      return GridView.count(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                        children: [
                          _buildFileBox(
                            title: "Entête de rapport",
                            filePath: headerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => headerPath = path);
                                }),
                            onDelete: () => setState(() => headerPath = null),
                          ),
                          _buildFileBox(
                            title: "Logo de la société",
                            filePath: logoPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => logoPath = path);
                                }),
                            onDelete: () => setState(() => logoPath = null),
                          ),
                          _buildFileBox(
                            title: "Pied de rapport",
                            filePath: footerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => footerPath = path);
                                }),
                            onDelete: () => setState(() => footerPath = null),
                          ),
                        ],
                      );
                    } else {
                      return GridView.count(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.75,
                        children: [
                          _buildFileBox(
                            title: "Entête de rapport",
                            filePath: headerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => headerPath = path);
                                }),
                            onDelete: () => setState(() => headerPath = null),
                          ),
                          _buildFileBox(
                            title: "Logo de la société",
                            filePath: logoPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => logoPath = path);
                                }),
                            onDelete: () => setState(() => logoPath = null),
                          ),
                          _buildFileBox(
                            title: "Pied de rapport",
                            filePath: footerPath,
                            onPick:
                                () => _pickFile((path) {
                                  setState(() => footerPath = path);
                                }),
                            onDelete: () => setState(() => footerPath = null),
                          ),
                        ],
                      );
                    }
                  },
                ),
                SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _handleValidation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 16 : 24,
                        vertical: isMobile ? 8 : 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(isMobile ? 4 : 6),
                      ),
                    ),
                    icon: Icon(
                      Icons.check_circle_outline,
                      size: isMobile ? 16 : 20,
                    ),
                    label: Text(
                      "Valider",
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 12 : 16,
                        fontWeight: FontWeight.w500,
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
}
