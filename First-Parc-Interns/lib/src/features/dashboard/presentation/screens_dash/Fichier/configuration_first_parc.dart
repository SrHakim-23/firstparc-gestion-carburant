/*
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ConfigurationFirstParc extends StatefulWidget {
  const ConfigurationFirstParc({super.key});

  @override
  State<ConfigurationFirstParc> createState() => _ConfigurationFirstParcState();
}

class _ConfigurationFirstParcState extends State<ConfigurationFirstParc>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  //  Radio selections
  String selectedDistance = 'Conventionnelle';
  String selectedMission = 'Français';
  String selectedChecklist = 'Français';

  //  Checkbox selections
  bool missionIndexVehicules = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3,
        centerTitle: true,
        title: Text(
          'Configuration FirstParc',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF1565C0),
          labelColor: const Color(0xFF1565C0),
          unselectedLabelColor: Colors.grey[600],
          labelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: "Société"),
            Tab(text: "Client"),
            Tab(text: "Paramétrages"),
            Tab(text: "Enregistrement"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSocieteForm(isWide),
          _buildClientForm(isWide),
          _buildParametrageForm(isWide),
          _buildEnregistrementSection(isWide),
        ],
      ),
    );
  }

  // -------------------- SOCIÉTÉ --------------------
  Widget _buildSocieteForm(bool isWide) {
    return _buildSection(
      title: "Informations Société",
      subtitle:
          "Gérez les informations de votre société enregistrée dans FirstParc.",
      fields: [
        _textField('Raison sociale', 'SOCIETE OUANES'),
        _textField('Adresse', 'Avenue de l\'E'),
        _textField('Code postal', '5025'),
        _textField('Ville', 'Monastir'),
        _textField('Pays', 'Tunisie'),
        _textField('Téléphone', '+216...'),
        _textField('Télécopie', ''),
      ],
      isWide: isWide,
    );
  }

  // -------------------- CLIENT --------------------
  Widget _buildClientForm(bool isWide) {
    return _buildSection(
      title: "Informations Client",
      subtitle:
          "Ajoutez ou modifiez les détails du client pour la configuration.",
      fields: [
        _textField('Civilité', ''),
        _textField('Nom', ''),
        _textField('Prénom', ''),
        _textField('GSM', ''),
        _textField('Fonction', ''),
        _textField('Email', ''),
        _textField('Mot de passe', '', isPassword: true),
      ],
      isWide: isWide,
      showSubmit: true,
    );
  }

  // -------------------- PARAMÉTRAGES --------------------
  Widget _buildParametrageForm(bool isWide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                "Paramétrages Généraux",
                "Définissez les options de langue, distance et configuration.",
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _radioGroup(
                      title: 'Distances',
                      options: ['Conventionnelle', 'Par Client'],
                      selectedValue: selectedDistance,
                      onChanged: (value) {
                        setState(() => selectedDistance = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _radioGroup(
                      title: 'Mission',
                      options: ['Français', 'Arabe'],
                      selectedValue: selectedMission,
                      onChanged: (value) {
                        setState(() => selectedMission = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _radioGroup(
                      title: 'Check list',
                      options: ['Français', 'Arabe'],
                      selectedValue: selectedChecklist,
                      onChanged: (value) {
                        setState(() => selectedChecklist = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _responsiveForm(
                      isWide,
                      children: [
                        _textField('Souche', ''),
                        _textField('Organisation', ''),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _submitButton(isWide),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- ENREGISTREMENT --------------------
  Widget _buildEnregistrementSection(bool isWide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                "Enregistrement",
                "Activez les options d’enregistrement des missions.",
              ),
              const SizedBox(height: 16),
              _card(
                child: Row(
                  children: [
                    Checkbox(
                      activeColor: Color(0xFF1976D2),
                      value: missionIndexVehicules,
                      onChanged: (value) {
                        setState(() => missionIndexVehicules = value!);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Missions : Index véhicules',
                      style: GoogleFonts.poppins(fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _submitButton(isWide),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- REUSABLE SECTION BUILDER --------------------
  Widget _buildSection({
    required String title,
    required String subtitle,
    required List<Widget> fields,
    required bool isWide,
    bool showSubmit = false,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(title, subtitle),
              const SizedBox(height: 16),
              _card(child: _responsiveForm(isWide, children: fields)),
              if (showSubmit) ...[
                const SizedBox(height: 40),
                _submitButton(isWide),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- COMPONENTS --------------------
  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0D47A1),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _responsiveForm(bool isWide, {required List<Widget> children}) {
    return isWide
        ? Wrap(
          spacing: 24,
          runSpacing: 16,
          children:
              children
                  .map((child) => SizedBox(width: 380, child: child))
                  .toList(),
        )
        : Column(children: children);
  }

  Widget _textField(String label, String hint, {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF1976D2),
                width: 1.5,
              ),
            ),
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }

  Widget _radioGroup({
    required String title,
    required List<String> options,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title :",
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children:
              options.map((opt) {
                final isSelected = opt == selectedValue;
                return InkWell(
                  onTap: () => onChanged(opt),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected
                                    ? const Color(0xFF1565C0)
                                    : Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child:
                            isSelected
                                ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1565C0),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                : null,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        opt,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color:
                              isSelected
                                  ? const Color(0xFF1565C0)
                                  : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _submitButton(bool isWide) {
    return Center(
      child: SizedBox(
        width: isWide ? 300 : double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 6,
            shadowColor: Colors.blueAccent.withOpacity(0.4),
          ),
          onPressed: () {},
          child: Text(
            'Valider',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
*/
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ConfigurationFirstParc extends StatefulWidget {
  const ConfigurationFirstParc({super.key});

  @override
  State<ConfigurationFirstParc> createState() => _ConfigurationFirstParcState();
}

