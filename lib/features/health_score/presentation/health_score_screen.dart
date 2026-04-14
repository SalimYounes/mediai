import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/health_score/data/health_score_repository.dart';
import 'package:mediai/features/health_score/domain/models/health_score_model.dart';
import 'package:mediai/features/health_score/providers/health_score_provider.dart';
import 'package:mediai/shared/widgets/premium_card.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';
import 'package:fl_chart/fl_chart.dart';

class HealthScoreScreen extends ConsumerStatefulWidget {
  const HealthScoreScreen({super.key});

  @override
  ConsumerState<HealthScoreScreen> createState() => _HealthScoreScreenState();
}

class _HealthScoreScreenState extends ConsumerState<HealthScoreScreen> with SingleTickerProviderStateMixin {
  double _sleepHours = 7;
  String _activityLevel = 'Moyenne';
  String _dietQuality = 'Normale';
  double _stressLevel = 5;

  bool _isRecalculating = false;
  late AnimationController _animationController;
  late Animation<double> _scoreAnimation;
  int _currentScore = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _scoreAnimation = Tween<double>(begin: 0, end: 0).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    _animationController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  int _calculateSleepPoints() => _sleepHours >= 7 ? 25 : (_sleepHours >= 5 ? 15 : 5);
  int _calculateActivityPoints() => _activityLevel == 'Élevée' ? 25 : (_activityLevel == 'Moyenne' ? 15 : 5);
  int _calculateDietPoints() => _dietQuality == 'Saine' ? 25 : (_dietQuality == 'Normale' ? 15 : 5);
  int _calculateStressPoints() => _stressLevel <= 3 ? 25 : (_stressLevel <= 6 ? 15 : 5);

  int get _calculatedTotalScore => _calculateSleepPoints() + _calculateActivityPoints() + _calculateDietPoints() + _calculateStressPoints();

  String _getStatus(int score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Bon';
    if (score >= 40) return 'Moyen';
    return 'Faible';
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return AppColors.healthy;
    if (score >= 60) return AppColors.primary;
    if (score >= 40) return AppColors.moderate;
    return AppColors.urgent;
  }

  String _getAdviceMessage() {
    final Map<String, int> categories = {
      'sleep': _calculateSleepPoints(),
      'activity': _calculateActivityPoints(),
      'diet': _calculateDietPoints(),
      'stress': _calculateStressPoints(),
    };
    final String weakest = categories.entries.reduce((a, b) => a.value < b.value ? a : b).key;
    switch (weakest) {
      case 'sleep': return 'Dormez au moins 7h pour une meilleure récupération.';
      case 'activity': return 'Intégrez 30min de marche dans votre journée.';
      case 'diet': return 'Privilégiez les repas équilibrés avec des légumes.';
      case 'stress': return 'Réduisez votre stress avec 10min de méditation.';
      default: return 'Maintenez vos excellentes habitudes !';
    }
  }

  void _submitScore(HealthScoreModel? existingScore) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;
    final repo = ref.read(healthScoreRepositoryProvider);
    if (repo == null) return;

    final score = _calculatedTotalScore;
    final status = _getStatus(score);

    setState(() {
      _currentScore = score;
      _isRecalculating = false;
    });

    _scoreAnimation = Tween<double>(begin: 0, end: score.toDouble()).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    unawaited(_animationController.forward(from: 0));

