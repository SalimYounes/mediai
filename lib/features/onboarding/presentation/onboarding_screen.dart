import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  double _pageOffset = 0.0;
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'lottie': 'https://lottie.host/5a0c102a-45c1-40be-bd75-80f0896025cc/m7ZJ7A2ySt.json', // Doctor/Medical
      'colors': const [Color(0xFF0D7377), Color(0xFF14FFEC)],
      'title': 'Symptômes sous la loupe',
      'desc': 'Décrivez ce que vous ressentez de manière naturelle et précise.',
    },
    {
      'lottie': 'https://lottie.host/804d9c72-c518-4a92-afe3-c3509b53272f/gA1p5608Y5.json', // AI/Tech
      'colors': const [Color(0xFF1A1A2E), Color(0xFF16213E)],
      'title': 'Analyse Intelligente',
      'desc': 'Notre technologie d\'I.A. médicale évalue votre situation instantanément.',
    },
    {
      'lottie': 'https://lottie.host/fd969cd2-d3ba-4e96-a19e-e818aaab40eb/i3r5sE9QJ9.json', // Heart/Health
      'colors': const [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
      'title': 'Votre Santé d\'Abord',
      'desc': 'Recevez des recommandations claires et adaptez vos habitudes.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _pageOffset = _pageController.page ?? 0;
        _currentPage = _pageOffset.round();
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onFinish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _GlassButton(
              onPressed: _onFinish,
              child: const Text('Passer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Parallax Backgrounds
          for (int i = 0; i < _pages.length; i++)
            Positioned.fill(
              child: Opacity(
                opacity: (1 - (_pageOffset - i).abs()).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _pages[i]['colors'],
                    ),
                  ),
                ),
              ),
            ),
            
          // Main Content
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              // Calculate parallax offset for content
              // When this page is active, offset is 0. 
              final relativeOffset = (index - _pageOffset);
              return _buildPage(_pages[index], relativeOffset);
            },
          ),

          // Bottom Controls
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    _pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 8),
                      height: 8,
                      width: _currentPage == index ? 24 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? Colors.white : Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                _currentPage == _pages.length - 1
                    ? _GlassButton(
                        onPressed: _onFinish,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: const Row(
                          children: [
                            Text('Commencer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                      )
                    : _GlassButton(
                        onPressed: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> page, double relativeOffset) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: Offset(relativeOffset * 150, 0),
            child: SizedBox(
              height: 280,
              child: Lottie.network(
                page['lottie'],
                fit: BoxFit.contain,
                errorBuilder: (context, error, stack) => Icon(Icons.animation, size: 100, color: Colors.white.withValues(alpha: 0.5)),
              ),
            ),
          ),
          const SizedBox(height: 60),
          Transform.translate(
            offset: Offset(relativeOffset * 50, 0),
            child: Text(
              page['title'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Transform.translate(
            offset: Offset(relativeOffset * 100, 0),
            child: Text(
              page['desc'],
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 80), // Padding for bottom controls
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry padding;

  const _GlassButton({
    required this.child,
    required this.onPressed,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.white.withValues(alpha: 0.2),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
