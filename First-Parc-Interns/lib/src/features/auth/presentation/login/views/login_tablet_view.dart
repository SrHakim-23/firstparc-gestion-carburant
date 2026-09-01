part of 'package:First_Parc_Web/src/features/auth/presentation/login/login_page.dart';

extension _TabletLoginLayout on _LoginScreenState {
  Widget _buildTabletLayout(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    const bool isMobile = false;
    const bool isTablet = true;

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
                alignment: const Alignment(-0.35, 0),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                  child: _buildBrandingIntro(isMobile, isTablet, screenWidth),
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.5, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
                minWidth: 360,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                child: _buildLoginForm(isMobile, isTablet, screenWidth),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

