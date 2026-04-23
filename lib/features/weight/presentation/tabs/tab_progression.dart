import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/weight/domain/models/weight_entry.dart';
import 'package:mediai/features/weight/providers/weight_provider.dart';

class TabProgression extends ConsumerStatefulWidget {
  const TabProgression({super.key});

  @override
  ConsumerState<TabProgression> createState() => _TabProgressionState();
}

class _TabProgressionState extends ConsumerState<TabProgression>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _lineAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _lineAnim =
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(weightEntriesProvider);
    final goalAsync = ref.watch(weightGoalProvider);

    return entriesAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF0D7377))),
      error: (e, _) => Center(child: Text('Erreur: $e')),
      data: (entries) {
        final reversed = entries.reversed.toList(); // chronological order
        final goal = goalAsync.valueOrNull;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Stat Cards ─────────────────────────────────────────
              if (entries.isNotEmpty) _buildStatRow(entries),
              const SizedBox(height: 24),

              // ── Chart ──────────────────────────────────────────────
              if (entries.isEmpty)
                _buildEmpty()
              else
                _buildChart(reversed, goal?.targetWeight),

              const SizedBox(height: 24),

              // ── History list ────────────────────────────────────────
              const Text('Historique',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF1C2B2B))),
              const SizedBox(height: 12),
              ...entries.asMap().entries.map(
                    (e) => _EntryCard(entry: e.value, index: e.key),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(List<WeightEntry> entries) {
    final current = entries.first.weight;
    final oldest = entries.last.weight;
    final diff = current - oldest;
    final diffStr = diff >= 0 ? '+${diff.toStringAsFixed(1)}' : diff.toStringAsFixed(1);
    final avg = entries.map((e) => e.weight).reduce((a, b) => a + b) /
        entries.length;
    final best = entries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Évolution',
            value: '$diffStr kg',
            icon: diff <= 0
                ? Icons.trending_down_rounded
                : Icons.trending_up_rounded,
            color: diff <= 0
                ? const Color(0xFF22C55E)
                : const Color(0xFFEF4444),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Moyenne',
            value: '${avg.toStringAsFixed(1)} kg',
            icon: Icons.show_chart_rounded,
            color: const Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Meilleur',
            value: '${best.toStringAsFixed(1)} kg',
            icon: Icons.star_rounded,
            color: const Color(0xFFF97316),
          ),
        ),
      ],
    );
  }

  Widget _buildChart(List<WeightEntry> chronological, double? goalWeight) {
    if (chronological.isEmpty) return const SizedBox.shrink();

    final spots = chronological.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.weight);
    }).toList();

    final minW = chronological.map((e) => e.weight).reduce((a, b) => a < b ? a : b) - 2;
    final maxW = chronological.map((e) => e.weight).reduce((a, b) => a > b ? a : b) + 2;

    return AnimatedBuilder(
      animation: _lineAnim,
      builder: (context, _) {
        final cutoff = _lineAnim.value * (chronological.length - 1);
        final visibleSpots =
            spots.where((s) => s.x <= cutoff).toList();

        return Container(
          height: 240,
          padding: const EdgeInsets.all(16),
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
          child: LineChart(
            LineChartData(
              minY: minW,
              maxY: maxW,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: Color(0xFFE0EAE9),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (val, _) => Text(
                      val.toStringAsFixed(0),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF90A4AE)),
                    ),
                  ),
                ),
                bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              extraLinesData: goalWeight != null
                  ? ExtraLinesData(horizontalLines: [
                      HorizontalLine(
                        y: goalWeight,
                        color: const Color(0xFFF97316),
                        strokeWidth: 1.5,
                        dashArray: [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (_) =>
                              'Objectif ${goalWeight.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                              color: Color(0xFFF97316),
                              fontSize: 10,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ])
                  : null,
              lineBarsData: [
                LineChartBarData(
                  spots: visibleSpots,
                  isCurved: true,
                  curveSmoothness: 0.35,
                  color: const Color(0xFF0D7377),
                  barWidth: 3,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                      radius: 4,
                      color: Colors.white,
                      strokeWidth: 2.5,
                      strokeColor: const Color(0xFF0D7377),
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0D7377).withValues(alpha: 0.3),
                        const Color(0xFF0D7377).withValues(alpha: 0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.show_chart_rounded,
                size: 56, color: Color(0xFF90A4AE)),
            SizedBox(height: 12),
            Text('Aucune donnée',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF546E7A))),
            SizedBox(height: 4),
            Text('Enregistrez votre poids pour voir la courbe',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF90A4AE))),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (ctx, v, child) =>
          Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: child)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF1C2B2B))),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: Color(0xFF90A4AE))),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final WeightEntry entry;
  final int index;
  const _EntryCard({required this.entry, required this.index});

  Color _bmiColor() {
    if (entry.bmi < 18.5) return const Color(0xFF3B82F6);
    if (entry.bmi < 25.0) return const Color(0xFF22C55E);
    if (entry.bmi < 30.0) return const Color(0xFFF97316);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 60),
      curve: Curves.easeOutCubic,
      builder: (ctx, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
            offset: Offset(40 * (1 - v), 0), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: _bmiColor(), shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.date,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF90A4AE))),
                  Text(
                    '${entry.weight.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1C2B2B)),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('IMC ${entry.bmi.toStringAsFixed(1)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _bmiColor().withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    entry.bmiCategory,
                    style: TextStyle(
                        color: _bmiColor(),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
