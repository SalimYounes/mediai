import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/chat/domain/models/chat_message.dart';
import 'package:mediai/features/chat/data/chat_service.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';

// Notifier that controls sending messages and subscribing to the stream.
class ChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isTyping = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      error: error, // Can be null to clear error
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatService _service;
  final String? _uid;
  StreamSubscription? _sub;

  ChatNotifier(this._service, this._uid) : super(const ChatState()) {
    _initStream();
  }

  void _initStream() {
    _sub?.cancel();
    if (_uid == null) return;
    
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('chats')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .listen((snap) {
      final msgs = snap.docs.map((doc) => ChatMessage.fromJson(doc.data(), doc.id)).toList();
      if (!mounted) return;
      state = state.copyWith(messages: msgs, error: null);
    }, onError: (e) {
      if (!mounted) return;
      state = state.copyWith(error: "Erreur de synchronisation chat.");
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    if (_uid == null) return;

    final userMsg = ChatMessage(
      role: 'user',
      text: text,
      timestamp: DateTime.now(),
    );

    // Optimistically update UI
    state = state.copyWith(
      isTyping: true,
      error: null,
    );

    // Save to Firestore
    final chatsRef = FirebaseFirestore.instance.collection('users').doc(_uid).collection('chats');
    await chatsRef.add(userMsg.toJson());

    try {
      final responseText = await _service.sendMessage(state.messages, text);
      
      final aiMsg = ChatMessage(
        role: 'model',
        text: responseText,
        timestamp: DateTime.now(),
      );

      // Save to Firestore
      await chatsRef.add(aiMsg.toJson());

      if (mounted) {
        state = state.copyWith(isTyping: false);
      }
    } catch (e) {
      if (mounted) {
        // Expose the real underlying error if it was a server exception we threw
        String errorMsg = "Erreur de connexion. Veuillez réessayer.";
        if (e.toString().contains('Erreur API')) {
          errorMsg = e.toString().replaceFirst('Exception: ', '');
        }
        
        state = state.copyWith(
          isTyping: false,
          error: errorMsg,
        );
      }
    }
  }

  Future<void> clearHistory() async {
    if (_uid == null) return;
    
    final snapshots = await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('chats')
        .get();
        
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  return ChatNotifier(ChatService(), user?.uid);
});
