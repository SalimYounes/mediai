import 'package:cloud_firestore/cloud_firestore.dart';

class HealthScoreModel {
  final String id;
  final String userId;
  final String date;
  final double sleep;
  final String activity;
  final String diet;
  final double stress;
  final int score;
  final String status;

  HealthScoreModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.sleep,
    required this.activity,
    required this.diet,
    required this.stress,
    required this.score,
    required this.status,
  });

  factory HealthScoreModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HealthScoreModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: data['date'] ?? '',
      sleep: (data['sleep'] as num?)?.toDouble() ?? 0.0,
      activity: data['activity'] ?? 'Moyenne',
      diet: data['diet'] ?? 'Normale',
      stress: (data['stress'] as num?)?.toDouble() ?? 0.0,
      score: data['score'] as int? ?? 0,
      status: data['status'] ?? 'Moyen',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': date,
      'sleep': sleep,
      'activity': activity,
      'diet': diet,
      'stress': stress,
      'score': score,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
