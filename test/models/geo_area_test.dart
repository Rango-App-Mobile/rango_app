import 'package:flutter_test/flutter_test.dart';
import 'package:rango_app/models/geo_area.dart';
import 'package:rango_app/models/geo_point.dart';

const _area = GeoArea(
  southWest: GeoPoint(lat: -30.1, lng: -51.3),
  northEast: GeoPoint(lat: -30, lng: -51.1),
);

void main() {
  test('contains the points inside it, edges included', () {
    expect(_area.contains(const GeoPoint(lat: -30.05, lng: -51.2)), isTrue);
    expect(_area.contains(const GeoPoint(lat: -30.1, lng: -51.1)), isTrue);
  });

  test('leaves out the points beyond any side', () {
    for (final point in const [
      GeoPoint(lat: -29.9, lng: -51.2),
      GeoPoint(lat: -30.2, lng: -51.2),
      GeoPoint(lat: -30.05, lng: -51.4),
      GeoPoint(lat: -30.05, lng: -51),
    ]) {
      expect(_area.contains(point), isFalse, reason: '$point');
    }
  });

  test('has its center in the middle', () {
    expect(_area.center.lat, closeTo(-30.05, 1e-9));
    expect(_area.center.lng, closeTo(-51.2, 1e-9));
  });
}
