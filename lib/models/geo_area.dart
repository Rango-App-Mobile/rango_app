import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rango_app/models/geo_point.dart';

part 'geo_area.freezed.dart';

/// A rectangle of the map, such as what is visible on screen.
// ponytail: does not wrap around the antimeridian; the places are local.
@freezed
abstract class GeoArea with _$GeoArea {
  const factory GeoArea({
    required GeoPoint southWest,
    required GeoPoint northEast,
  }) = _GeoArea;
  const GeoArea._();

  bool contains(GeoPoint point) =>
      point.lat >= southWest.lat &&
      point.lat <= northEast.lat &&
      point.lng >= southWest.lng &&
      point.lng <= northEast.lng;

  GeoPoint get center => GeoPoint(
    lat: (southWest.lat + northEast.lat) / 2,
    lng: (southWest.lng + northEast.lng) / 2,
  );
}
