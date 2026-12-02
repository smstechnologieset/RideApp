import 'package:flutter/material.dart';

import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';

class ProOnboardingScreen extends StatefulWidget {
  const ProOnboardingScreen({super.key});

  @override
  State<ProOnboardingScreen> createState() => _ProOnboardingScreenState();
}

class _ProOnboardingScreenState extends State<ProOnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _slides = [
    (
      image: 'assets/images/places/city.webp',
      fit: BoxFit.cover,
      badge: 'PARTNER WORKSPACE',
      title: 'Drive and deliver\nacross Addis Ababa',
      subtitle:
          'Car partners take rides, food and packages. Motorbike and bicycle couriers deliver food and packages.',
    ),
    (
      image: 'assets/images/food/restaurant_front.jpg',
      fit: BoxFit.cover,
      badge: 'RESTAURANT WORKSPACE',
      title: 'Every kitchen order,\nin one clear board',
      subtitle:
          'Accept orders, manage prep stages from Submitted to Delivered, update your menu and track weekly earnings.',
    ),
    (
      image: 'assets/images/vehicles/standard.webp',
      fit: BoxFit.cover,
      badge: 'PREPAID CREDIT & CHAPA',
      title: 'Top up once,\nearn on every trip',
      subtitle:
          'Keep prepaid credit above ETB 50 to go online. Cash commissions draw from credit; Chapa fees withhold from payout.',
    ),
  ];

  void _continueToRole() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const RoleChooserScreen()),
    );
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _continueToRole();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            TextButton(onPressed: _continueToRole, child: const Text('Skip')),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _slides.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return LayoutBuilder(
                      builder: (context, size) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: ColoredBox(
                                color: ProColors.primarySoft,
                                child: ProPhoto(
                                  slide.image,
                                  width: double.infinity,
                                  height: (size.maxHeight * .46).clamp(150, 250),
                                  fit: slide.fit,
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            Text(
                              slide.badge,
                              style: const TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                color: ProColors.primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.6,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: ProColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: index == _index ? 24 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: index == _index
                                ? ProColors.primary
                                : ProColors.line,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _next,
                      child: Text(
                        _index == _slides.length - 1
                            ? 'Get Started'
                            : 'Continue',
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
