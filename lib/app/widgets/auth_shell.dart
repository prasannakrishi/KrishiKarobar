import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/welcome/controllers/welcome_controller.dart';

/// A shared authentication shell that provides a common background
/// and manages page transitions between Welcome, Login, and Signup steps.
///
/// Usage: Place one AuthShell in the route, then navigate between pages
/// using the AuthShellController which handles horizontal slide transitions.
class AuthShell extends StatelessWidget {
  final Widget child;
  final bool showBackground;

  const AuthShell({super.key, required this.child, this.showBackground = true});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Shared Background Image
        if (showBackground)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/AppBackground.jpeg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        // Child content (can have its own background overlay)
        child,
      ],
    );
  }
}

/// Auth pages that can use the shared shell
class AuthPage extends StatelessWidget {
  final Widget body;
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool showLanguageSelector;

  const AuthPage({
    super.key,
    required this.body,
    required this.title,
    this.actions,
    this.showBackButton = false,
    this.showLanguageSelector = true,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WelcomeController>();

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          // AppBar
          AppBar(
            title: Text(title),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: showBackButton
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      // Go back to previous page
                      Get.back();
                    },
                  )
                : null,
            actions:
                actions ??
                (showLanguageSelector
                    ? [_buildLanguageSelector(controller)]
                    : null),
          ),
          // Body
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Language Selector widget - extracted to avoid Obx issues inside AppBar
  Widget _buildLanguageSelector(WelcomeController controller) {
    return Obx(() {
      final isNepaliLocale =
          controller.currentLocale.value.languageCode == 'ne';
      return Container(
        margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.6),
            width: 1.2,
          ),
        ),
        child: PopupMenuButton<Locale>(
          tooltip: 'language'.tr,
          offset: const Offset(0, 42),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isNepaliLocale ? 'नेपा' : 'EN',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_drop_down,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
          onSelected: (locale) {
            controller.changeLanguage(
              locale.languageCode,
              locale.countryCode ?? '',
            );
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: const Locale('en', 'US'),
              child: _LanguageMenuItem(
                isNepali: false,
                isCurrent: controller.currentLocale.value.languageCode == 'en',
              ),
            ),
            PopupMenuItem(
              value: const Locale('ne', 'NP'),
              child: _LanguageMenuItem(
                isNepali: true,
                isCurrent: controller.currentLocale.value.languageCode == 'ne',
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// AuthShellController manages page transitions within the auth shell
class AuthShellController extends GetxController {
  /// Pages: 0 = Welcome, 1 = Login, 2 = Signup (Step 1), 3 = Signup (Step 2), 4 = Signup (Step 3)
  final _currentPage = RxInt(0);
  late final PageController _pageController;

  int get currentPage => _currentPage.value;
  PageController get pageController => _pageController;

  static AuthShellController get instance => Get.find<AuthShellController>();

  @override
  void onInit() {
    super.onInit();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void onClose() {
    _pageController.dispose();
    super.onClose();
  }

  void goToWelcome() {
    _currentPage.value = 0;
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void goToLogin() {
    _currentPage.value = 1;
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void goToSignup(int step) {
    if (step < 1 || step > 3) return;
    _currentPage.value = 1 + step;
    _pageController.animateToPage(
      1 + step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void goBack() {
    if (_currentPage.value > 0) {
      _currentPage.value = _currentPage.value - 1;
      _pageController.animateToPage(
        _currentPage.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
}

class _LanguageMenuItem extends StatelessWidget {
  final bool isNepali;
  final bool isCurrent;

  const _LanguageMenuItem({required this.isNepali, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          isNepali ? 'नेपा' : 'EN',
          style: TextStyle(
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? const Color(0xFF2E7D32) : Colors.black87,
          ),
        ),
        const SizedBox(width: 8),
        Text(isNepali ? 'nepali'.tr : 'english'.tr),
      ],
    );
  }
}
