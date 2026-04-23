import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mediai/features/weight/domain/models/weight_goal.dart';
import 'package:mediai/features/weight/presentation/widgets/ai_analysis_card.dart';
import 'package:mediai/features/weight/presentation/widgets/circular_progress_painter.dart';
import 'package:mediai/features/weight/providers/weight_provider.dart';

class TabObjectif extends ConsumerStatefulWidget {
  const TabObjectif({super.key});

  @override
  ConsumerState<TabObjectif> createState() => _TabObjectifState();
}

class _TabObjectifState extends ConsumerState<TabObjectif> {
  final _targetWeightCtrl = TextEditingController();
  DateTime _targetDate = DateTime.now().add(const Duration(days: 90));
  bool _editing = false;

  @override
  void dispose() {
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF0D7377)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _saveGoal(double currentWeight) async {
    final raw = _targetWeightCtrl.text.trim().replaceAll(',', '.');
    final target = double.tryParse(raw);
    if (target == null || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez saisir un poids valide')));
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    final fmt = DateFormat('yyyy-MM-dd');
    final goal = WeightGoal(
      targetWeight: target,
      startWeight: currentWeight,
      startDate: fmt.format(DateTime.now()),
      targetDate: fmt.format(_targetDate),
    );
    await ref.read(weightGoalNotifierProvider).saveGoal(goal);
    setState(() => _editing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Objectif enregistré !'),
          backgroundColor: Color(0xFF22C55E),
        ),
      );
    }
  }

  String _motivationalMessage(double progress) {
    if (progress >= 1.0) return '🏆 Félicitations ! Vous avez atteint votre objectif !';
    if (progress >= 0.75) return '🔥 Presque là ! Continuez, vous y êtes presque !';
    if (progress >= 0.5) return '💪 Excellent travail ! Vous êtes à mi-chemin !';
    if (progress >= 0.25) return '👍 Bon début ! Restez motivé(e), vous progressez bien.';
    return '🌱 Chaque pas compte. Commencez dès aujourd\'hui !';
  }

  @override
  Widget build(BuildContext context) {
    final currentWeight = ref.watch(selectedWeightProvider);
    final goalAsync = ref.watch(weightGoalProvider);
    final aiState = ref.watch(weightAiProvider);
    // ignore: unused_local_variable — kept for future profile-driven personalisation
    // final profile = ref.watch(profileProvider);

    final goal = goalAsync.valueOrNull;
    final progress = goal?.progressFraction(currentWeight) ?? 0.0;
    final daysLeft = goal != null
        ? DateTime.parse(goal.targetDate)
            .difference(DateTime.now())
            .inDays
        : 0;
    final weeksLeft = goal?.weeksRemaining() ?? 0;
    final dailyChange = goal?.dailyChangeNeeded(currentWeight) ?? 0.0;
    final kgToGo = goal != null
        ? (goal.targetWeight - currentWeight).abs()
        : 0.0;
    // Rough calorie adjustment: 1 kg ≈ 7700 kcal
    final calAdjust = dailyChange != 0
        ? (dailyChange * 7700 / 7).round().abs()
        : 0;
    final isLosing = goal != null && currentWeight > goal.targetWeight;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Circular progress ───────────────────────────────────────
          Center(
            child: AnimatedCircularProgress(
              progress: progress,
              size: 200,
              centerChild: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress * 100),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (ctx, v, _) => Text(
                      '${v.round()}%',
                      style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0D7377)),
                    ),
                  ),
                  const Text('objectif',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF546E7A),
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Motivational message
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Text(
                _motivationalMessage(progress),
                key: ValueKey(progress),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0D7377)),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Goal editor ──────────────────────────────────────────────
          _GoalEditorCard(
            goal: goal,
            currentWeight: currentWeight,
            editing: _editing,
            targetWeightCtrl: _targetWeightCtrl,
            targetDate: _targetDate,
            onEdit: () {
              setState(() {
                _editing = true;
                if (goal != null) {
                  _targetWeightCtrl.text =
                      goal.targetWeight.toStringAsFixed(1);
                  _targetDate = DateTime.parse(goal.targetDate);
                }
              });
            },
            onPickDate: _pickDate,
            onSave: () => _saveGoal(currentWeight),
            onCancel: () => setState(() => _editing = false),
          ),

          // ── Stats grid ───────────────────────────────────────────────
          if (goal != null) ...[
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _GoalStat(
                    label: isLosing ? 'À perdre' : 'À prendre',
                    value: '${kgToGo.toStringAsFixed(1)} kg',
                    icon: Icons.scale_rounded,
                    color: const Color(0xFF0D7377)),
                _GoalStat(
                    label: 'Jours restants',
                    value: '$daysLeft j ($weeksLeft sem)',
                    icon: Icons.calendar_today_rounded,
                    color: const Color(0xFF3B82F6)),
                _GoalStat(
                    label: isLosing ? 'Perte/jour' : 'Gain/jour',
                    value:
                        '${dailyChange.abs().toStringAsFixed(2)} kg',
                    icon: Icons.trending_down_rounded,
                    color: const Color(0xFF22C55E)),
                _GoalStat(
                    label: isLosing
                        ? 'Déficit calorique/j'
                        : 'Surplus calorique/j',
                    value: '$calAdjust kcal',
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFFF97316)),
              ],
            ),
          ],

          const SizedBox(height: 24),

          // ── AI Analysis button ────────────────────────────────────────
          GestureDetector(
            onTap: aiState.loading
                ? null
                : () => ref.read(weightAiProvider.notifier).analyze(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 56,
              decoration: BoxDecoration(
                gradient: aiState.loading
                    ? null
                    : const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
                      ),
                color: aiState.loading ? Colors.grey.shade200 : null,
                borderRadius: BorderRadius.circular(16),
                boxShadow: aiState.loading
                    ? []
                    : [
                        BoxShadow(
                          color:
                              const Color(0xFF6C63FF).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Center(
                child: aiState.loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFF6C63FF)),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.psychology_rounded,
                              color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Analyser avec l\'IA',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
            ),
          ),

          // ── AI error ─────────────────────────────────────────────────
          if (aiState.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Erreur : ${aiState.error}',
                style:
                    const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
              ),
            ),

          // ── AI result card ────────────────────────────────────────────
          if (aiState.result != null)
            AiAnalysisCard(
              key: ValueKey(aiState.result.hashCode),
              result: aiState.result!,
            ),
        ],
      ),
    );
  }
}

