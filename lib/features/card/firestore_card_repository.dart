import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'card_model.dart';
import 'card_repository.dart';

/// The real database: Cloud Firestore, collection `cards`.
/// One document = one portfolio; the document id is the portfolio id
/// that is written on the sticker.
///
/// Who may read or change what is decided by `firestore.rules` on the
/// server, not by this code (only the owner can change a portfolio).
///
/// Every method turns Firebase errors into a [CardException] with a
/// friendly message, so the screens can show it directly.
class FirestoreCardRepository extends CardRepository {
  FirestoreCardRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// How long to wait for the server before giving up. Without this,
  /// saving with no internet would show a spinner forever.
  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _cards =>
      _firestore.collection('cards');

  @override
  bool get isDemo => false;

  /// READ (list): only my portfolios. The rules also check this: a query
  /// that could return someone else's portfolio is refused.
  @override
  Future<List<CardModel>> myCards(String ownerId) {
    return _guard(() async {
      final query = await _cards
          .where('ownerId', isEqualTo: ownerId)
          .get()
          .timeout(_timeout);

      final cards = <CardModel>[];
      for (final doc in query.docs) {
        try {
          cards.add(CardModel.fromFirestore(doc));
        } on FormatException {
          // A broken document is skipped, so one bad entry never hides
          // the whole list.
        }
      }
      // Newest first. Sorted here, so Firestore needs no extra index.
      cards.sort((a, b) {
        final aTime = a.updatedAt ?? a.createdAt ?? DateTime(2000);
        final bTime = b.updatedAt ?? b.createdAt ?? DateTime(2000);
        return bTime.compareTo(aTime);
      });
      return cards;
    });
  }

  /// READ (one): null when the id does not exist (e.g. it was deleted).
  @override
  Future<CardModel?> getCard(String id) {
    return _guard(() async {
      final snapshot = await _cards.doc(id).get().timeout(_timeout);
      if (!snapshot.exists) return null;
      try {
        return CardModel.fromFirestore(snapshot);
      } on FormatException {
        return null; // broken data counts as "not found"
      }
    });
  }

  /// CREATE: Firestore makes the id (`doc()` with no name).
  @override
  Future<CardModel> createCard(CardModel draft) {
    return _guard(() async {
      final doc = _cards.doc();
      final now = DateTime.now();
      final card = draft.copyWith(id: doc.id, createdAt: now, updatedAt: now);

      await doc
          .set({
            ...card.toFirestore(),
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .timeout(_timeout);

      notifyListeners(); // the dashboard reloads
      return card;
    });
  }

  /// UPDATE: replaces the fields; `createdAt` stays as it was.
  @override
  Future<void> updateCard(CardModel card) {
    return _guard(() async {
      await _cards
          .doc(card.id)
          .update({
            ...card.toFirestore(),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .timeout(_timeout);
      notifyListeners();
    });
  }

  /// DELETE: the sticker still has the link, but the public page will
  /// show "Portfolio not found".
  @override
  Future<void> deleteCard(String id) {
    return _guard(() async {
      await _cards.doc(id).delete().timeout(_timeout);
      notifyListeners();
    });
  }

  /// Runs [action] and turns any error into a friendly [CardException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const CardException(
        'The server is not answering. Check your internet connection '
        'and try again.',
      );
    } on FirebaseException catch (error) {
      throw CardException(_messageFor(error.code));
    }
  }

  /// Firebase error codes -> messages a normal user understands.
  static String _messageFor(String code) {
    return switch (code) {
      'permission-denied' => 'You are not allowed to do that.',
      'not-found' => 'That portfolio does not exist anymore.',
      'unavailable' => 'Check your internet connection and try again.',
      'unauthenticated' => 'Please sign in again.',
      'resource-exhausted' => 'Too many requests. Please try again later.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}
