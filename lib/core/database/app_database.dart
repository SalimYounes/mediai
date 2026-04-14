import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// ── Tables ─────────────────────────────────────────────────────────────────

class ConsultationsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  TextColumn get createdAt => text()();
  TextColumn get patientName => text()();
  IntColumn get patientAge => integer()();
  TextColumn get patientSex => text()();
  RealColumn get patientWeight => real().nullable()();
  RealColumn get patientHeight => real().nullable()();
  TextColumn get symptomsText => text()();
  TextColumn get symptomsChipsJson => text()(); // JSON array
  TextColumn get duration => text().nullable()();
  IntColumn get intensity => integer().nullable()();
  TextColumn get medications => text().nullable()();
  TextColumn get allergies => text().nullable()();
  TextColumn get chronicConditions => text().nullable()();
  TextColumn get resultJson => text()();
  TextColumn get urgencyLevel => text()();
}

class HealthTrackerTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  IntColumn get moodScore => integer()(); // 1–5
  IntColumn get waterGlasses => integer()(); // glasses
  RealColumn get sleepHours => real()();
  IntColumn get stressLevel => integer()(); // 1–5
  IntColumn get activityMinutes => integer()();
  TextColumn get notes => text().nullable()();
}

class ChatMessagesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  TextColumn get role => text()(); // "user" or "model"
  TextColumn get messageText => text()();
  DateTimeColumn get timestamp => dateTime()();
}

// ── Database ───────────────────────────────────────────────────────────────

@DriftDatabase(tables: [ConsultationsTable, HealthTrackerTable, ChatMessagesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 3) {
          // Destructive migration for auth integration
          await m.deleteTable('consultations_table');
          await m.deleteTable('health_tracker_table');
          await m.deleteTable('chat_messages_table');
          await m.createAll();
        }
      },
    );
  }

  // Consultations
  Future<int> insertConsultation(ConsultationsTableCompanion entry) =>
      into(consultationsTable).insert(entry);

  Future<List<ConsultationsTableData>> getAllConsultations(String userId) =>
      (select(consultationsTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Stream<List<ConsultationsTableData>> watchAllConsultations(String userId) =>
      (select(consultationsTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<List<ConsultationsTableData>> getRecentConsultations(String userId, int limit) =>
      (select(consultationsTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .get();

  Future<int> deleteConsultation(int id, String userId) =>
      (delete(consultationsTable)..where((t) => t.id.equals(id) & t.userId.equals(userId))).go();

  Future<int> deleteAllConsultations(String userId) => 
      (delete(consultationsTable)..where((t) => t.userId.equals(userId))).go();

  // Health tracker
  Future<int> insertOrReplaceTrackerEntry(HealthTrackerTableCompanion entry) =>
      into(healthTrackerTable).insertOnConflictUpdate(entry);

  Future<List<HealthTrackerTableData>> getTrackerEntries(String userId, int days) {
    final since = DateTime.now()
        .subtract(Duration(days: days))
        .toIso8601String()
        .substring(0, 10);
    return (select(healthTrackerTable)
          ..where((t) => t.userId.equals(userId) & t.date.isBiggerOrEqualValue(since))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Future<HealthTrackerTableData?> getTodayEntry(String userId) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return (select(healthTrackerTable)
          ..where((t) => t.userId.equals(userId) & t.date.equals(today)))
        .getSingleOrNull();
  }

  // Chat
  Future<List<ChatMessagesTableData>> getChatMessages(String userId) =>
      (select(chatMessagesTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
          .get();

  Stream<List<ChatMessagesTableData>> watchChatMessages(String userId) =>
      (select(chatMessagesTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
          .watch();

  Future<int> insertChatMessage(ChatMessagesTableCompanion message) =>
      into(chatMessagesTable).insert(message);

  Future<int> clearChat(String userId) => 
      (delete(chatMessagesTable)..where((t) => t.userId.equals(userId))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'mediai_pro.db'));
    return NativeDatabase.createInBackground(file);
  });
}



