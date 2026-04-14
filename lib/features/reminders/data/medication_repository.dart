import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/reminders/domain/models/medication.dart';

final medicationsStreamProvider = StreamProvider<List<Medication>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return Stream.value([]);
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('reminders')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return Medication.fromMap({
        'id': doc.id,
        ...doc.data(),
      });
    }).toList();
  });
});

final medicationServiceProvider = Provider<MedicationService>((ref) {
  return MedicationService(ref);
});

class MedicationService {
  final Ref ref;
  MedicationService(this.ref);

  String? get _uid => ref.read(authStateProvider).valueOrNull?.uid;

  CollectionReference<Map<String, dynamic>>? get _collection {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('reminders');
  }

  Future<void> addMedication(Medication medication) async {
    final col = _collection;
    if (col == null) return;
    
    // We overwrite the ID natively via document ID to prevent local collisions
    await col.doc(medication.id).set(medication.toMap());
  }

  Future<void> removeMedication(String id) async {
    final col = _collection;
    if (col == null) return;
    
    await col.doc(id).delete();
  }

  Future<void> toggleActive(String id, bool isActive) async {
    final col = _collection;
    if (col == null) return;
    
    await col.doc(id).update({'isActive': isActive});
  }
}

