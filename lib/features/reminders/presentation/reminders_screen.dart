import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/features/reminders/data/medication_repository.dart';
import 'package:mediai/features/reminders/domain/models/medication.dart';
import 'package:mediai/features/reminders/services/notification_service.dart';
import 'package:mediai/shared/widgets/premium_card.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _notificationService.requestPermissions();
  }

  void _showAddMedicationSheet() {
    final nameController = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24, right: 24, top: 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  ),
                  const SizedBox(height: 24),
                  const Text('Nouveau Rappel', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  const Text('Configurez une alerte pour votre traitement.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14), textAlign: TextAlign.center),
                  const SizedBox(height: 32),

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du médicament',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text('Heure du rappel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  PremiumCard(
                    onTap: () async {
                      final TimeOfDay? time = await showTimePicker(context: context, initialTime: selectedTime);
                      if (time != null) setStateSheet(() => selectedTime = time);
                    },
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                    child: Row(
                      children: [
                        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.access_time_rounded, color: AppColors.primary)),
                        const SizedBox(width: 16),
                        Text(selectedTime.format(context), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                        const Spacer(),
                        const Icon(Icons.edit_rounded, color: AppColors.textHint, size: 20),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  PrimaryGradientButton(
                    text: 'Enregistrer',
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      
                      final med = Medication(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: name,
                        hour: selectedTime.hour,
                        minute: selectedTime.minute,
                        isActive: true,
                      );

                      await ref.read(medicationServiceProvider).addMedication(med);
                      final notifId = _notificationService.getNotificationId(med.id);
                      await _notificationService.scheduleDailyMedicationReminder(notifId, med.name, med.hour, med.minute);

                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getTimeColor(int hour) {
    if (hour >= 5 && hour < 12) return Colors.orange; // Morning
    if (hour >= 12 && hour < 18) return Colors.green; // Afternoon
    return Colors.indigo; // Evening/Night
  }

  @override
  Widget build(BuildContext context) {
    final medicationsAsync = ref.watch(medicationsStreamProvider);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rappels Médicaments', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: medicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
        error: (err, _) => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 64, color: AppColors.border),
              SizedBox(height: 16),
              Text('Erreur de synchronisation', style: TextStyle(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        data: (medications) {
          if (medications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), shape: BoxShape.circle),
                    child: const Icon(Icons.medication_liquid_rounded, size: 80, color: AppColors.primary),
                  ),
                  const SizedBox(height: 24),
                  const Text('Aucun rappel configuré', style: TextStyle(fontSize: 20, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Appuyez sur + pour ajouter un médicament.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
            itemCount: medications.length,
            itemBuilder: (context, index) {
              final med = medications[index];
              final notifId = _notificationService.getNotificationId(med.id);
              final timeFormatted = "${med.hour.toString().padLeft(2, '0')}:${med.minute.toString().padLeft(2, '0')}";
              final timeColor = _getTimeColor(med.hour);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: PremiumCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Dismissible(
                      key: Key(med.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        color: AppColors.urgent,
                        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 32),
                      ),
                      onDismissed: (_) async {
                        await _notificationService.cancelReminder(notifId);
                        await ref.read(medicationServiceProvider).removeMedication(med.id);
                      },
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(width: 8, decoration: BoxDecoration(color: med.isActive ? timeColor : AppColors.border)),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 48, width: 48,
                                      decoration: BoxDecoration(color: (med.isActive ? timeColor : AppColors.textHint).withValues(alpha: 0.1), shape: BoxShape.circle),
                                      child: Icon(Icons.medication_rounded, color: med.isActive ? timeColor : AppColors.textHint),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            med.name,
                                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: med.isActive ? AppColors.textPrimary : AppColors.textHint, decoration: med.isActive ? TextDecoration.none : TextDecoration.lineThrough),
                                          ),
                                          const SizedBox(height: 4),
                                          Text('Tous les jours à $timeFormatted', style: TextStyle(color: med.isActive ? AppColors.textSecondary : AppColors.textHint, fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                    Switch.adaptive(
                                      value: med.isActive,
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: AppColors.primary,
                                      onChanged: (value) async {
                                        await ref.read(medicationServiceProvider).toggleActive(med.id, value);
                                        if (value) {
                                          await _notificationService.scheduleDailyMedicationReminder(notifId, med.name, med.hour, med.minute);
                                        } else {
                                          await _notificationService.cancelReminder(notifId);
                                        }
                                      },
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
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMedicationSheet,
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56, height: 56,
          decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))]),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}
