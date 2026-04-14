import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';
import 'package:mediai/shared/widgets/premium_card.dart';
import 'package:mediai/shared/widgets/animations.dart';

class PulsingUrgencyHeader extends StatefulWidget {
  final DiagnosisResult diagnosis;
  final Color color;
  final DateTime date;

  const PulsingUrgencyHeader({super.key, required this.diagnosis, required this.color, required this.date});

  @override
  State<PulsingUrgencyHeader> createState() => _PulsingUrgencyHeaderState();
}

class _PulsingUrgencyHeaderState extends State<PulsingUrgencyHeader> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.color.withValues(alpha: 0.1),
                widget.color.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.2 + (_pulseCtrl.value * 0.3)),
              width: 2 + (_pulseCtrl.value * 2),
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.1 + (_pulseCtrl.value * 0.1)),
                blurRadius: 20 * _pulseCtrl.value,
                spreadRadius: 5 * _pulseCtrl.value,
              ),
            ]
          ),
          child: Column(
            children: [
              Icon(Icons.health_and_safety_rounded, color: widget.color, size: 60),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  widget.diagnosis.urgencyLevel.toUpperCase(),
                  style: TextStyle(fontWeight: FontWeight.w900, color: widget.color, letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Niveau d\'urgence estimé',
                style: TextStyle(color: widget.color.withValues(alpha: 0.8), fontSize: 14),
              ),
              const SizedBox(height: 8),
               Text(DateFormatter.full(widget.date.toIso8601String()),
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        );
      },
    );
  }
}

class ResultScreen extends ConsumerStatefulWidget {
  final DiagnosisResult diagnosis;
  final bool isSaved;
  final DateTime? savedAt;

  const ResultScreen({
    super.key, 
    required this.diagnosis,
    this.isSaved = false,
    this.savedAt,
  });

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  late bool _saved;
  bool _saving = false;

  DiagnosisResult get diagnosis => widget.diagnosis;

  @override
  void initState() {
    super.initState();
    _saved = widget.isSaved;
  }

  Future<void> _save() async {
    if (_saved || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(consultationFormProvider.notifier).saveResult(diagnosis);
      if (mounted) {
        setState(() { _saved = true; _saving = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rapport sauvegardé avec succès !'), backgroundColor: AppColors.healthy),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _share() {
    final buf = StringBuffer()
      ..writeln('=== MediAI Pro — Rapport ===\n')
      ..writeln('Urgence : ${diagnosis.urgencyLevel.toUpperCase()}')
      ..writeln('\n${diagnosis.summary}');
    Share.share(buf.toString(), subject: 'Mon rapport santé');
  }

  Color get _urgencyColor => AppColors.urgencyColor(diagnosis.urgencyLevel);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapport IA'),
        actions: [
          IconButton(icon: const Icon(Icons.share_rounded), onPressed: _share),
        ],
      ),
      body: StaggeredList(
        padding: const EdgeInsets.all(24),
        children: [
          PulsingUrgencyHeader(
            diagnosis: diagnosis,
            color: _urgencyColor,
            date: widget.savedAt ?? DateTime.now(),
          ),
          const SizedBox(height: 24),
          
          PremiumCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.analytics_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Évaluation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(diagnosis.summary, style: const TextStyle(height: 1.6, fontSize: 15, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (diagnosis.identifiedSymptoms.isNotEmpty) ...[
            PremiumCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: _urgencyColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Icons.monitor_heart_rounded, color: _urgencyColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text('Symptômes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: diagnosis.identifiedSymptoms.map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _urgencyColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _urgencyColor.withValues(alpha: 0.2)),
                      ),
                      child: Text(s, style: TextStyle(color: _urgencyColor, fontWeight: FontWeight.w600, fontSize: 13)),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (diagnosis.possibleCauses.isNotEmpty) ...[
            PremiumCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: _urgencyColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Icons.biotech_rounded, color: _urgencyColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text('Causes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...diagnosis.possibleCauses.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: _urgencyColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                          child: Text(c.probability, style: TextStyle(color: _urgencyColor, fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              if (c.description.isNotEmpty)
                                Text(c.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (diagnosis.recommendations.isNotEmpty) ...[
            PremiumCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.healthy.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.task_alt_rounded, color: AppColors.healthy, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text('Recommandations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...diagnosis.recommendations.asMap().entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24, height: 24,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                          child: Text('${entry.key + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(entry.value, style: const TextStyle(height: 1.5, color: AppColors.textPrimary))),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (diagnosis.specialists.isNotEmpty) ...[
            PremiumCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.person_search_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text('Spécialistes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...diagnosis.specialists.map((spec) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.medical_information, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(child: Text(spec, style: const TextStyle(fontWeight: FontWeight.bold))),
                        TextButton(onPressed: (){}, child: const Text('Trouver', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.moderate.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.moderate.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.moderate, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    diagnosis.disclaimer.isNotEmpty ? diagnosis.disclaimer : 'Ce rapport est informatif uniquement et ne remplace pas un avis professionnel.',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          if (!_saved)
            PrimaryGradientButton(
              text: 'Sauvegarder',
              icon: Icons.save_rounded,
              isLoading: _saving,
              onPressed: _save,
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Nouvelle analyse', style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () {
              ref.read(consultationFormProvider.notifier).reset();
              context.go('/consultation');
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      )
    );
  }
}
