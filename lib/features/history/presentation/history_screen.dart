import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mediai/features/consultation/domain/models/consultation_model.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/consultation/presentation/result_screen.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:mediai/shared/widgets/premium_card.dart';
import 'package:mediai/shared/widgets/urgency_badge.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mediai/shared/widgets/animations.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _search = '';
  String? _filterLevel;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list_rounded, color: AppColors.primary),
            onSelected: (v) => setState(() => _filterLevel = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('Tous', style: TextStyle(fontWeight: FontWeight.bold))),
              const PopupMenuItem(value: 'low', child: Text('Faible', style: TextStyle(color: AppColors.healthy))),
              const PopupMenuItem(value: 'moderate', child: Text('Modéré', style: TextStyle(color: AppColors.moderate))),
              const PopupMenuItem(value: 'high', child: Text('Élevé', style: TextStyle(color: AppColors.urgent))),
              const PopupMenuItem(value: 'critical', child: Text('Critique', style: TextStyle(color: AppColors.urgent))),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.urgent),
            tooltip: 'Tout effacer',
            onPressed: _confirmDeleteAll,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: history.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
              error: (e, _) => Center(
                child: PremiumCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.urgent, size: 48),
                      const SizedBox(height: 16),
                      Text('Erreur : $e', style: const TextStyle(color: AppColors.urgent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              data: (list) {
                final filtered = list.where((c) {
                  final matchSearch = _search.isEmpty || c.patientName.toLowerCase().contains(_search.toLowerCase()) || c.symptomsText.toLowerCase().contains(_search.toLowerCase());
                  final matchFilter = _filterLevel == null || c.urgencyLevel == _filterLevel;
                  return matchSearch && matchFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return _buildEmpty();
                }

                return StaggeredList(
                  padding: const EdgeInsets.all(24),
                  children: [
                    ...List.generate(filtered.length, (i) => _HistoryTile(
                      consultation: filtered[i],
                      onDelete: () => _delete(filtered[i].id),
                      onTap: () => _openResult(context, filtered[i]),
                    )),
                    const SizedBox(height: 100),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
          ]
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Rechercher une consultation...',
            hintStyle: const TextStyle(color: AppColors.textHint),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
            suffixIcon: _search.isNotEmpty
                ? IconButton(icon: const Icon(Icons.close_rounded, color: AppColors.textHint), onPressed: () => setState(() => _search = ''))
                : null,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: PremiumCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), shape: BoxShape.circle), child: const Icon(Icons.history_rounded, size: 60, color: AppColors.primary)),
              const SizedBox(height: 24),
              const Text('Aucune consultation trouvée', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Effectuez des consultations IA pour remplir votre historique.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('consultations').doc(id).delete();
    }
  }

  Future<void> _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Effacer tout ?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Toutes les consultations seront supprimées définitivement.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Effacer tout', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok == true) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final snapshots = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('consultations').get();
        for (var doc in snapshots.docs) { await doc.reference.delete(); }
      }
    }
  }

  void _openResult(BuildContext context, ConsultationModel c) {
    DiagnosisResult? result;
    try { result = DiagnosisResult.fromJson(jsonDecode(c.resultJson) as Map<String, dynamic>); } catch (_) {}
    if (result != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(diagnosis: result!, isSaved: true, savedAt: DateTime.parse(c.createdAt))));
    }
  }
}

class _HistoryTile extends StatelessWidget {
  final ConsultationModel consultation;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  const _HistoryTile({required this.consultation, required this.onDelete, this.onTap});

  @override
  Widget build(BuildContext context) {
    final urgencyColor = AppColors.urgencyColor(consultation.urgencyLevel);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Dismissible(
          key: Key('hist_${consultation.id}'),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Supprimer ?', style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text('Cette consultation sera supprimée définitivement.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(fontWeight: FontWeight.bold))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Supprimer', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          onDismissed: (_) => onDelete(),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: AppColors.urgent,
            child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 32),
          ),
          child: PremiumCard(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 8, decoration: BoxDecoration(color: urgencyColor)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(consultation.patientName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
                              const SizedBox(width: 8),
                              UrgencyBadge(urgencyLevel: consultation.urgencyLevel, shortLabel: true),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(DateFormatter.full(consultation.createdAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Text(
                            consultation.symptomsText.length > 100 ? '${consultation.symptomsText.substring(0, 100)}…' : consultation.symptomsText,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.5),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('Voir le rapport', style: TextStyle(color: urgencyColor, fontSize: 13, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: urgencyColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}