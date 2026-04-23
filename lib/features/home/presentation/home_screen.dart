import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:mediai/features/profile/providers/profile_provider.dart';
import 'package:mediai/shared/widgets/premium_card.dart';
import 'package:mediai/shared/widgets/urgency_badge.dart';
import 'package:mediai/features/health_score/providers/health_score_provider.dart';
import 'package:mediai/features/consultation/domain/models/consultation_model.dart';
import 'package:mediai/shared/widgets/animations.dart';
import 'package:mediai/features/weight/providers/weight_provider.dart';

class WaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(size.width / 4, size.height - 80, size.width / 2, size.height - 40);
    path.quadraticBezierTo(size.width * 3 / 4, size.height, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class CountUpText extends ImplicitlyAnimatedWidget {
  final int value;
  final TextStyle? style;

  const CountUpText({
    super.key,
    required this.value,
    this.style,
    super.duration = const Duration(seconds: 1),
  }) : super(curve: Curves.easeOutCubic);

  @override
  ImplicitlyAnimatedWidgetState<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends ImplicitlyAnimatedWidgetState<CountUpText> {
  IntTween? _count;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _count = visitor(
      _count,
      widget.value,
      (dynamic value) => IntTween(begin: value as int),
    ) as IntTween?;
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _count?.evaluate(animation).toString() ?? '0',
      style: widget.style,
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final historyAsync = ref.watch(historyProvider);
    final recentAsync = ref.watch(recentConsultationsProvider);
    final todayScore = ref.watch(todayHealthScoreProvider);
    final greeting = DateFormatter.greeting();
    final String name = profile.name.isNotEmpty ? profile.name : 'vous';
    
    int totalConsults = 0;
    historyAsync.whenData((data) => totalConsults = data.length);

    return Scaffold(
      body: StaggeredList(
        padding: EdgeInsets.zero,
        children: [
          // ── Gradient Wave Header ─────────────────────────────────────────
          ClipPath(
            clipper: WaveHeaderClipper(),
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              padding: const EdgeInsets.only(bottom: 60),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            child: Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.emergency_rounded, color: Colors.white),
                            onPressed: () => context.push('/emergency'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined, color: Colors.white),
                            onPressed: () => context.push('/settings'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('$greeting, $name',
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Prêt pour votre évaluation santé ?',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick Stats Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      _StatCard(
                        icon: Icons.history_rounded,
                        color: AppColors.primary,
                        title: 'Consultations',
                        value: totalConsults,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        icon: Icons.favorite_rounded,
                        color: AppColors.urgent,
                        title: 'Score Santé',
                        value: todayScore?.score ?? 0,
                      ),
                      const SizedBox(width: 12),
                      const _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.moderate,
                        title: 'Jours Actif',
                        value: 5, // Mock streak
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Health tip
                const _HealthTipCard(),
                const SizedBox(height: 32),

                // Quick actions Grid
                _buildSectionTitle(context, 'Actions rapides'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.add_rounded,
                        title: 'Nouvelle',
                        subtitle: 'Consultation IA',
                        color: AppColors.primary,
                        onTap: () => context.go('/consultation'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.chat_bubble_rounded,
                        title: 'Discuter',
                        subtitle: 'Avec Dr. MediAI',
                        color: Colors.purple,
                        onTap: () => context.go('/chat'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.pie_chart_rounded,
                        title: 'Bilan',
                        subtitle: 'Mon score',
                        color: AppColors.urgent,
                        onTap: () => context.push('/health_score'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.alarm_rounded,
                        title: 'Rappels',
                        subtitle: 'Médicaments',
                        color: AppColors.moderate,
                        onTap: () => context.push('/reminders'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Weight Tracking shortcut card
                _buildSectionTitle(context, 'Suivi Poids & IMC'),
                const SizedBox(height: 12),
                const _WeightTrackingCard(),

                const SizedBox(height: 32),

                // Recent consultations
                _buildSectionHeader(
                  context,
                  'Dernières analyses',
                  onSeeAll: () => context.go('/history'),
                ),
                const SizedBox(height: 16),
                recentAsync.when(
                  data: (list) {
                    if (list.isEmpty) {
                      return _EmptyRecent(onTap: () => context.go('/consultation'));
                    }
                    return Column(
                      children: list.map((c) => _RecentItemCard(consultation: c)).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 120), // padding for FAB/navbar
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/consultation'),
        backgroundColor: Colors.transparent, // Replaced by container
        elevation: 0,
        hoverElevation: 0,
        focusElevation: 0,
        highlightElevation: 0,
        label: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
               BoxShadow(
                 color: AppColors.primary.withValues(alpha: 0.3),
                 blurRadius: 10,
                 offset: const Offset(0, 4),
               ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: const Row(
            children: [
               Icon(Icons.add_rounded, color: Colors.white),
               SizedBox(width: 8),
               Text('Consulter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold));
  }

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll, 
            child: const Row(
              children: [
                Text('Voir tout', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
              ],
            )
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final int value;

  const _StatCard({required this.icon, required this.color, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CountUpText(value: value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.8), color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _HealthTipCard extends StatelessWidget {
  const _HealthTipCard();

  static const _tips = [
    'Buvez au moins 1,5 L d\'eau par jour.',
    'Marchez 30 minutes chaque jour.',
    'Dormez 7 à 8 heures par nuit.',
    'Mangez 5 portions de fruits et légumes.',
    'Faites des pauses loin des écrans.',
    'Pratiquez une activité relaxante quotidienne.',
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().day % _tips.length];
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 80,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 22),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 16, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Conseil santé du jour', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(tip, style: const TextStyle(fontSize: 14, height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyRecent({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), shape: BoxShape.circle),
            child: const Icon(Icons.medical_information_rounded, size: 60, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          const Text('Aucune consultation', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Démarrez votre première analyse !', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}

class _RecentItemCard extends StatelessWidget {
  final ConsultationModel consultation;
  const _RecentItemCard({required this.consultation});

  @override
  Widget build(BuildContext context) {
    DiagnosisResult? result;
    try {
      result = DiagnosisResult.fromJson(jsonDecode(consultation.resultJson) as Map<String, dynamic>);
    } catch (_) {}

    final urgencyColor = AppColors.urgencyColor(consultation.urgencyLevel);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: PremiumCard(
        onTap: () {
          if (result != null) {
            context.push('/history/${consultation.id}', extra: {
              'diagnosis': result,
              'savedAt': consultation.createdAt,
            });
          }
        },
        padding: EdgeInsets.zero,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: urgencyColor,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormatter.relative(consultation.createdAt),
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              consultation.symptomsText,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            UrgencyBadge(urgencyLevel: consultation.urgencyLevel),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Weight Tracking shortcut card ─────────────────────────────────────────────
class _WeightTrackingCard extends ConsumerWidget {
  const _WeightTrackingCard();

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return const Color(0xFF3B82F6);
    if (bmi < 25.0) return const Color(0xFF22C55E);
    if (bmi < 30.0) return const Color(0xFFF97316);
    return const Color(0xFFEF4444);
  }

  String _bmiLabel(double bmi) {
    if (bmi < 18.5) return 'Insuffisant';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Surpoids';
    return 'Obèse';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayEntry = ref.watch(todayWeightEntryProvider);
    final goalAsync = ref.watch(weightGoalProvider);
    final goal = goalAsync.valueOrNull;

    if (todayEntry == null) {
      // No entry today — prompt
      return PremiumCard(
        onTap: () => context.push('/weight'),
        padding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D7377), Color(0xFF0AB5B5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.monitor_weight_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enregistrez votre poids du jour',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tapez pour ouvrir le suivi poids',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add_rounded,
                    color: Colors.white, size: 22),
              ),
            ],
          ),
        ),
      );
    }

    // Has today's entry
    final bmiColor = _bmiColor(todayEntry.bmi);
    final progress = goal?.progressFraction(todayEntry.weight) ?? 0.0;

    return PremiumCard(
      onTap: () => context.push('/weight'),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0D7377).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.monitor_weight_rounded,
                color: Color(0xFF0D7377), size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${todayEntry.weight.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: Color(0xFF1C2B2B)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: bmiColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'IMC ${todayEntry.bmi.toStringAsFixed(1)} · ${_bmiLabel(todayEntry.bmi)}',
                        style: TextStyle(
                            color: bmiColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                if (goal != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor:
                          const Color(0xFF0D7377).withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF0D7377)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress * 100).round()}% vers l\'objectif',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF546E7A)),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF0D7377), size: 20),
        ],
      ),
    );
  }
}
