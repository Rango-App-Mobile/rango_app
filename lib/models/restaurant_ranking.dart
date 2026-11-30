import 'package:rango_app/models/geo_area.dart';
import 'package:rango_app/models/geo_point.dart';
import 'package:rango_app/models/restaurant.dart';

/// R4: nearest first; the map opens with the places within 10 km of the person
/// and then follows what is visible (docs/contexto.md §7).
abstract final class RestaurantRanking {
  static const searchRadiusMeters = 10000;

  /// Fills each place's distance from [origin] and sorts nearest first (ties
  /// by name).
  static List<Restaurant> rank(Iterable<Restaurant> places, GeoPoint origin) {
    final ranked =
        [
          for (final place in places)
            place.copyWith(distanceMeters: origin.distanceTo(place.location)),
        ]..sort((a, b) {
          final byDistance = a.distanceMeters.compareTo(b.distanceMeters);
          return byDistance != 0 ? byDistance : a.name.compareTo(b.name);
        });
    return List.unmodifiable(ranked);
  }

  /// The [ranked] places within [searchRadiusMeters] of the person.
  static List<Restaurant> nearby(Iterable<Restaurant> ranked) =>
      List.unmodifiable(
        ranked.where((place) => place.distanceMeters <= searchRadiusMeters),
      );

  /// The [ranked] places that [area] shows, however far from the person.
  static List<Restaurant> inside(Iterable<Restaurant> ranked, GeoArea area) =>
      List.unmodifiable(ranked.where((p) => area.contains(p.location)));

  /// The place nearest to [point]; null without places.
  static Restaurant? closestTo(Iterable<Restaurant> places, GeoPoint point) {
    Restaurant? closest;
    var best = double.infinity;
    for (final place in places) {
      final distance = point.distanceTo(place.location);
      if (distance < best) {
        closest = place;
        best = distance;
      }
    }
    return closest;
  }
}
