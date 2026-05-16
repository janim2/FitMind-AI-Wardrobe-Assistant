import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../routes/route_names.dart';
import '../../../../theme/app_colors.dart';

class _OnboardingPage {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final String? imagePath;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.imagePath,
  });
}

const _pages = [
  _OnboardingPage(
    title: 'Your Smart\nWardrobe',
    subtitle: 'Organize every piece of clothing you own in one beautiful, intelligent space.',
    icon: Icons.checkroom_outlined,
    gradient: AppColors.primaryGradient,
    imagePath: 'assets/images/logo.png',
  ),
  _OnboardingPage(
    title: 'AI Outfit\nSuggestions',
    subtitle: 'Let FitMind combine your clothes into perfect outfits based on color harmony and occasion.',
    icon: Icons.auto_awesome_outlined,
    gradient: AppColors.accentGradient,
  ),
  _OnboardingPage(
    title: 'Weather\nAware Style',
    subtitle: 'Get outfit recommendations that match the weather — never overdress or underdress again.',
    icon: Icons.wb_sunny_outlined,
    gradient: AppColors.warmGradient,
  ),
  _OnboardingPage(
    title: 'Track Your\nLooks',
    subtitle: 'Keep a history of your outfits, save favorites, and avoid repetition effortlessly.',
    icon: Icons.history_outlined,
    gradient: AppColors.coolGradient,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingKey, true);
    if (!mounted) return;
    context.go(RouteNames.profileSetup);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _pages.length,
            itemBuilder: (_, i) => _OnboardingPageView(page: _pages[i]),
          ),
          // Top bar: logo mark + skip
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 36,
                      height: 36,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'FitMind',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    child: Text(
                      'Skip',
                      style: TextStyle(color: Colors.white.withAlpha(200)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom controls
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SmoothPageIndicator(
                      controller: _controller,
                      count: _pages.length,
                      effect: const ExpandingDotsEffect(
                        activeDotColor: Colors.white,
                        dotColor: Color(0x66FFFFFF),
                        dotHeight: 8,
                        dotWidth: 8,
                        expansionFactor: 3,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (isLast) {
                            _finish();
                          } else {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(isLast ? 'Get Started' : 'Continue'),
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
}

class _OnboardingPageView extends StatelessWidget {
  final _OnboardingPage page;

  const _OnboardingPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Container(
      decoration: BoxDecoration(gradient: page.gradient),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 0, 36, 160),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (page.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  page.imagePath!,
                  width: 100,
                  height: 100,
                ),
              )
            else
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(page.icon, size: 52, color: Colors.white),
              ),
            SizedBox(height: size.height * 0.06),
            Text(
              page.title,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.1,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              page.subtitle,
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withAlpha(210),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
