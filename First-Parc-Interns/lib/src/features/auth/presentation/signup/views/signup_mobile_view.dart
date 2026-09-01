part of 'package:First_Parc_Web/src/features/auth/presentation/signup/signup_page.dart';

extension _SignupMobileLayout on _SignupScreenState {
  Widget _buildMobileLayout(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    const bool isMobile = true;
    const bool isTablet = false;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildGradientBackground(screenWidth, screenHeight),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              constraints: const BoxConstraints(maxWidth: 360),
              child: _buildSignupForm(isMobile, isTablet),
            ),
          ),
        ],
      ),
    );
  }
}

