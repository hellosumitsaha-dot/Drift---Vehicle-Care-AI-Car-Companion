import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gear_chat_model.dart';
import 'auth_service.dart';

/// Abstraction for backend Gear AI calls, keeping transport modular and testable.
typedef GearChatTransport = Future<GearChatResponse> Function({
  required String message,
  required List<Map<String, String>> history,
  String? activeVehicleId,
});

/// Strictly scoped user-isolated session manager for **Gear** (Drift AI Assistant).
///
/// Security guarantees:
/// - Session messages are keyed strictly to the active authenticated `userId`.
/// - Changing accounts or signing out immediately purges prior session memory.
/// - Production queries are verified & answered server-side via the `gear-chat`
///   Supabase Edge Function using the caller's JWT and Postgres RLS.
class GearChatService {
  static final GearChatService instance = GearChatService._internal();
  GearChatService._internal();

  static const String welcomeMessage =
      "Hey there! 👋 I'm Gear, your personal car companion. How can I help you today?";
  static const String returningUserMessage =
      'Welcome back! Ready to check on your car?';
  static const String loadingMessage =
      "Just a moment, I'm checking that for you...";
  static const String errorMessage =
      'Oops! Something went wrong. Please try again.';
  static const String outOfScopeMessage =
      "I'd love to help, but I'm specifically designed to assist you with your car and your Drift account. I don't have that data.";
  static const String unavailableDataMessage =
      "I don't have that information available in your Drift account right now.";
  static const String goodbyeMessage =
      "Drive safe! I'll be right here whenever you need me. 🚗";

  GearChatTransport? _customTransport;
  String? _sessionUserId;
  bool _hasOpenedBeforeForUser = false;
  final List<GearMessage> _messages = [];
  int _msgSeq = 0;

  List<GearMessage> get messages => List.unmodifiable(_messages);
  String? get sessionUserId => _sessionUserId;

  @visibleForTesting
  void setTransportForTesting(GearChatTransport? transport) {
    _customTransport = transport;
  }

  /// Ensures the in-memory chat history belongs strictly to [authenticatedUserId].
  /// If a different user logs in (or logs out), wipes all prior messages immediately.
  void ensureUserSession(String? authenticatedUserId) {
    final normalized = authenticatedUserId?.trim();
    if (normalized == null || normalized.isEmpty) {
      clearSession();
      return;
    }

    if (_sessionUserId != normalized) {
      clearSession();
      _sessionUserId = normalized;
    }

    if (_messages.isEmpty) {
      final greeting =
          _hasOpenedBeforeForUser ? returningUserMessage : welcomeMessage;
      _hasOpenedBeforeForUser = true;
      _messages.add(
        GearMessage(
          id: _nextId(),
          text: greeting,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  /// Clears every cached message and resets active user scoping (called on logout / switch).
  void clearSession() {
    _sessionUserId = null;
    _hasOpenedBeforeForUser = false;
    _messages.clear();
  }

  String _nextId() => 'gear_${DateTime.now().microsecondsSinceEpoch}_${++_msgSeq}';

  /// Resolves the canonical active user identifier without trusting any user input.
  String? _resolveAuthenticatedUserId() {
    final supaUid = AuthService.instance.currentUser?.id;
    if (supaUid != null && supaUid.isNotEmpty) return supaUid;
    return _sessionUserId;
  }

  /// Sends [userMessage] to the authenticated `gear-chat` Edge Function and appends
  /// the grounded reply to the current user's isolated session.
  Future<GearMessage> sendMessage(
    String rawText, {
    String? activeVehicleId,
    String? expectedUserId,
  }) async {
    final clean = rawText.trim();
    if (clean.isEmpty) {
      throw ArgumentError('Message cannot be empty.');
    }

    final currentUid = expectedUserId ?? _resolveAuthenticatedUserId();
    if (currentUid == null || currentUid.isEmpty) {
      throw StateError('Please sign in to chat with Gear.');
    }

    ensureUserSession(currentUid);

    final historyPayload = _messages
        .where((m) => !m.isError)
        .skip(_messages.length > 8 ? _messages.length - 8 : 0)
        .map(
          (m) => {
            'role': m.isUser ? 'user' : 'assistant',
            'content': m.text,
          },
        )
        .toList();

    _messages.add(
      GearMessage(
        id: _nextId(),
        text: clean,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );

    try {
      final response = _customTransport != null
          ? await _customTransport!(
              message: clean,
              history: historyPayload,
              activeVehicleId: activeVehicleId,
            )
          : await _invokeSupabaseEdgeFunction(
              message: clean,
              history: historyPayload,
              activeVehicleId: activeVehicleId,
            );

      // Verify response still belongs to the same active session (guard async logout/switch).
      if (_sessionUserId != currentUid) {
        throw StateError('Session changed during response.');
      }
      if (response.scopedUserId != null &&
          response.scopedUserId != currentUid) {
        throw StateError('User scope mismatch rejected.');
      }

      final assistantMsg = GearMessage(
        id: _nextId(),
        text: response.reply.isNotEmpty ? response.reply : unavailableDataMessage,
        isUser: false,
        timestamp: DateTime.now(),
        suggestedAction: response.suggestedAction,
        actionLabel: response.actionLabel,
        quickReplies: response.quickReplies,
      );
      _messages.add(assistantMsg);
      return assistantMsg;
    } catch (e) {
      debugPrint('GearChatService error: $e');
      if (_sessionUserId != currentUid) {
        rethrow;
      }
      final errMsg = GearMessage(
        id: _nextId(),
        text: errorMessage,
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      );
      _messages.add(errMsg);
      return errMsg;
    }
  }

  Future<GearChatResponse> _invokeSupabaseEdgeFunction({
    required String message,
    required List<Map<String, String>> history,
    String? activeVehicleId,
  }) async {
    if (!AuthService.isSupabaseInitialized) {
      throw StateError('Supabase is not initialized.');
    }

    final client = Supabase.instance.client;
    var session = client.auth.currentSession;
    if (session == null) {
      try {
        final refreshed = await client.auth.refreshSession();
        session = refreshed.session;
      } catch (_) {}
    }
    if (session == null) {
      throw StateError('User session unavailable.');
    }

    final response = await client.functions.invoke(
      'gear-chat',
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
      body: {
        'message': message,
        'history': history,
        if (activeVehicleId != null && activeVehicleId.isNotEmpty)
          'activeVehicleId': activeVehicleId,
      },
    );

    if (response.status < 200 || response.status >= 300) {
      throw Exception('gear-chat status ${response.status}');
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return GearChatResponse.fromJson(data);
    }
    if (data is Map) {
      return GearChatResponse.fromJson(Map<String, dynamic>.from(data));
    }
    throw const FormatException('Unexpected gear-chat response shape.');
  }
}