    final newScoreModel = HealthScoreModel(
      id: existingScore?.id ?? '',
      userId: user.uid,
      date: DateFormatter.ymd(DateTime.now()),
      sleep: _sleepHours,
      activity: _activityLevel,
      diet: _dietQuality,
      stress: _stressLevel,
      score: score,
      status: status,
    );
    if (existingScore != null) {
      unawaited(repo.updateScore(existingScore.id, newScoreModel));
    } else {
      unawaited(repo.addScore(newScoreModel));
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayScore = ref.watch(todayHealthScoreProvider);
    final isCalculationDoneToday = (todayScore != null || _currentScore > 0) && !_isRecalculating;

    if (todayScore != null && isCalculationDoneToday && _scoreAnimation.value == 0 && !_animationController.isAnimating) {
      _currentScore = todayScore.score;
      _scoreAnimation = Tween<double>(begin: 0, end: _currentScore.toDouble()).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
      unawaited(_animationController.forward(from: 0));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mon Score Santé', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isCalculationDoneToday)
              _buildResultSection(todayScore)
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Text('Évaluez votre journée pour obtenir votre score global.', 
                  textAlign: TextAlign.center, 
                  style: TextStyle(fontSize: 16, color: AppColors.textSecondary)
                ),
              ),

            if (isCalculationDoneToday) ...[
              const SizedBox(height: 24),
              PremiumCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Désirez-vous mettre à jour vos données ?', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isRecalculating = true;
                          if (todayScore != null) {
                            _sleepHours = todayScore.sleep; _activityLevel = todayScore.activity;
                            _dietQuality = todayScore.diet; _stressLevel = todayScore.stress;
                          }
                        });
                        _animationController.reset();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Recalculer'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (!isCalculationDoneToday) ...[
              _buildSliderQuestion('Heures de sommeil', _sleepHours, 0, 12, 'h', (v) => setState(() => _sleepHours = v)),
              _buildChipsQuestion('Activité physique', ['Faible', 'Moyenne', 'Élevée'], _activityLevel, (v) => setState(() => _activityLevel = v)),
              _buildChipsQuestion('Alimentation', ['Mauvaise', 'Normale', 'Saine'], _dietQuality, (v) => setState(() => _dietQuality = v)),
              _buildSliderQuestion('Niveau de stress', _stressLevel, 1, 10, '/10', (v) => setState(() => _stressLevel = v)),
              const SizedBox(height: 32),
              PrimaryGradientButton(
                text: 'Calculer mon score',
                onPressed: () => _submitScore(todayScore),
              ),
            ],

            const SizedBox(height: 40),
            const Text('Historique Hebdomadaire', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildHistoryChart(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection(HealthScoreModel? scoreModel) {
    final displayScore = _scoreAnimation.value;
    final color = _getScoreColor(displayScore.toInt());
    final status = _getStatus(displayScore.toInt());
    
    final advice = (scoreModel != null && !_isRecalculating && _currentScore == scoreModel.score) 
      ? _getAdviceMessage() // Keep simplified for UI logic
      : _getAdviceMessage();

    return Column(
      children: [
        SizedBox(
          height: 240, width: 240,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: 10),
                  ]
                ),
              ),
              CircularProgressIndicator(
                value: displayScore / 100,
                strokeWidth: 20,
                backgroundColor: color.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeCap: StrokeCap.round,
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      shaderCallback: (Rect bounds) => LinearGradient(
                        colors: [color, color.withValues(alpha: 0.6)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Text(displayScore.toInt().toString(), style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color, letterSpacing: 1)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        PremiumCard(
          padding: const EdgeInsets.all(20),
          color: color.withValues(alpha: 0.05),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(Icons.tips_and_updates_rounded, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Conseil du jour', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(advice, style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliderQuestion(String title, double value, double min, double max, String suffix, ValueChanged<double> onChanged) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${value.toInt()}$suffix', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 8,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.1),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.2),
              valueIndicatorColor: AppColors.primary,
              valueIndicatorTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              showValueIndicator: ShowValueIndicator.onDrag,
            ),
            child: Slider(
              value: value, min: min, max: max,
              divisions: (max - min).toInt(),
              label: '${value.toInt()}$suffix',
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipsQuestion(String title, List<String> options, String selectedValue, ValueChanged<String> onSelected) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          Row(
            children: options.map((option) {
              final isSelected = selectedValue == option;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: InkWell(
                    onTap: () => onSelected(option),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                        boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))] : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(option, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, fontSize: 13)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryChart() {
    final history = ref.watch(weeklyHealthScoresProvider);
    if (history.isEmpty) {
      return const PremiumCard(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('Aucun historique pour cette semaine.', style: TextStyle(color: AppColors.textSecondary))),
      );
    }
    final reversedHistory = history.reversed.toList();
    final List<FlSpot> spots = [];
    for (int i = 0; i < reversedHistory.length; i++) {
        spots.add(FlSpot(i.toDouble(), reversedHistory[i].score.toDouble()));
    }
    return PremiumCard(
      padding: const EdgeInsets.only(right: 24, top: 24, bottom: 12, left: 12),
      child: SizedBox(
        height: 220,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => const FlLine(color: AppColors.border, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    final int idx = value.toInt();
                    if (idx >= 0 && idx < reversedHistory.length) {
                      try {
                        final date = DateFormatter.parseYmd(reversedHistory[idx].date);
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(DateFormatter.dayMonth(date), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        );
                      } catch (_) { return const Text(''); }
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 35,
                  getTitlesWidget: (val, _) {
                    if (val % 20 != 0) return const SizedBox.shrink();
                    return Text(val.toInt().toString(), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold));
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0, maxX: (reversedHistory.length > 1 ? reversedHistory.length - 1 : 1).toDouble(),
            minY: 0, maxY: 100,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.35,
                color: AppColors.primary,
                barWidth: 4,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true, 
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(radius: 4, color: Colors.white, strokeWidth: 3, strokeColor: AppColors.primary);
                  }
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [AppColors.primary.withValues(alpha: 0.2), AppColors.primary.withValues(alpha: 0.0)],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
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
