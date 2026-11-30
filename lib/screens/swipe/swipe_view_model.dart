import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rango_app/data/category_repository.dart';
import 'package:rango_app/data/history_repository.dart';
import 'package:rango_app/data/sound_player.dart';
import 'package:rango_app/models/category_tree.dart';
import 'package:rango_app/models/food_category.dart';
import 'package:rango_app/models/history_entry.dart';
import 'package:rango_app/models/like_game.dart';
import 'package:rango_app/models/like_state.dart';
import 'package:rango_app/screens/swipe/swipe_state.dart';

final swipeViewModelProvider =
    AsyncNotifierProvider<SwipeViewModel, SwipeState>(SwipeViewModel.new);

/// Shuffles the deck of cards. Tests override it to keep the seed order.
final deckRandomProvider = Provider<Random>((ref) => Random());

class SwipeViewModel extends AsyncNotifier<SwipeState> {
  late CategoryTree _tree;
  late LikeGame _game;

  @override
  Future<SwipeState> build() async {
    final categories = await ref.watch(categoryRepositoryProvider).fetchAll();
    _tree = CategoryTree(categories);
    return _initialState();
  }

  /// Picks Salgado or Doce at the root and deals that group's cards.
  void choose(FoodCategory group) {
    final current = state.requireValue;
    if (current.game != null || !current.options.contains(group)) return;

    _game = LikeGame(
      _tree.childrenOf(group),
      random: ref.read(deckRandomProvider),
    );
    state = AsyncData(
      current.copyWith(
        current: group,
        options: const [],
        history: [...current.history, group],
        game: _game.start(),
      ),
    );
  }

  /// Swipe right (or the heart button) on the card on top.
  // Closures, not tear-offs: `_game` is unset until the user picks a group.
  void like() => _swipe((game) => _game.like(game), Sound.like);

  /// Swipe left (or the X button) on the card on top.
  void pass() => _swipe((game) => _game.pass(game), Sound.pass);

  void reset() => state = AsyncData(_initialState());

  void _swipe(LikeState Function(LikeState) apply, Sound sound) {
    final current = state.requireValue;
    final game = current.game;
    if (game == null || game.isOver) return;

    final next = apply(game);
    // Fire and forget: the player never throws and the swipe must not wait.
    unawaited(
      ref
          .read(soundPlayerProvider)
          .play(next.winner != null ? Sound.win : sound),
    );
    final winner = next.winner;
    state = AsyncData(
      current.copyWith(
        history: [...current.history, game.current],
        game: next,
        result: winner,
        decisionId: winner == null ? null : _saveDecision(winner),
      ),
    );
  }

  /// The match goes to the Histórico right away. Returns its id.
  String _saveDecision(FoodCategory winner) {
    final now = DateTime.now();
    // Unique enough inside one person's own collection.
    final id = '${now.microsecondsSinceEpoch}';
    // Fire and forget: the recorder never throws and the swipe must not wait.
    unawaited(
      ref.read(decisionRecorderProvider)(
        HistoryEntry(id: id, foodId: winner.id, decidedAt: now),
      ),
    );
    return id;
  }

  SwipeState _initialState() =>
      SwipeState(current: _tree.root, options: _tree.childrenOf(_tree.root));
}