// ── Goal Editor Card ─────────────────────────────────────────────────────────
class _GoalEditorCard extends StatelessWidget {
  final WeightGoal? goal;
  final double currentWeight;
  final bool editing;
  final TextEditingController targetWeightCtrl;
  final DateTime targetDate;
  final VoidCallback onEdit;
  final VoidCallback onPickDate;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _GoalEditorCard({
    required this.goal,
    required this.currentWeight,
    required this.editing,
    required this.targetWeightCtrl,
    required this.targetDate,
    required this.onEdit,
    required this.onPickDate,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded,
                  color: Color(0xFF0D7377), size: 20),
              const SizedBox(width: 8),
              const Text('Mon objectif de poids',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1C2B2B))),
              const Spacer(),
              if (!editing && goal != null)
                TextButton(
                  onPressed: onEdit,
                  child: const Text('Modifier',
                      style: TextStyle(color: Color(0xFF0D7377))),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!editing && goal == null) ...[
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.add_rounded, color: Color(0xFF0D7377)),
              label: const Text('Définir un objectif',
                  style: TextStyle(color: Color(0xFF0D7377))),
            ),
          ] else if (!editing && goal != null) ...[
            _GoalRow(
                label: 'Poids actuel',
                value: '${currentWeight.toStringAsFixed(1)} kg'),
            _GoalRow(
                label: 'Poids cible',
                value: '${goal!.targetWeight.toStringAsFixed(1)} kg'),
            _GoalRow(
                label: 'Date cible',
                value: DateFormat('dd/MM/yyyy').format(
                    DateTime.parse(goal!.targetDate)),),
          ] else ...[
            // Edit mode
            TextField(
              controller: targetWeightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Poids objectif (kg)',
                suffixText: 'kg',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF0D7377)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onPickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFDDE2E8)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: Color(0xFF0D7377), size: 20),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('dd/MM/yyyy').format(targetDate),
                      style:
                          const TextStyle(fontSize: 14, color: Color(0xFF1C2B2B)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFDDE2E8)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Annuler',
                        style: TextStyle(color: Color(0xFF546E7A))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D7377),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  final String label;
  final String value;
  const _GoalRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF546E7A))),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1C2B2B))),
        ],
      ),
    );
  }
}

class _GoalStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _GoalStat(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF1C2B2B))),
          Text(label,
              style:
                  const TextStyle(fontSize: 10, color: Color(0xFF90A4AE))),
        ],
      ),
    );
  }
}
