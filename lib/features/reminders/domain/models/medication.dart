import 'dart:convert';

class Medication {
  final String id;
  final String name;
  final int hour;
  final int minute;
  final bool isActive;

  Medication({
    required this.id,
    required this.name,
    required this.hour,
    required this.minute,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'hour': hour,
      'minute': minute,
      'isActive': isActive,
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'],
      name: map['name'],
      hour: map['hour'],
      minute: map['minute'] ?? 0,
      isActive: _parseBool(map['isActive']),
    );
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return true;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true';
    return true;
  }

  String toJson() => json.encode(toMap());

  factory Medication.fromJson(String source) => Medication.fromMap(json.decode(source));

  Medication copyWith({
    String? id,
    String? name,
    int? hour,
    int? minute,
    bool? isActive,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isActive: isActive ?? this.isActive,
    );
  }
}
