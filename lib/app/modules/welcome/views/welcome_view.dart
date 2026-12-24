import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/welcome_controller.dart';
import 'package:krishikarobar/common/widgets/three_dot_loader.dart';

class WelcomeView extends GetView<WelcomeController> {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('app_name'.tr),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [_LanguageSelector()],
      ),
      body: Stack(
        children: [
          // Shared Background Image with dark overlay
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/AppBackground.jpeg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken),
              ),
            ),
          ),
          // Welcome Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Center(
                  child: Image.asset(
                    'assets/logos/KrishiKarobar logo.png',
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'welcome_title'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: SizedBox(
                    width: 280,
                    child: Text(
                      'welcome_subtitle'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight(300),
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom section with Get Started button and progress dots
          Obx(() {
            final isProcessing = controller.isProcessing;
            return Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Get Started button with arrow or loading indicator
                    SizedBox(
                      height: 50,
                      child: isProcessing
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Three-dot loading animation on the left side
                                const ThreeDotLoader(
                                  size: 20,
                                  duration: Duration(milliseconds: 1200),
                                ),
                                const SizedBox(width: 16),
                                // Loading text
                                Text(
                                  'loading'.tr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            )
                          : ElevatedButton.icon(
                              onPressed: () {
                                controller.handleGetStarted();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 12,
                                ),
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              label: Text(
                                'get_started'.tr,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward_ios, size: 23),
                              iconAlignment: IconAlignment.end,
                            ),
                    ),
                    const SizedBox(height: 14),
                    // Progress dots at bottom center
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatusDot(!isProcessing),
                        const SizedBox(width: 8),
                        _buildStatusDot(isProcessing),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatusDot(bool isActive) {
    return Container(
      width: isActive ? 24 : 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? const Color(0xFF2E7D32) : Colors.grey.shade300,
      ),
    );
  }
}

/// Language Selector widget - extracted to avoid Obx issues inside AppBar
class _LanguageSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WelcomeController>();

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
