part of 'package:First_Parc_Web/src/features/auth/presentation/signup/signup_page.dart';

extension _SignupDesktopLayout on _SignupScreenState {
  Widget _buildDesktopLayout(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    const bool isMobile = false;
    const bool isTablet = false;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildGradientBackground(screenWidth, screenHeight),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: const Alignment(-0.55, 0),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
                  child: _buildBrandingIntro(isMobile, isTablet, screenWidth),
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.65, 0),
            child: Container(
              padding: EdgeInsets.only(
                right: screenWidth * 0.015,
                left: 24,
                top: 32,
                bottom: 32,
              ),
              constraints: const BoxConstraints(maxWidth: 440),
              child: _buildSignupForm(isMobile, isTablet),
            ),
          ),
        ],
      ),
    );
  }
}

