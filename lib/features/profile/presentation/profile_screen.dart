import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/theme/app_sizes.dart';
import 'package:mediai/features/profile/providers/profile_provider.dart';
import 'package:mediai/shared/widgets/primary_gradient_button.dart';
import 'package:mediai/shared/widgets/glass_card.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/weight/data/weight_service.dart';
import 'package:mediai/features/weight/domain/models/weight_entry.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _editing = false;
  bool _saving = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _bloodCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _chronicCtrl;
  late TextEditingController _medsCtrl;
  late TextEditingController _allergyCtrl;
  late TextEditingController _emergencyNameCtrl;
  late TextEditingController _emergencyPhoneCtrl;
  String _sex = 'Homme';

  @override
  void initState() {
    super.initState();
    _syncFromState();
  }

  void _syncFromState() {
    final p = ref.read(profileProvider);
    _nameCtrl = TextEditingController(text: p.name);
    _ageCtrl = TextEditingController(text: p.age > 0 ? '${p.age}' : '');
    _bloodCtrl = TextEditingController(text: p.bloodType);
    _weightCtrl = TextEditingController(text: p.weight != null ? '${p.weight}' : '');
    _heightCtrl = TextEditingController(text: p.height != null ? '${p.height}' : '');
    _chronicCtrl = TextEditingController(text: p.chronicDiseases);
    _medsCtrl = TextEditingController(text: p.permanentMedications);
    _allergyCtrl = TextEditingController(text: p.knownAllergies);
    _emergencyNameCtrl = TextEditingController(text: p.emergencyContact);
    _emergencyPhoneCtrl = TextEditingController(text: p.emergencyPhone);
    _sex = p.sex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_editing && !_saving) {
      _syncFromState();
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _ageCtrl, _bloodCtrl, _weightCtrl, _heightCtrl,
      _chronicCtrl, _medsCtrl, _allergyCtrl, _emergencyNameCtrl, _emergencyPhoneCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await ref.read(profileProvider.notifier).update(
      name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text) ?? 30,
      sex: _sex,
      bloodType: _bloodCtrl.text.trim(),
      weight: double.tryParse(_weightCtrl.text),
      height: double.tryParse(_heightCtrl.text),
      chronicDiseases: _chronicCtrl.text.trim(),
      permanentMedications: _medsCtrl.text.trim(),
      knownAllergies: _allergyCtrl.text.trim(),
      emergencyContact: _emergencyNameCtrl.text.trim(),
      emergencyPhone: _emergencyPhoneCtrl.text.trim(),
    );
    
    // Sync to weight tracker if weight changed
    final oldWeight = ref.read(profileProvider).weight;
    final newWeight = double.tryParse(_weightCtrl.text);
    if (newWeight != null && newWeight != oldWeight) {
      final uid = ref.read(authStateProvider).valueOrNull?.uid;
      if (uid != null) {
        final newHeight = double.tryParse(_heightCtrl.text) ?? 170.0;
        final h = newHeight / 100;
        final bmi = newWeight / (h * h);
        final now = DateTime.now();
        final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        
        await WeightService.instance.saveEntry(
          uid,
          WeightEntry(date: today, weight: newWeight, bmi: bmi),
        );
      }
    }

    if (mounted) setState(() { _saving = false; _editing = false; });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) {
      await ref.read(profileProvider.notifier).update(photoPath: img.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final bmi = profile.bmi;
    final pct = profile.completionPercent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          if (_editing)
            TextButton(
              onPressed: () => setState(() {
                _editing = false;
                _syncFromState();
              }),
              child: const Text('Annuler'),
            ),
          IconButton(
            icon: Icon(_editing ? Icons.check_rounded : Icons.edit_outlined),
            tooltip: _editing ? 'Sauvegarder' : 'Modifier',
            onPressed: _editing ? _save : () => setState(() => _editing = true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            // Avatar + completion
            GlassCard(
              child: Column(children: [
                GestureDetector(
                  onTap: _editing ? _pickPhoto : null,
                  child: Stack(alignment: Alignment.bottomRight, children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      backgroundImage: profile.photoPath != null
                          ? FileImage(File(profile.photoPath!))
                          : null,
                      child: profile.photoPath == null
                          ? Text(
                              profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                              style: const TextStyle(fontSize: 36, color: AppColors.primary, fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    if (_editing)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                      ),
                  ]),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name.isNotEmpty ? profile.name : 'Votre nom',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text('${profile.sex}, ${profile.age} ans',
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: LinearProgressIndicator(
                    value: pct / 100,
                    color: pct >= 75 ? AppColors.healthy : AppColors.primary,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  )),
                  const SizedBox(width: 12),
                  Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                ]),
                const SizedBox(height: 4),
                const Text('Profil complété', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
            ),

            if (bmi != null) ...[
              const SizedBox(height: AppSizes.s16),
              _BmiCard(bmi: bmi),
            ],

            const SizedBox(height: AppSizes.s16),
            _buildSection(
              title: 'Informations générales',
              icon: Icons.person_outline,
              children: [
                _textField('Prénom', _nameCtrl, enabled: _editing),
                const SizedBox(height: AppSizes.s12),
                Row(children: [
                  Expanded(child: _textField('Âge', _ageCtrl, enabled: _editing,
                      type: TextInputType.number)),
                  const SizedBox(width: AppSizes.s12),
                  if (_editing)
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _sex,
                        decoration: const InputDecoration(labelText: 'Sexe', isDense: true),
                        items: ['Homme', 'Femme', 'Autre']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _sex = v!),
                      ),
                    )
                  else
                    Expanded(child: _textField('Sexe', TextEditingController(text: _sex), enabled: false)),
                ]),
                const SizedBox(height: AppSizes.s12),
                _textField('Groupe sanguin', _bloodCtrl, enabled: _editing),
                const SizedBox(height: AppSizes.s12),
                Row(children: [
                  Expanded(child: _textField('Poids (kg)', _weightCtrl, enabled: _editing,
                      type: const TextInputType.numberWithOptions(decimal: true))),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(child: _textField('Taille (cm)', _heightCtrl, enabled: _editing,
                      type: const TextInputType.numberWithOptions(decimal: true))),
                ]),
              ],
            ),

            const SizedBox(height: AppSizes.s16),
            _buildSection(
              title: 'Données médicales',
              icon: Icons.medical_information_outlined,
              children: [
                _textField('Maladies chroniques', _chronicCtrl, enabled: _editing),
                const SizedBox(height: AppSizes.s12),
                _textField('Médicaments permanents', _medsCtrl, enabled: _editing),
                const SizedBox(height: AppSizes.s12),
                _textField('Allergies connues', _allergyCtrl, enabled: _editing),
              ],
            ),

            const SizedBox(height: AppSizes.s16),
            _buildSection(
              title: 'Contact d\'urgence',
              icon: Icons.emergency_outlined,
              children: [
                _textField('Nom du contact', _emergencyNameCtrl, enabled: _editing),
                const SizedBox(height: AppSizes.s12),
                _textField('Téléphone', _emergencyPhoneCtrl, enabled: _editing,
                    type: TextInputType.phone),
              ],
            ),

            if (_editing) ...[
              const SizedBox(height: AppSizes.s24),
              PrimaryGradientButton(text: 'Enregistrer', isLoading: _saving, onPressed: _save),
            ],
            const SizedBox(height: AppSizes.s32),
          ]),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.primary)),
        ]),
        const Divider(height: 20),
        ...children,
      ]),
    );
  }

  Widget _textField(String label, TextEditingController ctrl,
      {bool enabled = false, TextInputType? type}) {
    return TextFormField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: type,
      decoration: InputDecoration(labelText: label, isDense: true),
    );
  }
}

class _BmiCard extends StatelessWidget {
  final double bmi;
  const _BmiCard({required this.bmi});

  String get _category {
    if (bmi < 18.5) return 'Insuffisance pondérale';
    if (bmi < 25) return 'Poids normal';
    if (bmi < 30) return 'Surpoids';
    return 'Obésité';
  }

  Color get _color {
    if (bmi < 18.5) return AppColors.moderate;
    if (bmi < 25) return AppColors.healthy;
    if (bmi < 30) return AppColors.high;
    return AppColors.urgent;
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(bmi.toStringAsFixed(1),
                style: TextStyle(color: _color, fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('IMC', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text(_category, style: TextStyle(fontWeight: FontWeight.w700, color: _color, fontSize: 15)),
          Text(bmi.toStringAsFixed(1), style: TextStyle(color: _color, fontSize: 12)),
        ])),
        Icon(Icons.bar_chart_rounded, color: _color, size: 28),
      ]),
    );
  }
}
