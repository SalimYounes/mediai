import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/utils/validators.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mediai/shared/widgets/premium_card.dart';

class ConsultationFormScreen extends ConsumerStatefulWidget {
  const ConsultationFormScreen({super.key});

  @override
  ConsumerState<ConsultationFormScreen> createState() => _ConsultationFormScreenState();
}

class _ConsultationFormScreenState extends ConsumerState<ConsultationFormScreen> {
  final _formKeys = [GlobalKey<FormState>(), GlobalKey<FormState>(), GlobalKey<FormState>()];
  late PageController _pageController;
  bool _isFetchingData = true;

  final List<String> _commonSymptoms = [
    'Fièvre', 'Toux', 'Maux de tête', 'Fatigue', 'Douleurs musculaires',
    'Nausées', 'Vomissements', 'Diarrhée', 'Respiration difficile',
    'Douleurs abdominales', 'Vertiges', 'Éruption cutanée',
  ];

  final List<String> _durations = ['< 24h', '1-3 jours', '3-7 jours', '> 1 semaine'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(consultationFormProvider.notifier).reset();
      _prefillData();
    });
  }

  Future<void> _prefillData() async {
    final notifier = ref.read(consultationFormProvider.notifier);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          notifier.updateField(
            name: data['name'] as String?,
            age: (data['age'] != null) ? data['age'].toString() : null,
            sex: data['sex'] as String?,
            weight: (data['weight'] != null) ? data['weight'].toString() : null,
            height: (data['height'] != null) ? data['height'].toString() : null,
            chronicConditions: data['chronicDiseases'] as String?,
            medications: data['permanentMedications'] as String?,
            allergies: data['knownAllergies'] as String?,
          );
        }
      } catch (_) {}
    }
    if (mounted) setState(() => _isFetchingData = false);
  }

  void _nextStep(int currentStep) {
    if (!_formKeys[currentStep].currentState!.validate()) return;
    final notifier = ref.read(consultationFormProvider.notifier);
    
    if (currentStep == 1) {
      if (ref.read(consultationFormProvider).symptomsText.trim().length < 20) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Décrivez vos symptômes (20 car. min)"), backgroundColor: AppColors.error));
        return;
      }
    }

    if (currentStep < 2) {
      notifier.nextStep();
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    } else {
      context.push('/analyzing');
    }
  }

  void _prevStep() {
    if (ref.read(consultationFormProvider).currentStep > 0) {
      ref.read(consultationFormProvider.notifier).prevStep();
      _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(consultationFormProvider);
    final progress = (formState.currentStep + 1) / 3.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation IA'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _prevStep,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            alignment: Alignment.centerLeft,
            height: 6,
            child: FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4)),
                ),
              ),
            ),
          ),
        ),
      ),
      body: _isFetchingData
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3))
          : Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStep1(formState),
                      _buildStep2(formState),
                      _buildStep3(formState),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                  child: PrimaryGradientButton(
                    text: formState.currentStep == 2 ? 'Analyser mes symptômes' : 'Suivant',
                    onPressed: () => _nextStep(formState.currentStep),
                  ),
                )
              ],
            ),
    );
  }

  Widget _buildStep1(ConsultationFormState state) {
    final notifier = ref.read(consultationFormProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKeys[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Informations du patient', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Vérifiez vos données personnelles pour une meilleure précision.', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            TextFormField(
              initialValue: state.name,
              decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person_outline)),
              onChanged: (v) => notifier.updateField(name: v),
              validator: Validators.required,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: state.age,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Âge', prefixIcon: Icon(Icons.cake_outlined)),
                    onChanged: (v) => notifier.updateField(age: v),
                    validator: Validators.age,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.sex,
                    decoration: const InputDecoration(labelText: 'Sexe', prefixIcon: Icon(Icons.wc_outlined)),
                    items: ['Homme', 'Femme', 'Autre'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => notifier.updateField(sex: v),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2(ConsultationFormState state) {
    final notifier = ref.read(consultationFormProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Vos symptômes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Décrivez ce qui ne va pas, soyez le plus précis possible.', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            TextFormField(
              initialValue: state.symptomsText,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description détaillée', alignLabelWithHint: true),
              onChanged: (v) => notifier.updateField(symptomsText: v),
            ),
            const SizedBox(height: 24),
            const Text('Symptômes courants', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _commonSymptoms.map((symptom) {
                final isSelected = state.symptomsChips.contains(symptom);
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: isSelected ? 1.05 : 1.0),
                  duration: const Duration(milliseconds: 200),
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: FilterChip(
                        label: Text(symptom),
                        selected: isSelected,
                        onSelected: (_) => notifier.toggleChip(symptom),
                        backgroundColor: AppColors.surface,
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            const Text('Durée', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: _durations.map((d) {
                  final isSelected = state.duration == d;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: PremiumCard(
                      onTap: () => notifier.updateField(duration: d),
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      borderRadius: BorderRadius.circular(12),
                      child: Text(d, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3(ConsultationFormState state) {
    final notifier = ref.read(consultationFormProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKeys[2],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Informations médicales', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Ces détails aident notre IA à écarter des risques.', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            
            // Intensité
            PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Intensité de la douleur', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Slider(
                    value: state.intensity,
                    min: 1, max: 10, divisions: 9,
                    activeColor: _getIntensityColor(state.intensity),
                    onChanged: (v) => notifier.updateField(intensity: v),
                  ),
                  Text('${state.intensity.round()}/10 - ${_getIntensityLabel(state.intensity)}',
                    style: TextStyle(color: _getIntensityColor(state.intensity), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Checkboxes
            PremiumCard(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Traitement en cours', style: TextStyle(fontWeight: FontWeight.w600)),
                    value: state.hasMedications,
                    activeColor: AppColors.primary,
                    onChanged: (v) => notifier.updateField(hasMedications: v),
                  ),
                  if (state.hasMedications)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: TextFormField(
                        initialValue: state.medications,
                        decoration: const InputDecoration(labelText: 'Précisez (ex: Paracétamol)'),
                        onChanged: (v) => notifier.updateField(medications: v),
                      ),
                    ),
                  const Divider(),
                  CheckboxListTile(
                    title: const Text('Allergies connues', style: TextStyle(fontWeight: FontWeight.w600)),
                    value: state.hasAllergies,
                    activeColor: AppColors.primary,
                    onChanged: (v) => notifier.updateField(hasAllergies: v),
                  ),
                  if (state.hasAllergies)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: TextFormField(
                        initialValue: state.allergies,
                        decoration: const InputDecoration(labelText: 'Précisez (ex: Pénicilline)'),
                        onChanged: (v) => notifier.updateField(allergies: v),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getIntensityColor(double value) {
    if (value < 4) return AppColors.healthy;
    if (value < 7) return AppColors.moderate;
    return AppColors.urgent;
  }

  String _getIntensityLabel(double value) {
    if (value < 4) return 'Légère';
    if (value < 7) return 'Modérée';
    return 'Intense';
  }
}