class _ConfigurationFirstParcState extends State<ConfigurationFirstParc>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  //  Radio selections
  String selectedDistance = 'Conventionnelle';
  String selectedMission = 'Français';
  String selectedChecklist = 'Français';

  //  Checkbox selections
  bool missionIndexVehicules = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3,
        centerTitle: true,
        title: Text(
          'Configuration FirstParc',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF1565C0),
          labelColor: const Color(0xFF1565C0),
          unselectedLabelColor: Colors.grey[600],
          labelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: "Société"),
            Tab(text: "Client"),
            Tab(text: "Paramétrages"),
            Tab(text: "Enregistrement"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSocieteForm(isWide),
          _buildClientForm(isWide),
          _buildParametrageForm(isWide),
          _buildEnregistrementSection(isWide),
        ],
      ),
    );
  }

  // -------------------- SOCIÉTÉ --------------------
  Widget _buildSocieteForm(bool isWide) {
    return _buildSection(
      title: "Informations Société",
      subtitle:
          "Gérez les informations de votre société enregistrée dans FirstParc.",
      fields: [
        _textField('Raison sociale', 'SOCIETE OUANES'),
        _textField('Adresse', 'Avenue de l\'E'),
        _textField('Code postal', '5025'),
        _textField('Ville', 'Monastir'),
        _textField('Pays', 'Tunisie'),
        _textField('Téléphone', '+216...'),
        _textField('Télécopie', ''),
      ],
      isWide: isWide,
    );
  }

  // -------------------- CLIENT --------------------
  Widget _buildClientForm(bool isWide) {
    return _buildSection(
      title: "Informations Client",
      subtitle:
          "Ajoutez ou modifiez les détails du client pour la configuration.",
      fields: [
        _textField('Civilité', ''),
        _textField('Nom', ''),
        _textField('Prénom', ''),
        _textField('GSM', ''),
        _textField('Fonction', ''),
        _textField('Email', ''),
        _textField('Mot de passe', '', isPassword: true),
      ],
      isWide: isWide,
      showSubmit: true,
    );
  }

  // -------------------- PARAMÉTRAGES --------------------
  Widget _buildParametrageForm(bool isWide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                "Paramétrages Généraux",
                "Définissez les options de langue, distance et configuration.",
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _radioGroup(
                      title: 'Distances',
                      options: ['Conventionnelle', 'Par Client'],
                      selectedValue: selectedDistance,
                      onChanged: (value) {
                        setState(() => selectedDistance = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _radioGroup(
                      title: 'Mission',
                      options: ['Français', 'Arabe'],
                      selectedValue: selectedMission,
                      onChanged: (value) {
                        setState(() => selectedMission = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _radioGroup(
                      title: 'Check list',
                      options: ['Français', 'Arabe'],
                      selectedValue: selectedChecklist,
                      onChanged: (value) {
                        setState(() => selectedChecklist = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _responsiveForm(
                      isWide,
                      children: [
                        _linkField(
                          'Souche',
                          () => _navigateToTablePage(context, isSouche: true),
                        ),
                        _linkField(
                          'Organisation',
                          () => _navigateToTablePage(context, isSouche: false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _submitButton(isWide),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- ENREGISTREMENT --------------------
  Widget _buildEnregistrementSection(bool isWide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                "Enregistrement",
                "Activez les options d’enregistrement des missions.",
              ),
              const SizedBox(height: 16),
              _card(
                child: Row(
                  children: [
                    Checkbox(
                      activeColor: const Color(0xFF1976D2),
                      value: missionIndexVehicules,
                      onChanged: (value) {
                        setState(() => missionIndexVehicules = value!);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Missions : Index véhicules',
                      style: GoogleFonts.poppins(fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _submitButton(isWide),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- REUSABLE SECTION BUILDER --------------------
  Widget _buildSection({
    required String title,
    required String subtitle,
    required List<Widget> fields,
    required bool isWide,
    bool showSubmit = false,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(title, subtitle),
              const SizedBox(height: 16),
              _card(child: _responsiveForm(isWide, children: fields)),
              if (showSubmit) ...[
                const SizedBox(height: 40),
                _submitButton(isWide),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- COMPONENTS --------------------
  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0D47A1),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _responsiveForm(bool isWide, {required List<Widget> children}) {
    return isWide
        ? Wrap(
          spacing: 24,
          runSpacing: 16,
          children:
              children
                  .map((child) => SizedBox(width: 380, child: child))
                  .toList(),
        )
        : Column(children: children);
  }

  Widget _textField(String label, String hint, {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF1976D2),
                width: 1.5,
              ),
            ),
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }

  Widget _radioGroup({
    required String title,
    required List<String> options,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title :",
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children:
              options.map((opt) {
                final isSelected = opt == selectedValue;
                return InkWell(
                  onTap: () => onChanged(opt),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected
                                    ? const Color(0xFF1565C0)
                                    : Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child:
                            isSelected
                                ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1565C0),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                : null,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        opt,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color:
                              isSelected
                                  ? const Color(0xFF1565C0)
                                  : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _submitButton(bool isWide) {
    return Center(
      child: SizedBox(
        width: isWide ? 300 : double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 6,
            shadowColor: Colors.blueAccent.withOpacity(0.4),
          ),
          onPressed: () {},
          child: Text(
            'Valider',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _linkField(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF1565C0),
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  void _navigateToTablePage(BuildContext context, {required bool isSouche}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TableManagementPage(isSouche: isSouche),
      ),
    );
  }
}

class TableManagementPage extends StatefulWidget {
  final bool isSouche;

  const TableManagementPage({super.key, required this.isSouche});

  @override
  State<TableManagementPage> createState() => _TableManagementPageState();
}

class _TableManagementPageState extends State<TableManagementPage> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 900;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3,
        title: Text(
          widget.isSouche ? 'Gestion des Souches' : 'Gestion des Organisations',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _actionIcon(Icons.add, 'Ajouter', () {
                  // Add logic here
                }),
                const SizedBox(width: 10),
                _actionIcon(Icons.edit, 'Modifier', () {
                  // Edit logic here
                }),
                const SizedBox(width: 10),
                _actionIcon(Icons.delete, 'Supprimer', () {
                  // Delete logic here
                }),
                const SizedBox(width: 10),
                _actionIcon(Icons.view_column, 'Colonnes', () {
                  // Columns logic here
                }),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _dataTable(
                  columns:
                      widget.isSouche
                          ? const [
                            'Intitulé',
                            'N° Devis',
                            'N°BC',
                            'N°BL',
                            'N°Bon Retour',
                            'N°Facture',
                            'N°Facture Retour',
                            'N°Avoir',
                            'N° Règlement',
                            'Default',
                          ]
                          : const [
                            'Intitulé Souche',
                            'N° Devis',
                            'N°BC',
                            'N°BL',
                            'N°Facture',
                            'N°Facture Retour',
                          ],
                  rows: List.generate(
                    5,
                    (index) =>
                        widget.isSouche
                            ? [
                              'Souche $index',
                              'DEV${index + 1}',
                              'BC${index + 1}',
                              'BL${index + 1}',
                              'BR${index + 1}',
                              'FAC${index + 1}',
                              'FRET${index + 1}',
                              'AV${index + 1}',
                              'REG${index + 1}',
                              index == 0 ? 'Yes' : 'No',
                            ]
                            : [
                              'Org Souche $index',
                              'DEV${index + 10}',
                              'BC${index + 10}',
                              'BL${index + 10}',
                              'FAC${index + 10}',
                              'FRET${index + 10}',
                            ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionIcon(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: const Color(0xFF1565C0)),
      tooltip: tooltip,
      onPressed: onTap,
    );
  }

  Widget _dataTable({
    required List<String> columns,
    required List<List<String>> rows,
  }) {
    return DataTable(
      columnSpacing: 16,
      dataRowHeight: 48,
      headingRowHeight: 56,
      headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
      dataRowColor: WidgetStateProperty.all(Colors.white),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      columns:
          columns
              .map(
                (header) => DataColumn(
                  label: Text(
                    header,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0D47A1),
                    ),
                  ),
                ),
              )
              .toList(),
      rows:
          rows
              .map(
                (row) => DataRow(
                  cells:
                      row
                          .map(
                            (cell) => DataCell(
                              Text(
                                cell,
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ),
                          )
                          .toList(),
                ),
              )
              .toList(),
    );
  }
}
