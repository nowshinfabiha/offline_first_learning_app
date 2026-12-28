import 'package:go_router/go_router.dart';

import '../../../../imports/core_imports.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _floatController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );

    _entranceController.forward();
    _floatController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _getStarted() {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBrandColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 50),
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: AnimatedBuilder(
                            animation: _floatController,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, -5 * _floatController.value),
                                child: child,
                              );
                            },
                            child: const OnboardingIllustration(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SlideTransition(
                        position: _slideAnimation,
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: _buildIntroduction(),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _buildGetStartedButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return const Column(
      children: [
        Text(
          'Your Learning\nJourney Starts Here',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppBrandColors.textPrimary,
            fontSize: 27,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        SizedBox(height: 14),
        Text(
          'Get access to quality education\nanywhere, anytime.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppBrandColors.textSecondary,
            fontSize: 17,
            height: 1.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildGetStartedButton() {
    return AppActionButton(
      label: 'Get Started',
      onPressed: _getStarted,
    );
  }
}

/// Main onboarding illustration.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 350,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main illustration background
          Container(
            width: 290,
            height: 290,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE7E2FF),
                  Color(0xFFF5F2FF),
                  Color(0xFFDCD5FF),
                ],
              ),
            ),
          ),

          // Decorative soft circle
          Positioned(
            top: 48,
            left: 30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFB8A9FF).withOpacity(0.13),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Bottom ground shadow
          Positioned(
            bottom: 22,
            child: Container(
              width: 275,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF8C7BE8).withOpacity(0.12),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),

          // Student illustration
          Positioned(
            bottom: 35,
            child: _buildStudent(),
          ),

          // Graduation cap
          const Positioned(
            top: 38,
            right: 48,
            child: Icon(
              Icons.school_rounded,
              size: 68,
              color: AppBrandColors.primary,
            ),
          ),

          // Play button
          Positioned(
            top: 65,
            left: 20,
            child: _floatingIcon(
              icon: Icons.play_arrow_rounded,
              background: AppBrandColors.primary,
              iconColor: Colors.white,
              size: 54,
            ),
          ),

          // Progress card
          Positioned(
            top: 165,
            right: 5,
            child: Container(
              width: 75,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppBrandColors.primary.withOpacity(0.07),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                size: 43,
                color: Color(0xFF4966E9),
              ),
            ),
          ),

          // Decorative plant
          Positioned(
            bottom: 38,
            left: 0,
            child: Icon(
              Icons.eco_rounded,
              size: 75,
              color: const Color(0xFF66B99D).withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudent() {
    return SizedBox(
      width: 240,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Body
          Positioned(
            bottom: 30,
            child: Container(
              width: 145,
              height: 105,
              decoration: BoxDecoration(
                color: const Color(0xFF7556E9),
                borderRadius: BorderRadius.circular(45),
              ),
            ),
          ),

          // Head
          Positioned(
            top: 5,
            child: Container(
              width: 78,
              height: 85,
              decoration: BoxDecoration(
                color: const Color(0xFFFFC7A8),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(
                  color: const Color(0xFFF0AD91),
                  width: 1,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 25,
                    left: 16,
                    child: _eye(),
                  ),
                  Positioned(
                    top: 25,
                    right: 16,
                    child: _eye(),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 29,
                    child: Container(
                      width: 20,
                      height: 9,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFFB86C6B),
                            width: 2,
                          ),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -3,
                    left: 3,
                    child: Container(
                      width: 72,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF171D37),
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Book
          Positioned(
            bottom: 40,
            child: Transform.rotate(
              angle: -0.04,
              child: Container(
                width: 165,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF3520B8),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(
                          left: 5,
                          top: 5,
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF624BE0),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    Container(
                      width: 2,
                      color: const Color(0xFFD6CCFF),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(
                          right: 5,
                          top: 5,
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4830CB),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Legs
          Positioned(
            bottom: 0,
            child: Container(
              width: 165,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFF17213E),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eye() {
    return Container(
      width: 6,
      height: 7,
      decoration: const BoxDecoration(
        color: Color(0xFF25213B),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _floatingIcon({
    required IconData icon,
    required Color background,
    required Color iconColor,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: background.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: size * 0.62,
      ),
    );
  }
}
