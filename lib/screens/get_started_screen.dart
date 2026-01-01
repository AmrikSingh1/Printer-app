import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:printer_app/screens/home_screen.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _controller = PageController();
  int _pageIndex = 0;

  void _navigateToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (index) => setState(() => _pageIndex = index),
              itemBuilder: (context, index) {
                final page = _pages[index];
                return OnboardingPage(
                  data: page,
                  onGetStarted: () => _navigateToHome(context),
                  isLast: index == _pages.length - 1,
                  onNext: index < _pages.length - 1
                      ? () => _controller.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOut,
                        )
                      : null,
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 32,
              child: _DotsIndicator(
                currentIndex: _pageIndex,
                total: _pages.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPageData {
  const OnboardingPageData({
    required this.backgroundAsset,
    required this.title,
    required this.description,
    required this.imageVerticalOffset,
  });

  final String backgroundAsset;
  final String title;
  final String description;
  final double imageVerticalOffset;
}

const _pages = [
  OnboardingPageData(
    backgroundAsset: 'assets/images/onboarding_bg_1.png',
    title: 'Make your printing more smart with Smart App',
    description:
        'Scan, print or convert your document into printable form and get smart at your best!',
    imageVerticalOffset: -40,
  ),
  OnboardingPageData(
    backgroundAsset: 'assets/images/onboarding_bg_2.png',
    title: 'Scan and Print conveniently',
    description:
        'Capture pics, hardcopies, documents and print from your phone',
    imageVerticalOffset: -20,
  ),
  OnboardingPageData(
    backgroundAsset: 'assets/images/onboarding_bg_3.png',
    title: 'Compatible with Wifi Printers',
    description: 'Print your documents and photos wirelessly and smartly',
    imageVerticalOffset: -60,
  ),
];

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.data,
    required this.onGetStarted,
    required this.isLast,
    this.onNext,
  });

  final OnboardingPageData data;
  final VoidCallback onGetStarted;
  final bool isLast;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(color: Colors.white),
          ),
        ),
        Positioned(
          top: data.imageVerticalOffset,
          left: 0,
          right: 0,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            child: Image.asset(
              data.backgroundAsset,
              height: size.height * 0.62,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: size.height * 0.25,
          child: IgnorePointer(
            child: Container(
              height: size.height * 0.35,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(255, 255, 255, 0),
                    Color.fromRGBO(255, 255, 255, 0.92),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Container(
              height: size.height * 0.35,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.fromRGBO(255, 255, 255, 0), Colors.white],
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: minWidth(size.width),
                  child: Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      height: 1.33,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: minWidth(size.width, factor: 0.85),
                  child: Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF676565),
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                if (isLast)
                  _PrimaryButton(label: 'Get Started', onTap: onGetStarted)
                else
                  Center(
                    child: GestureDetector(
                      onTap: onNext,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF5874FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  double minWidth(double width, {double factor = 0.9}) {
    return width > 430 ? 430 * factor : width * factor;
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 273, minHeight: 55),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF5874FF), Color(0xFF7787D4)],
          ),
          border: Border.all(color: const Color(0xFF4C6AFF)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.currentIndex, required this.total});

  final int currentIndex;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: index == currentIndex
                ? const Color(0xFF3A52C9)
                : const Color(0xFFCDCDCD),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
