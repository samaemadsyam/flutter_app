import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/onboarding_indicator.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}
// StatefulWidget عشان نقدر نتحكم في الصفحة ونغيرها
class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller;
  int _currentPage = 0;
  bool _showSplash = true;//بيحدد هل نعرض شاشة البداية (Splash) ولا لا.

  static const Color textDark = Color(0xFF131416);
  static const Color textGray = Color(0xFF54565C);
  static const Color accentBlue = Color.fromARGB(255, 0, 10, 53);

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);

    // 🟢 عرض Splash لأول مرة فقط لمدة 3 ثواني
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSplash = false; // بعد ما تخلص نخفيها
        });
      }
    });
  }

  @override
  void dispose() {// لازم نفضي الـ controller لما الشاشة تتقفل
    _controller.dispose();
    super.dispose();
  }

  void nextPage() {
    if (_currentPage < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }// لو في الصفحة الأخيرة نروح للـ WelcomeScreen
  }

  @override
  Widget build(BuildContext context) {
// 🟢 لو لسه في عرض الـ Splash
    if (_showSplash) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: Image.asset(
                  "images/image.png",
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "UpTasker",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 🟢 بعد ما الـ Splash يخلص، نعرض الـ Onboarding العادي
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            if (_currentPage >= 0 && _currentPage < 2)
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, left: 16),
                  child: TextButton(
                    onPressed: () {
                      _controller.jumpToPage(2);
                    },
                    child: const Text(
                      "Skip",
                      style: TextStyle(color: textGray, fontSize: 16),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  buildOnboarding(
                    "images/image1.jpg",
                    "Create daily routine",
                    "Create your personalized routine to stay productive",
                  ),
                  buildOnboarding(
                    "images/image2.jpg",
                    "Organize your tasks",
                    "Organize your daily tasks by adding them into categories",
                  ),
                  buildOnboarding(
                    "images/image3.jpg",
                    "Track your progress",
                    "Check your task progress and stay motivated",
                  ),
                ],
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _currentPage == 0
                        ? null
                        : () {
                            _controller.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                    child: Text(//لو في آخر صفحة → زر Next بيتغير لـ Get Started.
                      "Back",
                      style: TextStyle(
                        color:
                            _currentPage == 0 ? Colors.grey : accentBlue,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: nextPage,
                    child: Text(
                      _currentPage == 2 ? "Get Started" : "Next",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOnboarding(String asset, String title, [String? subtitle]) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [//صورة مدورة.
        ClipOval(
          child: Image.asset(
            asset,
            width: 200,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 24),

        //  المؤشر في النص بين الصورة والكلام
        OnboardingIndicator(
          itemCount: 3,
          currentIndex: _currentPage,
          activeColor: accentBlue,
          inactiveColor: textGray,
        ),
        const SizedBox(height: 24),// النص
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: textGray),
            ),
          ),
        ]
      ],
    );
  }
}
