import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
class ProfileState {
  final String name;
  final int age;
  final String sex;
  final String bloodType;
  final double? weight;
  final double? height;
  final String chronicDiseases;
  final String permanentMedications;
  final String knownAllergies;
  final String emergencyContact;
  final String emergencyPhone;
  final String? photoPath;

  const ProfileState({
    this.name = '',
    this.age = 30,
    this.sex = 'Homme',
    this.bloodType = '',
    this.weight,
    this.height,
    this.chronicDiseases = '',
    this.permanentMedications = '',
    this.knownAllergies = '',
    this.emergencyContact = '',
    this.emergencyPhone = '',
    this.photoPath,
  });

  double? get bmi {
    if (weight == null || height == null || height! <= 0) return null;
    final h = height! / 100;
    return weight! / (h * h);
  }

  int get completionPercent {
    int filled = 0;
    final fields = [
      name,
      bloodType,
      chronicDiseases,
      permanentMedications,
      knownAllergies,
      emergencyContact,
      emergencyPhone,
    ];
    for (final f in fields) {
      if (f.isNotEmpty) filled++;
    }
    if (weight != null) filled++;
    if (height != null) filled++;
    if (photoPath != null) filled++;
    return ((filled / 10) * 100).clamp(0, 100).round();
  }

  ProfileState copyWith({
    String? name,
    int? age,
    String? sex,
    String? bloodType,
    double? weight,
    double? height,
    String? chronicDiseases,
    String? permanentMedications,
    String? knownAllergies,
    String? emergencyContact,
    String? emergencyPhone,
    String? photoPath,
  }) =>
      ProfileState(
        name: name ?? this.name,
        age: age ?? this.age,
        sex: sex ?? this.sex,
        bloodType: bloodType ?? this.bloodType,
        weight: weight ?? this.weight,
        height: height ?? this.height,
        chronicDiseases: chronicDiseases ?? this.chronicDiseases,
        permanentMedications: permanentMedications ?? this.permanentMedications,
        knownAllergies: knownAllergies ?? this.knownAllergies,
        emergencyContact: emergencyContact ?? this.emergencyContact,
        emergencyPhone: emergencyPhone ?? this.emergencyPhone,
        photoPath: photoPath ?? this.photoPath,
      );
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  return ProfileNotifier(user?.uid);
});

class ProfileNotifier extends StateNotifier<ProfileState> {
  final String? _uid;
  StreamSubscription<DocumentSnapshot>? _subscription;

  ProfileNotifier(this._uid) : super(const ProfileState()) {
    if (_uid != null) {
      _load();
    }
  }

  void _load() {
    if (_uid == null) return;
    _subscription?.cancel();
    _subscription = FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .snapshots(includeMetadataChanges: true)
        .listen((doc) {
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        state = ProfileState(
          name: data['name'] ?? '',
          age: data['age'] ?? 30,
          sex: data['sex'] ?? 'Homme',
          bloodType: data['bloodType'] ?? '',
          weight: (data['weight'] as num?)?.toDouble(),
          height: (data['height'] as num?)?.toDouble(),
          chronicDiseases: data['chronicDiseases'] ?? '',
          permanentMedications: data['permanentMedications'] ?? '',
          knownAllergies: data['knownAllergies'] ?? '',
          emergencyContact: data['emergencyContact'] ?? '',
          emergencyPhone: data['emergencyPhone'] ?? '',
          photoPath: data['photoPath'],
        );
      }
    }, onError: (e) {
      // Ignored quietly
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> update({
    String? name,
    int? age,
    String? sex,
    String? bloodType,
    double? weight,
    double? height,
    String? chronicDiseases,
    String? permanentMedications,
    String? knownAllergies,
    String? emergencyContact,
    String? emergencyPhone,
    String? photoPath,
  }) async {
    if (_uid == null) return;
    
    // Update local state smoothly
    state = state.copyWith(
      name: name,
      age: age,
      sex: sex,
      bloodType: bloodType,
      weight: weight,
      height: height,
      chronicDiseases: chronicDiseases,
      permanentMedications: permanentMedications,
      knownAllergies: knownAllergies,
      emergencyContact: emergencyContact,
      emergencyPhone: emergencyPhone,
      photoPath: photoPath,
    );

    // Sync to Firestore remotely
    final updateMap = <String, dynamic>{};
    if (name != null) updateMap['name'] = name;
    if (age != null) updateMap['age'] = age;
    if (sex != null) updateMap['sex'] = sex;
    if (bloodType != null) updateMap['bloodType'] = bloodType;
    if (weight != null) updateMap['weight'] = weight;
    if (height != null) updateMap['height'] = height;
    if (chronicDiseases != null) updateMap['chronicDiseases'] = chronicDiseases;
    if (permanentMedications != null) updateMap['permanentMedications'] = permanentMedications;
    if (knownAllergies != null) updateMap['knownAllergies'] = knownAllergies;
    if (emergencyContact != null) updateMap['emergencyContact'] = emergencyContact;
    if (emergencyPhone != null) updateMap['emergencyPhone'] = emergencyPhone;
    if (photoPath != null) updateMap['photoPath'] = photoPath;

    if (updateMap.isNotEmpty) {
      await FirebaseFirestore.instance.collection('users').doc(_uid).set(updateMap, SetOptions(merge: true));
    }
  }

  void reset() {
    state = const ProfileState();
  }
}
