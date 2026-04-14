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

/// Backward-compat widget for the old home_screen.dart cached in editor.
class RecentConsultationCard extends StatelessWidget {
  final ConsultationModel consultation;

  const RecentConsultationCard({super.key, required this.consultation});

  @override
  Widget build(BuildContext context) {
    DiagnosisResult? result;
    try {
      result = DiagnosisResult.fromJson(
          jsonDecode(consultation.resultJson) as Map<String, dynamic>);
    } catch (_) {}

    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppSizes.s12),
      padding: const EdgeInsets.all(AppSizes.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.r16),
        onTap: () {
          if (result != null) {
            context.push('/history/${consultation.id}', extra: result);
          }
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                consultation.patientName,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
            UrgencyBadge(urgencyLevel: consultation.urgencyLevel),
          ]),
          const SizedBox(height: 6),
          Text(DateFormatter.relative(consultation.createdAt),
              style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            consultation.symptomsText.length > 80
                ? '${consultation.symptomsText.substring(0, 80)}…'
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
    );
  }
}
