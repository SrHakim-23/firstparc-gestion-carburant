// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class NouvelleRequetePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Nouvelle requête',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Soumettre ou gérer de nouvelles requêtes.',
//             style: GoogleFonts.poppins(fontSize: 16, color: Colors.black54),
//           ),
//           const SizedBox(height: 20),
//           TextField(
//             decoration: InputDecoration(
//               labelText: 'Titre de la requête',
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             onChanged: (value) {
//               // Add title input logic here
//             },
//           ),
//           const SizedBox(height: 10),
//           TextField(
//             decoration: InputDecoration(
//               labelText: 'Description',
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             maxLines: 3,
//             onChanged: (value) {
//               // Add description input logic here
//             },
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
//             onPressed: () {
//               // Add submit request logic here
//             },
//             child: Text(
//               'Soumettre',
//               style: GoogleFonts.poppins(color: whiteColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:First_Parc_Web/src/core/constants/constants.dart';
// import 'package:google_fonts/google_fonts.dart';

// class NouvelleRequetePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Nouvelle requête',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Soumettre ou gérer de nouvelles requêtes.',
//             style: GoogleFonts.poppins(fontSize: 16, color: Colors.black54),
//           ),
//           const SizedBox(height: 20),
//           // TextField(
//           //   decoration: InputDecoration(
//           //     labelText: 'Titre de la requête',
//           //     border: OutlineInputBorder(
//           //       borderRadius: BorderRadius.circular(8),
//           //     ),
//           //   ),
//           //   onChanged: (value) {
//           //     // Add title input logic here
//           //   },
//           // ),
//           const SizedBox(height: 10),
//           TextField(
//             decoration: InputDecoration(
//               labelText: 'Description',
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             maxLines: 2,
//             onChanged: (value) {
//               // Add description input logic here
//             },
//           ),
//           const SizedBox(height: 20),

//           // Exécuter Button with same design as Valider button
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 // Add submit request logic here
//               },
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
//               icon: Icon(Icons.play_arrow_outlined, size: 20),
//               label: Text(
//                 "Exécuter",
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
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NouvelleRequetePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nouvelle requête',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Soumettre ou gérer de nouvelles requêtes.',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          // TextField(
          //   decoration: InputDecoration(
          //     labelText: 'Titre de la requête',
          //     border: OutlineInputBorder(
          //       borderRadius: BorderRadius.circular(8),
          //     ),
          //   ),
          //   onChanged: (value) {
          //     // Add title input logic here
          //   },
          // ),
          const SizedBox(height: 10),
          TextField(
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 2,
            onChanged: (value) {
              // Add description input logic here
            },
          ),
          const SizedBox(height: 20),

          // Exécuter Button with same design as Valider button
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.only(
                left: 8.0,
              ), // Add margin to avoid edge overlap
              child: ElevatedButton.icon(
                onPressed: () {
                  // Add submit request logic here
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1976D2), // Match Valider button
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24, // Consistent with Valider
                    vertical: 12, // Consistent with Valider
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      6,
                    ), // Consistent with Valider
                  ),
                  elevation: 2, // Consistent with Valider
                  shadowColor: Color(
                    0xFF1976D2,
                  ).withOpacity(0.3), // Consistent with Valider
                ),
                icon: Icon(
                  Icons.play_arrow_outlined,
                  size: 18,
                ), // Reduced from 20
                label: Text(
                  "Exécuter",
                  style: GoogleFonts.poppins(
                    fontSize: 14, // Reduced from 16 to match Valider
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
