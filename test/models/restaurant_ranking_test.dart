import 'package:flutter_test/flutter_test.dart';
import 'package:rango_app/models/geo_area.dart';
import 'package:rango_app/models/geo_point.dart';
import 'package:rango_app/models/restaurant.dart';
import 'package:rango_app/models/restaurant_ranking.dart';

const _origin = GeoPoint(lat: 0, lng: 0);

// One degree of latitude is ~111194.9 m, so place it meters / 111194.9 north.
Restaurant _at(String name, double meters) => Restaurant(
  placeId: name,
  name: name,
  location: GeoPoint(lat: meters / 111194.9266, lng: 0),
);

void main() {
  group('RestaurantRanking', () {
    test('nearby drops places farther than 10 km', () {
      final nearby = RestaurantRanking.nearby(
        RestaurantRanking.rank([
          _at('near', 1000),
          _at('far', 10100),
        ], _origin),
      );
      expect(nearby.map((r) => r.name), ['near']);
    });

    test('nearby keeps a place right at the 10 km limit', () {
      final nearby = RestaurantRanking.nearby(
        RestaurantRanking.rank([_at('edge', 9999.999)], _origin),
      );
      expect(nearby.single.distanceMeters, closeTo(10000, 0.01));
    });

    test('inside keeps only what the area shows, however far', () {
      final ranked = RestaurantRanking.rank([
        _at('near', 1000),
        _at('far', 30000),
      ], _origin);
      const area = GeoArea(
        southWest: GeoPoint(lat: 0.2, lng: -0.1),
        northEast: GeoPoint(lat: 0.3, lng: 0.1),
      );
      expect(RestaurantRanking.inside(ranked, area).map((r) => r.name), [
        'far',
      ]);
    });

    test('closestTo picks the place nearest the point, or none', () {
      final places = [_at('a', 100), _at('b', 5000)];
      expect(
        RestaurantRanking.closestTo(places, _at('x', 4000).location)?.name,
        'b',
      );
      expect(RestaurantRanking.closestTo(const [], _origin), isNull);
    });

    test('sorts nearest first and breaks ties by name', () {
      final ranked = RestaurantRanking.rank([
        _at('c', 2000),
        _at('b', 500),
        _at('a', 500),
      ], _origin);
      expect(ranked.map((r) => r.name), ['a', 'b', 'c']);
    });

    test('fills distanceMeters from the origin', () {
      final ranked = RestaurantRanking.rank([_at('x', 1500)], _origin);
      expect(ranked.single.distanceMeters, closeTo(1500, 0.5));
    });

    test('rank keeps every place, however many and however far', () {
      final places = [for (var i = 0; i < 30; i++) _at('p$i', 1000.0 * i)];
      expect(RestaurantRanking.rank(places, _origin), hasLength(30));
    });

    test('returns an unmodifiable list', () {
      final ranked = RestaurantRanking.rank([_at('x', 10)], _origin);
      expect(() => ranked.add(_at('y', 20)), throwsUnsupportedError);
    });
  });
}
