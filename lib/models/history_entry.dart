import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rango_app/models/order_channel.dart';

part 'history_entry.freezed.dart';

/// One decision in the Histórico: the food the session converged on and when,
/// plus the restaurant and how it was reached once the person orders. Saved in
/// `users/{uid}/sessions` (`docs/contexto.md` §8).
@freezed
abstract class HistoryEntry with _$HistoryEntry {
  const factory HistoryEntry({
    /// Empty for a decision not saved yet: the repository picks one.
    required String id,

    /// Id of the `FoodCategory` that won the session, e.g. "spaghetti".
    required String foodId,
    required DateTime decidedAt,

    /// The three below are null until the person orders or calls.
    String? restaurantId,
    String? restaurantName,
    OrderChannel? channel,

    /// Kind of place and neighborhood, e.g. "Italiana · Moinhos de Vento".
    String? cuisine,
  }) = _HistoryEntry;
}
