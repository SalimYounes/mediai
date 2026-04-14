import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:lottie/lottie.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/features/consultation/data/ai_medical_service.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/core/utils/app_error_messages.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';

enum AnalyzingStatus { loading, success, error, rateLimited }

class ParticlePainter extends CustomPainter {
  final double animationValue;
  final List<Particle> particles;

  ParticlePainter({required this.animationValue, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.primaryLight.withValues(alpha: 0.3);
    for (var particle in particles) {
      final x = (particle.x + (particle.vx * animationValue * 100)) % size.width;
      final y = (particle.y + (particle.vy * animationValue * 100)) % size.height;
      canvas.drawCircle(Offset(x, y), particle.radius, paint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}

class Particle {
  double x, y, vx, vy, radius;
  Particle(this.x, this.y, this.vx, this.vy, this.radius);
}

class AnalyzingScreen extends ConsumerStatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  ConsumerState<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends ConsumerState<AnalyzingScreen> with TickerProviderStateMixin {
  bool isRequesting = false;
  int _autoRetryCount = 0;

  AnalyzingStatus _status = AnalyzingStatus.loading;
  String _errorMsg = '';
  int _countdownSecs = 0;
  Timer? _countdownTimer;

  final List<String> _messages = [
    "Analyse de vos symptômes en cours...",
    "Consultation de la base médicale...",
    "Préparation de votre diagnostic...",
    "Finalisation de l'évaluation...",
  ];
  int _msgIdx = 0;
  Timer? _msgTimer;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  late AnimationController _particleCtrl;
  List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();

    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _initParticles();

    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _fadeCtrl.forward();

    _msgTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!mounted || _status != AnalyzingStatus.loading) return;
      await _fadeCtrl.reverse();
      if (mounted) {
        setState(() => _msgIdx = (_msgIdx + 1) % _messages.length);
        await _fadeCtrl.forward();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _startAnalysis());
  }

  void _initParticles() {
    final rand = Random();
    _particles = List.generate(40, (index) => Particle(
      rand.nextDouble() * 400,
      rand.nextDouble() * 800,
      (rand.nextDouble() - 0.5) * 2,
      (rand.nextDouble() - 0.5) * 2,
      rand.nextDouble() * 3 + 1,
    ));
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    _countdownTimer?.cancel();
    _fadeCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  Future<void> _startAnalysis() async {
    if (isRequesting || !mounted) return;
    isRequesting = true;

    setState(() {
      if (_status == AnalyzingStatus.rateLimited) _status = AnalyzingStatus.loading;
      _errorMsg = '';
      _countdownSecs = 0;
    });

    try {
      final formData = ref.read(consultationFormProvider).toFormData();
      final DiagnosisResult result = await AiMedicalService().analyze(formData);

      if (!mounted) return;
      setState(() => _status = AnalyzingStatus.success);

      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) context.go('/result', extra: result);
    } on AiServiceException catch (e) {
      if (!mounted) {
        isRequesting = false;
        return;
      }
      if (e.type == AiErrorType.rateLimited) {
        if (_autoRetryCount < 3) {
          _autoRetryCount++;
          setState(() {
            _status = AnalyzingStatus.rateLimited;
            _errorMsg = AppErrorMessages.getMessage(e);
          });
          _startCountdown(30);
        } else {
          setState(() {
            _status = AnalyzingStatus.error;
            _errorMsg = AppErrorMessages.getMessage(e);
          });
        }
      } else {
        setState(() {
          _errorMsg = AppErrorMessages.getMessage(e);
          _status = AnalyzingStatus.error;
        });
      }
      isRequesting = false;
    } catch (e) {
      if (!mounted) {
        isRequesting = false;
        return;
      }
      setState(() {
        _errorMsg = AppErrorMessages.getMessage(e);
        _status = AnalyzingStatus.error;
      });
      isRequesting = false;
    }
  }

  void _retry() {
    _countdownTimer?.cancel();
    _startAnalysis();
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    setState(() => _countdownSecs = seconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _countdownSecs--);
      if (_countdownSecs <= 0) {
        t.cancel();
        _retry();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dark Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
              ),
            ),
          ),
          
          // Floating Particles
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (context, _) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: ParticlePainter(animationValue: _particleCtrl.value, particles: _particles),
            ),
          ),

          SafeArea(
            child: switch (_status) {
              AnalyzingStatus.loading => _buildLoading(),
              AnalyzingStatus.success => _buildSuccessTransition(),
              AnalyzingStatus.error => _buildError(),
              AnalyzingStatus.rateLimited => _buildLoading(),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 200,
              child: Lottie.network(
                'https://lottie.host/804d9c72-c518-4a92-afe3-c3509b53272f/gA1p5608Y5.json',
                errorBuilder: (_, __, ___) => const Icon(Icons.psychology, size: 80, color: AppColors.primaryLight),
              ),
            ),
            const SizedBox(height: 40),
            FadeTransition(
              opacity: _fadeAnim,
              child: Text(
                _status == AnalyzingStatus.rateLimited ? _errorMsg : _messages[_msgIdx],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _status == AnalyzingStatus.rateLimited 
                  ? 'Tentative $_autoRetryCount/3'
                  : 'Merci de patienter, l\'IA traite vos données.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessTransition() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded, size: 100, color: AppColors.healthy),
          SizedBox(height: 16),
          Text('Analyse terminée !',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.healthy)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 30,
                offset: const Offset(0, 10),
              )
            ]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 60)),
              const SizedBox(height: 24),
              const Text('Analyse impossible', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Text(_errorMsg, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
              const SizedBox(height: 32),
              PrimaryGradientButton(text: 'Réessayer', onPressed: _retry),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/consultation'),
                child: const Text('← Retour au formulaire', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
