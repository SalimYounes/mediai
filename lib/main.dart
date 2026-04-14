import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mediai/app.dart';
import 'package:mediai/features/reminders/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Init push notifications system
  await NotificationService().init();

  runApp(
    const ProviderScope(
      child: MediAIApp(),
    ),
  );
}
