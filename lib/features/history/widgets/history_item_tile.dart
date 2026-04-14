import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/theme/app_sizes.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:mediai/features/consultation/domain/models/consultation_model.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/shared/widgets/glass_card.dart';
import 'package:mediai/shared/widgets/urgency_badge.dart';

/// Backward-compat tile used by the old history_screen.dart that may still be
/// cached in the editor. The new history_screen.dart has this inlined as _HistoryTile.
class HistoryItemTile extends StatelessWidget {
  final ConsultationModel consultation;
  final VoidCallback onDelete;
  final VoidCallback? onTap; // BACKWARD COMPAT optional

  const HistoryItemTile({
    super.key,
    required this.consultation,
    required this.onDelete,
    this.onTap, // old code passed this
  });

  @override
  Widget build(BuildContext context) {
    DiagnosisResult? result;
    try {
      result = DiagnosisResult.fromJson(
          jsonDecode(consultation.resultJson) as Map<String, dynamic>);
    } catch (_) {}

    return Dismissible(
      key: Key('hist_${consultation.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer ?'),
            content: const Text('Cette consultation sera supprimée définitivement.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler')),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.urgent),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.urgent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSizes.r16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.urgent),
      ),
      child: GlassCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.r16),
          onTap: result != null
              ? () => context.push('/history/${consultation.id}', extra: result)
              : null,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(consultation.patientName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              UrgencyBadge(urgencyLevel: consultation.urgencyLevel),
            ]),
            const SizedBox(height: 6),
            Text(DateFormatter.full(consultation.createdAt),
                style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
            const SizedBox(height: 8),
            Text(
              consultation.symptomsText.length > 100
                  ? '${consultation.symptomsText.substring(0, 100)}…'
                  : consultation.symptomsText,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            const Row(children: [
              Spacer(),
              Text('Voir le rapport',
                  style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.primary),
            ]),
          ]),
        ),
      ),
    );
  }
}
