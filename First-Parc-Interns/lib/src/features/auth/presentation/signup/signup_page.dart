// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';

part 'views/signup_mobile_view.dart';
part 'views/signup_tablet_view.dart';
part 'views/signup_desktop_view.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

const List<String> _availableFiliales = [
  'Filiale A',
  'Filiale B',
  'Filiale C',
  'Filiale D',
];
const String _filialeDropdownPlaceholder = '__filiale_placeholder__';

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final List<String> _societeList = [
    'Société A',
    'Société B',
    'Société C',
    'Société D',
    'Société E',
  ];
  String? _selectedSociete;
  final Set<String> _selectedFiliales = {};
  String _filialeDropdownValue = _filialeDropdownPlaceholder;

  String get _filialeSummaryLabel {
    if (_selectedFiliales.isEmpty) {
      return "Filiales";
    }
    if (_selectedFiliales.length > 2) {
      return "${_selectedFiliales.length} filiales sélectionnées";
    }
    return _selectedFiliales.join(', ');
  }

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _isLoading = false);
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        if (screenWidth < 600) {
          return _buildMobileLayout(context, screenWidth, screenHeight);
        } else if (screenWidth < 1200) {
          return _buildTabletLayout(context, screenWidth, screenHeight);
        } else {
          return _buildDesktopLayout(context, screenWidth, screenHeight);
        }
      },
    );
  }

  Widget _buildSignupForm(bool isMobile, bool isTablet) {
    final ScrollPhysics formScrollPhysics =
        isMobile ? const BouncingScrollPhysics() : const ClampingScrollPhysics();

    return ClipRRect(
      borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: EdgeInsets.all(isMobile ? 20 : 28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Colors.white,
                Color(0xFFF8FBFF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.indigo.withOpacity(0.08),
                blurRadius: 40,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              physics: formScrollPhysics,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isMobile)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildCompactLogo(),
                  ),
                Text(
                  "Créer un compte",
                  style: TextStyle(
                    fontSize: isMobile ? 26 : (isTablet ? 28 : 30),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Rejoignez la plateforme en toute simplicité",
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: isMobile ? 16 : 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Nom & Prénom",
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? "Veuillez entrer votre nom"
                              : null,
                ),
                SizedBox(height: isMobile ? 12 : 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email",
                    prefixIcon: const Icon(Icons.mail_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Veuillez entrer votre email";
                    }
                    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value)) {
                      return "Adresse email invalide";
                    }
                    return null;
                  },
                ),
                SizedBox(height: isMobile ? 12 : 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "Mot de passe",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey.shade500,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator:
                      (value) =>
                          value == null || value.length < 6
                              ? "Mot de passe trop court"
                              : null,
                ),
                SizedBox(height: isMobile ? 16 : 20),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSociete,
                  decoration: InputDecoration(
                    labelText: "Société",
                    prefixIcon: const Icon(Icons.business_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: _societeList
                      .map(
                        (societe) => DropdownMenuItem(
                          value: societe,
                          child: Text(societe),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedSociete = value),
                  validator:
                      (value) =>
                          value == null
                              ? "Veuillez sélectionner une société"
                              : null,
                ),
                SizedBox(height: isMobile ? 16 : 20),
                DropdownButtonFormField<String>(
                  initialValue: _filialeDropdownValue,
                  decoration: InputDecoration(
                    labelText: "Filiales",
                    prefixIcon: const Icon(Icons.apartment_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  isDense: true,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<String>(
                      value: _filialeDropdownPlaceholder,
                      enabled: false,
                      child: Text(
                        _filialeSummaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ..._availableFiliales.map(
                      (filiale) => DropdownMenuItem<String>(
                        value: filiale,
                        child: Row(
                          children: [
                            Icon(
                              _selectedFiliales.contains(filiale)
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              size: 18,
                              color: _selectedFiliales.contains(filiale)
                                  ? const Color(0xFF2563EB)
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                filiale,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null ||
                        value == _filialeDropdownPlaceholder) return;
                    setState(() {
                      if (_selectedFiliales.contains(value)) {
                        _selectedFiliales.remove(value);
                      } else {
                        _selectedFiliales.add(value);
                      }
                      _filialeDropdownValue = _filialeDropdownPlaceholder;
                    });
                  },
                  validator: (_) => _selectedFiliales.isEmpty
                      ? "Veuillez sélectionner au moins une filiale"
                      : null,
                  selectedItemBuilder: (context) => [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _filialeSummaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ..._availableFiliales.map(
                      (_) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _filialeSummaryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? 16 : 20),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF4C1D95)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3730A3).withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSignup,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 14 : 16,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                              : const Text(
                                "Créer un compte",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                  ),
                ),
                SizedBox(height: isMobile ? 16 : 20),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      '/login',
                    ),
                    child: const Text("Déjà inscrit ? Se connecter"),
                  ),
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientBackground(double screenWidth, double screenHeight) {
    return Stack(
      children: [
        Positioned.fill(
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  Color(0xFFF8FBFF),
                  Color(0xFFE4ECFF),
                  Color(0xFFB6CCFE),
                  Color(0xFF1D4ED8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        Positioned(
          top: -screenWidth * 0.1,
          left: -screenWidth * 0.05,
          child: Container(
            width: screenWidth * 0.4,
            height: screenWidth * 0.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFBFDBFE).withOpacity(0.35),
            ),
          ),
        ),
        Positioned(
          bottom: -screenWidth * 0.12,
          right: -screenWidth * 0.08,
          child: Container(
            width: screenWidth * 0.5,
            height: screenWidth * 0.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF93C5FD).withOpacity(0.25),
            ),
          ),
        ),
        Positioned(
          bottom: screenHeight * 0.15,
          left: screenWidth * 0.05,
          child: Container(
            width: screenWidth * 0.25,
            height: screenWidth * 0.25,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.25),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBrandingIntro(bool isMobile, bool isTablet, double screenWidth) {
    final double logoSize = isMobile ? 230 : (isTablet ? 340 : 420);
    final double verticalOffset = isMobile ? 45 : (isTablet ? 70 : 110);

    return SizedBox(
      width: isMobile ? screenWidth * 0.85 : screenWidth * 0.42,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: verticalOffset),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: isMobile ? 0 : 8),
              child: Image.asset(
                "assets/images/logo_FirstParc-bg.png",
                width: logoSize,
                height: logoSize,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLogo() {
    return Center(
      child: Image.asset(
        "assets/images/logo_FirstParc-bg.png",
        width: 110,
        height: 110,
        fit: BoxFit.contain,
      ),
    );
  }
}

