import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:First_Parc_Web/src/core/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'views/login_mobile_view.dart';
part 'views/login_tablet_view.dart';
part 'views/login_desktop_view.dart';

enum UserType { gestionnaire, chauffeur }

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _forgotPasswordEmailController = TextEditingController();

  bool rememberMe = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isForgotPasswordLoading = false;
  String? _loginError;

  // Type d'utilisateur
  UserType _selectedUserType = UserType.gestionnaire;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _forgotPasswordEmailController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
_isLoading = true;
      _loginError = null;
    });

    try {
      if (_selectedUserType == UserType.gestionnaire) {
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();
    
        // ✅ Vérification des identifiants
        if (email == 'hakimsrihi1@gmail.com' && password == 'Hakim001') {
          await Future.delayed(const Duration(seconds: 1));
        
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('role', 'gestionnaire');
          await prefs.setString('userName', 'Hakim Srihi');
          await prefs.setString('userEmail', email);
        
          if (mounted) {
              Navigator.pushReplacementNamed(context, '/dashboard');
          }
        } else {
          setState(() {
              _loginError = 'Email ou mot de passe incorrect';
              _isLoading = false;
          });
        }
      } else {
          // Connexion chauffeur réelle
        final result = await AuthService.loginChauffeur(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          );

        if (result != null && mounted) {
          Navigator.pushReplacementNamed(context, '/chauffeur-dashboard');
        } else {
          setState(() {
            _loginError = 'Email ou mot de passe incorrect';
            _isLoading = false;
          }          );
          }
      }
    } catch (e) {
    setState(() {
        _loginError = 'Erreur de connexion. Veuillez réessayer.';
        _isLoading = false;
      });
    }
  }

  // ✅ GESTION MOT DE PASSE OUBLIÉ
  Future<void> _handleForgotPassword() async {
    final email = _forgotPasswordEmailController.text.trim();
    
    if (email.isEmpty) {
      setState(() {
        _loginError = 'Veuillez entrer votre email';
      });
      return;
    }

    // Validation basique de l'email
    if (!email.contains('@') || !email.contains('.')) {
      setState(() {
        _loginError = 'Veuillez entrer un email valide';
      });
      return;
    }

    setState(() {
      _isForgotPasswordLoading = true;
      _loginError = null;
    });

    try {
      final success = await AuthService.forgotPassword(
        email,
        _selectedUserType,
      );

      if (success && mounted) {
        _showForgotPasswordSuccessDialog();
      } else if (mounted) {
        setState(() {
          _loginError = 'Email non trouvé. Veuillez vérifier votre adresse.';
          _isForgotPasswordLoading = false;
        });
      }
    } catch (e) {
      print('Erreur forgot password: $e');
      if (mounted) {
        setState(() {
          _loginError = 'Erreur lors de l\'envoi. Veuillez réessayer.';
          _isForgotPasswordLoading = false;
        });
      }
    }
  }

  void _showForgotPasswordSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text('Email envoyé'),
            ],
          ),
          content: const Text(
            'Un email contenant votre nouveau mot de passe a été envoyé. '
            'Veuillez vérifier votre boîte de réception (pensez à vérifier vos spams).',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _forgotPasswordEmailController.clear();
                setState(() {
                  _isForgotPasswordLoading = false;
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
              ),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  void _showForgotPasswordDialog() {
    // Réinitialiser l'erreur avant d'ouvrir le dialogue
    _loginError = null;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.lock_reset,
                    color: const Color(0xFF2563EB),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  const Text('Mot de passe oublié'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Entrez votre email pour recevoir un nouveau mot de passe',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _forgotPasswordEmailController,
                    keyboardType: TextInputType.emailAddress,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Adresse email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                      ),
                    ),
                  ),
                  if (_loginError != null && _loginError!.contains('Email'))
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _loginError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _isForgotPasswordLoading
                      ? null
                      : () {
                          _forgotPasswordEmailController.clear();
                          _loginError = null;
                          Navigator.pop(context);
                        },
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: _isForgotPasswordLoading ? null : _handleForgotPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isForgotPasswordLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('Envoyer'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      // Réinitialiser les états quand le dialogue se ferme
      if (mounted) {
        setState(() {
          _isForgotPasswordLoading = false;
          if (_loginError?.contains('Email') == true) {
            _loginError = null;
          }
        });
      }
    });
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

  Widget _buildLoginForm(bool isMobile, bool isTablet, double screenWidth) {
    final borderRadius = BorderRadius.circular(isMobile ? 16 : 24);
    final ScrollPhysics scrollPhysics =
        isMobile ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics();

    return ClipRRect(
      borderRadius: borderRadius,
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
            borderRadius: borderRadius,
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
              physics: scrollPhysics,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isMobile)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildCompactLogo(),
                    ),
                  _buildFormHeader(isMobile, isTablet),
                  const SizedBox(height: 16),
                  
                  // SÉLECTEUR DE TYPE D'UTILISATEUR
                  _buildUserTypeSelector(isMobile),
                  const SizedBox(height: 16),
                  
                  // CHAMP EMAIL
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: _selectedUserType == UserType.chauffeur ? "Email" : "Identifiant",
                      prefixIcon: const Icon(Icons.email_outlined),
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
                        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Veuillez entrer votre identifiant" : null,
                  ),
                  const SizedBox(height: 12),
                  
                  // CHAMP MOT DE PASSE
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Mot de passe",
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey.shade500,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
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
                        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Veuillez entrer votre mot de passe" : null,
                  ),
                  
                  // MESSAGE D'ERREUR
                  if (_loginError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _loginError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 12),
                  _buildOptionsRow(isMobile, screenWidth),
                  const SizedBox(height: 16),
                  
                  // BOUTON DE CONNEXION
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
                        onPressed: _isLoading ? null : _handleLogin,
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
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : Text(
                                _selectedUserType == UserType.chauffeur
                                    ? "S'authentifier"
                                    : "S'authentifier",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPoweredBySection(isMobile, screenWidth),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // SÉLECTEUR DE TYPE D'UTILISATEUR
  Widget _buildUserTypeSelector(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedUserType = UserType.gestionnaire),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedUserType == UserType.gestionnaire
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedUserType == UserType.gestionnaire
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.business_center,
                      size: 18,
                      color: _selectedUserType == UserType.gestionnaire
                          ? const Color(0xFF2563EB)
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Gestionnaire",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _selectedUserType == UserType.gestionnaire
                            ? const Color(0xFF2563EB)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedUserType = UserType.chauffeur),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedUserType == UserType.chauffeur
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _selectedUserType == UserType.chauffeur
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.drive_eta,
                      size: 18,
                      color: _selectedUserType == UserType.chauffeur
                          ? const Color(0xFF2563EB)
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Chauffeur",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _selectedUserType == UserType.chauffeur
                            ? const Color(0xFF2563EB)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormHeader(bool isMobile, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMobile) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: Color(0xFF0F172A),
                ),
                SizedBox(width: 6),
                Text(
                  "Espace sécurisé",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          "Connexion",
          style: TextStyle(
            fontSize: isMobile ? 26 : (isTablet ? 28 : 30),
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  // ✅ OPTIONS ROW MODIFIÉE (Sans "Créer un compte", avec "Mot de passe oublié")
  Widget _buildOptionsRow(bool isMobile, double screenWidth) {
    final sessionToggle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: rememberMe,
          onChanged: (value) => setState(() => rememberMe = value ?? false),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        Text(
          "Garder ma session",
          style: TextStyle(
            fontSize: isMobile ? 13 : 14,
            color: const Color(0xFF1E40AF),
          ),
        ),
      ],
    );

    final forgotPasswordButton = TextButton(
      onPressed: _showForgotPasswordDialog,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        "Mot de passe oublié ?",
        style: TextStyle(
          fontSize: isMobile ? 12 : 13,
          color: const Color(0xFF2563EB),
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sessionToggle,
          const SizedBox(height: 8),
          forgotPasswordButton,
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        sessionToggle,
        forgotPasswordButton,
      ],
    );
  }

  Widget _buildPoweredBySection(bool isMobile, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'powered by',
          style: TextStyle(
            fontSize: isMobile ? 9 : 10,
            color: Colors.grey.shade600,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: isMobile ? 90 : 120,
          width: double.infinity,
          child: Center(
            child: Image.asset(
              'assets/images/logo_simsoft.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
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