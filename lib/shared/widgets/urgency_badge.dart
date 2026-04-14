import 'package:flutter/material.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/theme/app_sizes.dart';

class UrgencyBadge extends StatelessWidget {
  final String urgencyLevel;
  final bool fullWidth;
  final bool shortLabel;

  const UrgencyBadge({
    super.key,
    required this.urgencyLevel,
    this.fullWidth = false,
    this.shortLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final cfg = _config(urgencyLevel);
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s12, vertical: AppSizes.s8),
      decoration: BoxDecoration(
        color: cfg.bg,
        borderRadius: BorderRadius.circular(AppSizes.r8),
        border: Border.all(color: cfg.border),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(cfg.icon, color: cfg.color, size: 16),
          const SizedBox(width: AppSizes.s6),
          Flexible(
            child: Text(
              cfg.label,
              style: TextStyle(
                color: cfg.color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _UrgencyConfig _config(String level) {
    switch (level.toLowerCase().trim()) {
      case 'critical':
      case 'critique':
        return _UrgencyConfig(
          color: AppColors.urgent,
          bg: AppColors.urgent.withValues(alpha: 0.12),
          border: AppColors.urgent.withValues(alpha: 0.4),
          icon: Icons.emergency_rounded,
          label: shortLabel ? 'Critique' : 'Critique — Urgence immédiate',
        );
      case 'high':
      case 'élevé':
      case 'eleve':
        return _UrgencyConfig(
          color: AppColors.high,
          bg: AppColors.high.withValues(alpha: 0.12),
          border: AppColors.high.withValues(alpha: 0.4),
          icon: Icons.warning_rounded,
          label: shortLabel ? 'Élevé' : 'Élevé — Consultez rapidement',
        );
      case 'moderate':
      case 'modéré':
      case 'modere':
        return _UrgencyConfig(
          color: AppColors.moderate,
          bg: AppColors.moderate.withValues(alpha: 0.12),
          border: AppColors.moderate.withValues(alpha: 0.4),
          icon: Icons.info_rounded,
          label: shortLabel ? 'Modéré' : 'Modéré — Consultez bientôt',
        );
      default:
        return _UrgencyConfig(
          color: AppColors.low,
          bg: AppColors.low.withValues(alpha: 0.12),
          border: AppColors.low.withValues(alpha: 0.4),
          icon: Icons.check_circle_rounded,
          label: shortLabel ? 'Faible' : 'Faible — Pas d\'urgence',
        );
    }
  }
}

class _UrgencyConfig {
  final Color color;
  final Color bg;
  final Color border;
  final IconData icon;
  final String label;
  const _UrgencyConfig({
    required this.color,
    required this.bg,
    required this.border,
    required this.icon,
    required this.label,
  });
}
