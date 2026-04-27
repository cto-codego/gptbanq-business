// lib/firebase/notification_service.dart
//
// Central notification routing + broadcast stream singleton.
//
// Usage:
//   // Listen in any widget/bloc:
//   NotificationService.instance.messages.listen(_handleMessage);
//
//   // Register active screen context to prevent re-navigation:
//   NotificationService.instance.setActiveContext(category: 'ticket_chat', id: code);
//   NotificationService.instance.clearActiveContext(); // on dispose

import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'package:gptbanqbusiness/Models/application.dart';
import '../Screens/support_ticket/support_ticket_chat_screen.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  // Broadcast so any screen or bloc can subscribe
  final StreamController<RemoteMessage> _stream =
      StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get messages => _stream.stream;

  // De-dupe navigation
  String? _lastNavMsgId;

  // Active UI context — prevents re-opening the same screen
  String? _activeCategory;
  String? _activeId;

  /// Call from the screen that owns a specific notification category.
  /// e.g. setActiveContext(category: 'ticket_chat', id: ticketCode)
  void setActiveContext({required String category, required String id}) {
    _activeCategory = category;
    _activeId = id;
  }

  /// Call on screen dispose.
  void clearActiveContext() {
    _activeCategory = null;
    _activeId = null;
  }

  /// Entry point called by FirebaseService for every incoming message.
  void handle(RemoteMessage m) {
    _stream.add(m); // fan-out to all subscribers
    _route(m); // default screen routing
  }

  void _route(RemoteMessage m) {
    final nav = Application.navKey.currentState;
    if (nav == null) return;

    // Prevent duplicate navigation for the same message
    final msgId =
        m.messageId ?? '${m.sentTime?.millisecondsSinceEpoch}-${m.hashCode}';
    if (_lastNavMsgId == msgId) return;
    _lastNavMsgId = msgId;

    final data = m.data;
    final category = data['category']?.toString();

    // If the target screen is already active, skip navigation — let the
    // stream listener handle any refresh.
    final targetId = _extractId(category, data);
    final sameContext = category != null &&
        targetId != null &&
        category == _activeCategory &&
        targetId == _activeId;
    if (sameContext) return;

    if (category == 'ticket_chat') {
      final id = data['unique_id']?.toString();
      if (id != null && id.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          nav.push(MaterialPageRoute(
            builder: (_) =>
                SupportTicketChatScreen(ticketTitle: id, ticketCode: id),
          ));
        });
        return;
      }
    }

    // Fallback: go to dashboard
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   nav.pushNamedAndRemoveUntil('dashboard', (r) => false);
    // });
  }

  String? _extractId(String? category, Map<String, dynamic> data) {
    switch (category) {
      case 'ticket_chat':
        return data['unique_id']?.toString();
      default:
        return null;
    }
  }

  void dispose() => _stream.close();
}
