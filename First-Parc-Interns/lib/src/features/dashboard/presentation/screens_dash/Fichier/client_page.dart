import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/constants/constants.dart';
import 'package:First_Parc_Web/src/features/dashboard/presentation/screens_dash/Fichier/configuration_first_parc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:First_Parc_Web/src/core/utils/responsive.dart';

class ClientPage extends StatelessWidget {
  const ClientPage({super.key});

  void _handleValidation() {
    print('Validation pressed for clients');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Responsive(
                  mobile: _buildMobileLayout(context, constraints.maxWidth),
                  tablet: _buildTabletLayout(context, constraints.maxWidth),
                  desktop: _buildDesktopLayout(context, constraints.maxWidth),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, double availableWidth) {
    return _buildContent(
      context,
      availableWidth: availableWidth,
      crossAxisCount: 1,
      horizontalPadding: _getHorizontalPadding(availableWidth),
      titleFontSize: _getTitleFontSize(availableWidth),
      subtitleFontSize: _getSubtitleFontSize(availableWidth),
      avatarRadius: _getAvatarRadius(availableWidth),
      iconSize: _getIconSize(availableWidth),
      nameFontSize: _getNameFontSize(availableWidth),
      emailFontSize: _getEmailFontSize(availableWidth),
      editIconSize: _getEditIconSize(availableWidth),
      isActionButtonsColumn: true,
    );
  }

  Widget _buildTabletLayout(BuildContext context, double availableWidth) {
    final crossAxisCount = availableWidth > 700 ? 2 : 1;

    return _buildContent(
      context,
      availableWidth: availableWidth,
      crossAxisCount: crossAxisCount,
      horizontalPadding: _getHorizontalPadding(availableWidth),
      titleFontSize: _getTitleFontSize(availableWidth),
      subtitleFontSize: _getSubtitleFontSize(availableWidth),
      avatarRadius: _getAvatarRadius(availableWidth),
      iconSize: _getIconSize(availableWidth),
      nameFontSize: _getNameFontSize(availableWidth),
      emailFontSize: _getEmailFontSize(availableWidth),
      editIconSize: _getEditIconSize(availableWidth),
      isActionButtonsColumn: availableWidth < 600,
    );
  }

  Widget _buildDesktopLayout(BuildContext context, double availableWidth) {
    int crossAxisCount = 3;
    if (availableWidth < 1000) crossAxisCount = 2;
    if (availableWidth < 700) crossAxisCount = 1;

    return _buildContent(
      context,
      availableWidth: availableWidth,
      crossAxisCount: crossAxisCount,
      horizontalPadding: _getHorizontalPadding(availableWidth),
      titleFontSize: _getTitleFontSize(availableWidth),
      subtitleFontSize: _getSubtitleFontSize(availableWidth),
      avatarRadius: _getAvatarRadius(availableWidth),
      iconSize: _getIconSize(availableWidth),
      nameFontSize: _getNameFontSize(availableWidth),
      emailFontSize: _getEmailFontSize(availableWidth),
      editIconSize: _getEditIconSize(availableWidth),
      isActionButtonsColumn: false,
    );
  }

  // Helper methods for responsive sizing
  double _getHorizontalPadding(double width) {
    if (width < 400) return 8.0;
    if (width < 600) return 12.0;
    if (width < 900) return 16.0;
    return 24.0;
  }

  double _getTitleFontSize(double width) {
    if (width < 400) return 20.0;
    if (width < 600) return 22.0;
    if (width < 900) return 26.0;
    return 30.0;
  }

  double _getSubtitleFontSize(double width) {
    if (width < 400) return 12.0;
    if (width < 600) return 14.0;
    return 16.0;
  }

  double _getAvatarRadius(double width) {
    if (width < 400) return 20.0;
    if (width < 600) return 22.0;
    return 24.0;
  }

  double _getIconSize(double width) {
    if (width < 400) return 24.0;
    if (width < 600) return 26.0;
    return 28.0;
  }

  double _getNameFontSize(double width) {
    if (width < 400) return 14.0;
    if (width < 600) return 15.0;
    return 16.0;
  }

  double _getEmailFontSize(double width) {
    if (width < 400) return 12.0;
    if (width < 600) return 13.0;
    return 14.0;
  }

  double _getEditIconSize(double width) {
    if (width < 400) return 18.0;
    if (width < 600) return 20.0;
    return 22.0;
  }

  Widget _buildContent(
    BuildContext context, {
    required double availableWidth,
    required int crossAxisCount,
    required double horizontalPadding,
    required double titleFontSize,
    required double subtitleFontSize,
    required double avatarRadius,
    required double iconSize,
    required double nameFontSize,
    required double emailFontSize,
    required double editIconSize,
    required bool isActionButtonsColumn,
  }) {
    final clients = [
      {'name': 'John Doe', 'email': 'john.doe@example.com'},
      {'name': 'Jane Smith', 'email': 'jane.smith@example.com'},
      {'name': 'Mike Johnson', 'email': 'mike.johnson@example.com'},
    ];

    return Container(
      width: availableWidth,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: Text(
                  'Clients',
                  style: GoogleFonts.poppins(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: Text(
                  'Gérez les informations de vos clients et leurs détails facilement.',
                  style: GoogleFonts.poppins(
                    fontSize: subtitleFontSize,
                    color: Colors.black54,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Clients Grid - Use ListView if space is too constrained
          if (availableWidth < 300)
            Column(
              children:
                  clients
                      .map(
                        (client) => _buildClientCard(
                          context,
                          client: client,
                          avatarRadius: avatarRadius,
                          iconSize: iconSize,
                          nameFontSize: nameFontSize,
                          emailFontSize: emailFontSize,
                          editIconSize: editIconSize,
                          availableWidth: availableWidth,
                        ),
                      )
                      .toList(),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: _getChildAspectRatio(
                  crossAxisCount,
                  availableWidth,
                ),
              ),
              itemCount: clients.length,
              itemBuilder: (context, index) {
                final client = clients[index];
                return _buildClientCard(
                  context,
                  client: client,
                  avatarRadius: avatarRadius,
                  iconSize: iconSize,
                  nameFontSize: nameFontSize,
                  emailFontSize: emailFontSize,
                  editIconSize: editIconSize,
                  availableWidth: availableWidth,
                );
              },
            ),

          const SizedBox(height: 20),

          // Action Buttons
          if (isActionButtonsColumn)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionButton(
                  icon: Icons.add,
                  text: 'Ajouter un client',
                  onPressed: () {},
                  isFullWidth: true,
                  availableWidth: availableWidth,
                ),
                const SizedBox(height: 8),
                _buildActionButton(
                  icon: Icons.settings,
                  text: 'Configurer FirstParc',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ConfigurationFirstParc(),
                      ),
                    );
                  },
                  isFullWidth: true,
                  availableWidth: availableWidth,
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.add,
                    text: 'Ajouter un client',
                    onPressed: () {},
                    availableWidth: availableWidth,
                  ),
                ),
                SizedBox(width: availableWidth < 500 ? 8 : 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.settings,
                    text: 'Configurer FirstParc',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ConfigurationFirstParc(),
                        ),
                      );
                    },
                    availableWidth: availableWidth,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 20),

          // Validate Button
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _handleValidation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: availableWidth < 400 ? 16 : 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: Icon(
                    Icons.check_circle_outline,
                    size: availableWidth < 400 ? 18 : 20,
                  ),
                  label: Text(
                    "Valider",
                    style: GoogleFonts.poppins(
                      fontSize: availableWidth < 400 ? 14 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  double _getChildAspectRatio(int crossAxisCount, double availableWidth) {
    if (availableWidth < 350) {
      return 4.0; // More vertical space on very small screens
    }
    if (availableWidth < 500) {
      return 3.5;
    }

    switch (crossAxisCount) {
      case 1: // Mobile
        return 3.2;
      case 2: // Tablet
        return 2.8;
      case 3: // Desktop
        return 3.2;
      default:
        return 3.2;
    }
  }

  Widget _buildClientCard(
    BuildContext context, {
    required Map<String, String> client,
    required double avatarRadius,
    required double iconSize,
    required double nameFontSize,
    required double emailFontSize,
    required double editIconSize,
    required double availableWidth,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      shadowColor: Colors.black12,
      child: Padding(
        padding: EdgeInsets.all(availableWidth < 400 ? 8.0 : 12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: primaryColor.withOpacity(0.2),
              child: Icon(Icons.person, color: primaryColor, size: iconSize),
            ),
            SizedBox(width: availableWidth < 400 ? 8 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    client['name']!,
                    style: GoogleFonts.poppins(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    client['email']!,
                    style: GoogleFonts.poppins(
                      fontSize: emailFontSize,
                      color: Colors.black54,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: primaryColor, size: editIconSize),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ConfigurationFirstParc(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
    bool isFullWidth = false,
    required double availableWidth,
  }) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1976D2),
          padding: EdgeInsets.symmetric(
            vertical: availableWidth < 400 ? 12 : 16,
            horizontal: availableWidth < 400 ? 12 : 20,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        icon: Icon(
          icon,
          color: Colors.white,
          size: availableWidth < 400 ? 18 : 24,
        ),
        label: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: availableWidth < 400 ? 12 : 14,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
