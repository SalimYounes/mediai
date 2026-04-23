import 'dart:async';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/profile/providers/profile_provider.dart';
import 'package:mediai/features/weight/presentation/widgets/bmi_gauge.dart';
import 'package:mediai/features/weight/providers/weight_provider.dart';

class TabAujourdhui extends ConsumerStatefulWidget {
  const TabAujourdhui({super.key});

  @override
  ConsumerState<TabAujourdhui> createState() => _TabAujState();
}

class _TabAujState extends ConsumerState<TabAujourdhui> {
  late FixedExtentScrollController _scrollCtrl;
  late ConfettiController _confettiCtrl;

  // Weight range: 30.0 – 200.0 kg in 0.5 steps
  static const double _min = 30.0;
  static const double _max = 200.0;
  static const double _step = 0.5;
  static final List<double> _weights = List.generate(
    ((_max - _min) / _step).round() + 1,
    (i) => _min + i * _step,
  );

  @override
  void initState() {
    super.initState();
    _confettiCtrl =
        ConfettiController(duration: const Duration(seconds: 3));

    final initial = ref.read(selectedWeightProvider);
    final idx = _weightToIndex(initial);
    _scrollCtrl = FixedExtentScrollController(initialItem: idx);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  int _weightToIndex(double w) =>
      ((w.clamp(_min, _max) - _min) / _step).round();

  double _calcBmi(double weight) {
    final h = (ref.read(profileProvider).height ?? 170.0) / 100;
    return weight / (h * h);
  }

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

  Future<void> _save() async {
    unawaited(HapticFeedback.mediumImpact());
    final saved = await ref.read(weightSaveProvider.notifier).saveCurrentWeight();
    if (saved && mounted) {
      final milestone = ref.read(weightMilestoneProvider);
      if (milestone) {
        _confettiCtrl.play();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedWeight = ref.watch(selectedWeightProvider);
    final bmi = _calcBmi(selectedWeight);
    final bmiColor = _bmiColor(bmi);
    final saveStatus = ref.watch(weightSaveProvider);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Main scrollable content
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 180),
          child: Column(
            children: [
              // ── Weight Picker Card ─────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D7377), Color(0xFF0AB5B5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D7377).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                child: Column(
                  children: [
                    const Text(
                      'Mon poids aujourd\'hui',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 20),

                    // Picker wheel
                    SizedBox(
                      height: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Selection highlight
                          Container(
                            height: 54,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          ListWheelScrollView.useDelegate(
                            controller: _scrollCtrl,
                            itemExtent: 54,
                            perspective: 0.003,
                            diameterRatio: 1.4,
                            magnification: 1.3,
                            useMagnifier: true,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (index) {
                              unawaited(HapticFeedback.selectionClick());
                              ref
                                  .read(selectedWeightProvider.notifier)
                                  .state = _weights[index];
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: _weights.length,
                              builder: (context, index) {
                                final isSelected =
                                    _weightToIndex(selectedWeight) == index;
                                return Center(
                                  child: Text(
                                    '${_weights[index].toStringAsFixed(1)} kg',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.4),
                                      fontSize: isSelected ? 26 : 18,
                                      fontWeight: isSelected
                                          ? FontWeight.w900
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── BMI Card ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text('Indice de Masse Corporelle',
                        style: TextStyle(
                            color: Color(0xFF546E7A),
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: bmi),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (ctx, val, _) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 400),
                            style: TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w900,
                              color: bmiColor,
                            ),
                            child: Text(val.toStringAsFixed(1)),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8, left: 4),
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 400),
                              style: TextStyle(
                                  fontSize: 16,
                                  color: bmiColor,
                                  fontWeight: FontWeight.w600),
                              child: Text(_bmiLabel(bmi)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BmiGauge(bmi: bmi),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Today's entry info ─────────────────────────────────────
              Consumer(builder: (context, ref, _) {
                final today = ref.watch(todayWeightEntryProvider);
                if (today == null) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF0D7377), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Enregistré aujourd\'hui : ${today.weight.toStringAsFixed(1)} kg — IMC ${today.bmi.toStringAsFixed(1)}',
                        style: const TextStyle(
                            color: Color(0xFF0D7377),
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        // ── Save Button (floating) ──────────────────────────────────────
        Positioned(
          bottom: 110,
          left: 20,
          right: 20,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              child: child,
            ),
            child: switch (saveStatus) {
              WeightSaveStatus.success => _buildSuccessButton(),
              WeightSaveStatus.saving => _buildLoadingButton(),
              _ => _buildSaveButton(),
            },
          ),
        ),

        // ── Confetti ──────────────────────────────────────────────────
        ConfettiWidget(
          confettiController: _confettiCtrl,
          blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 30,
          gravity: 0.3,
          colors: const [
            Color(0xFF0D7377),
            Color(0xFF22C55E),
            Color(0xFFF97316),
            Color(0xFF3B82F6),
            Colors.purple,
            Colors.pink,
          ],
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      key: const ValueKey('save'),
      onTap: _save,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D7377), Color(0xFF0AB5B5)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D7377).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'Enregistrer mon poids',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingButton() {
    return Container(
      key: const ValueKey('loading'),
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
              strokeWidth: 2.5, color: Color(0xFF0D7377)),
        ),
      ),
    );
  }

  Widget _buildSuccessButton() {
    return Container(
      key: const ValueKey('success'),
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text('Enregistré !',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
