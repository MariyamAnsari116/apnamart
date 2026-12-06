import 'package:flutter/material.dart';
import '../../models/onboarding_item.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../components/custom_buttons.dart';
import '../widgets/onboarding_card.dart';
import '../widgets/onboarding_dots.dart';

// 3 pages that show what the app does. The user swipes or taps Next.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  PageController pageController = PageController();
  int currentPage = 0;
  List<OnboardingItem> pages = OnboardingItem.items;

  void openWelcome() {
    Navigator.pushReplacementNamed(context, AppRoutes.welcome);
  }

  void nextPage() {
    if (currentPage == pages.length - 1) {
      openWelcome(); // last page// current page is the index value, 0,1,2, page.lenth is 3 the total number of pages
    } else {
      pageController.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isLastPage = currentPage == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              // Skip button (hidden on the last page)
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 30,
                  child: isLastPage
                      ? null
                      : InkWell(
                          onTap: openWelcome,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Text('Skip', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),

              // the cards (swipe left and right)
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return OnboardingCard(item: pages[index]);
                  },
                ),
              ),
              const SizedBox(height: 18),
              OnboardingDots(count: pages.length, current: currentPage),
              const SizedBox(height: 22),

              Text(
                pages[currentPage].title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  pages[currentPage].subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.45),
                ),
              ),
              const SizedBox(height: 28),
              CustomButton(label: isLastPage ? 'Get started' : 'Next', onPressed: nextPage),
            ],
          ),
        ),
      ),
    );
  }
}
