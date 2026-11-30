import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rango_app/core/error/failure.dart';
import 'package:rango_app/data/history_repository.dart';
import 'package:rango_app/models/history_entry.dart';
import 'package:rango_app/models/order_channel.dart';

/// One document per decision in `users/{uid}/sessions/{autoId}`.
class FirestoreHistoryRepository implements HistoryRepository {
  FirestoreHistoryRepository(
    this._firestore, {
    this.timeout = const Duration(seconds: 10),
  });

  final FirebaseFirestore _firestore;
  final Duration timeout;

  CollectionReference<Map<String, dynamic>> _sessions(String uid) =>
      _firestore.collection('users').doc(uid).collection('sessions');

  @override
  Future<List<HistoryEntry>> fetchAll(String uid) async {
    try {
      // ponytail: newest 100 only; paginate when someone has more.
      final snapshot = await _sessions(uid)
          .orderBy('decidedAt', descending: true)
          .limit(100)
          // A save still waiting for the server has no decidedAt yet.
          .get(
            const GetOptions(
              serverTimestampBehavior: ServerTimestampBehavior.estimate,
            ),
          )
          .timeout(timeout);
      return [for (final doc in snapshot.docs) ?_parse(doc.id, doc.data())];
    } on FirebaseException catch (e) {
      throw e.code == 'unavailable'
          ? const NetworkFailure()
          : const UnexpectedFailure();
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  /// [HistoryEntry.decidedAt] is ignored: the server picks the time, so a
  /// decision completed by an order takes the time of the order.
  @override
  Future<void> save(String uid, HistoryEntry entry) async {
    // Not awaited: Firestore applies the write locally at once, but the
    // future only completes when the server confirms, never while offline.
    unawaited(_add(uid, entry));
  }

  Future<void> _add(String uid, HistoryEntry entry) async {
    try {
      final data = {
        'foodId': entry.foodId,
        'restaurantId': ?entry.restaurantId,
        'restaurantName': ?entry.restaurantName,
        'cuisine': ?entry.cuisine,
        'channel': ?entry.channel?.name,
        'decidedAt': FieldValue.serverTimestamp(),
      };
      if (entry.id.isEmpty) {
        await _sessions(uid).add(data);
      } else {
        await _sessions(uid).doc(entry.id).set(data);
      }
    } on FirebaseException {
      // A lost decision is not worth interrupting the order for.
    }
  }

  /// A document without a food or a date, or with an unknown channel, is
  /// skipped, not fatal.
  HistoryEntry? _parse(String id, Map<String, dynamic> data) {
    if (data case {
      'foodId': final String foodId,
      'decidedAt': final Timestamp decidedAt,
    }) {
      final channelName = data['channel'];
      final channel = OrderChannel.values.asNameMap()[channelName];
      if (channelName != null && channel == null) return null;
      return HistoryEntry(
        id: id,
        foodId: foodId,
        restaurantId: _text(data['restaurantId']),
        restaurantName: _text(data['restaurantName']),
        cuisine: _text(data['cuisine']),
        channel: channel,
        decidedAt: decidedAt.toDate(),
      );
    }
    return null;
  }

  static String? _text(Object? value) => value is String ? value : null;
}
