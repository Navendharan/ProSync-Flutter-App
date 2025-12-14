import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:prosync/features/onboarding/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Data for the onboarding slides using LOCAL assets
  // Ensure you have placed the .json files in assets/animations/
  final List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Master Your Quests',
      description:
          'Turn your daily to-dos into engaging quests. Gain XP, level up, and conquer your productivity goals one task at a time.',
      lottiePath: 'assets/animations/onboarding_1.json',
    ),
    OnboardingItem(
      title: 'Squad Up & Sync',
      description:
          'Create squads, share quests, and collaborate seamlessly. Track real-time progress and celebrate team victories together.',
      lottiePath: 'assets/animations/onboarding_2.json',
    ),
    OnboardingItem(
      title: 'Analyze Your Vibe',
      description:
          'Track your mood and productivity trends with insightful charts. Understand your peak performance times and optimize your workflow.',
      lottiePath: 'assets/animations/onboarding_3.json',
    ),
  ];

  void _onNext() {
    if (_currentIndex < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    // Navigate to Login Screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Skip Button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finishOnboarding,
                child: Text(
                  'Skip',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),

            // 2. Page View
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animation Area
                        Expanded(
                          flex: 3,
                          child: Lottie.asset(
                            item.lottiePath,
                            fit: BoxFit.contain,
                            repeat: true, // Ensure looping
                            animate: true, // Ensure auto-play
                            // If file is missing, show a friendly icon instead of crashing
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_not_supported_outlined,
                                      size: 60, color: theme.disabledColor),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Add ${item.lottiePath}\nto assets/animations/",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: theme.disabledColor,
                                        fontSize: 12),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 40),
                        // Title
                        Text(
                          item.title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        // Description
                        Text(
                          item.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Spacer(flex: 1),
                      ],
                    ),
                  );
                },
              ),
            ),

            // 3. Bottom Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  Row(
                    children: List.generate(
                      _items.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentIndex == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? theme.colorScheme.primary
                              : theme.disabledColor.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  // Next Button
                  ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(20),
                    ),
                    child: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingItem {
  final String title;
  final String description;
  final String lottiePath;

  OnboardingItem({
    required this.title,
    required this.description,
    required this.lottiePath,
  });
}
