import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.storefront_outlined,
      eyebrow: 'WELCOME TO OPTICART',
      title: 'Your store,\none simple space.',
      description:
          'Manage your catalog and keep your store information organized from one place.',
    ),
    _OnboardingPageData(
      icon: Icons.inventory_2_outlined,
      eyebrow: 'MANAGE YOUR CATALOG',
      title: 'Add products\nwith confidence.',
      description:
          'Publish product details, photos, pricing, and stock to the shared buyer catalog.',
    ),
    _OnboardingPageData(
      icon: Icons.local_shipping_outlined,
      eyebrow: 'KEEP ORDERS MOVING',
      title: 'Stay on top\nof every order.',
      description:
          'Review new orders, follow their status, and keep your store up to date.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) {
      widget.onComplete();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 44 : 26),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: widget.onComplete,
                      child: const Text('Skip'),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (page) => setState(() => _page = page),
                      itemBuilder: (context, index) => _OnboardingPage(
                        data: _pages[index],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: index == _page ? 24 : 8,
                        decoration: BoxDecoration(
                          color: index == _page
                              ? const Color(0xFF18866B)
                              : const Color(0xFFD6DED9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(
                        _page == _pages.length - 1
                            ? 'Get started'
                            : 'Continue',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        height: 168,
        width: 168,
        decoration: BoxDecoration(
          color: const Color(0xFFE6F3EC),
          borderRadius: BorderRadius.circular(48),
        ),
        child: Icon(data.icon, size: 78, color: const Color(0xFF18866B)),
      ),
      const SizedBox(height: 38),
      Text(
        data.eyebrow,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF18866B),
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
      const SizedBox(height: 14),
      Text(
        data.title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF1B2923),
          fontSize: 36,
          height: 1.08,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        data.description,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF75817B),
          fontSize: 16,
          height: 1.55,
        ),
      ),
    ],
  );
}
