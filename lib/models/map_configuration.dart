enum EvacuationMapStyle {
  openStreetMap('OpenStreetMap', null),
  satellite('Satelit Mapbox', 'mapbox/satellite-streets-v12'),
  streets('Jalan Mapbox', 'mapbox/streets-v12'),
  outdoors('Topografi Mapbox', 'mapbox/outdoors-v12');

  const EvacuationMapStyle(this.label, this.styleId);
  final String label;
  final String? styleId;
  bool get usesMapbox => styleId != null;
}

class MapConfiguration {
  const MapConfiguration({this.mapboxToken = '', this.enabled = true});

  final String mapboxToken;
  final bool enabled;
  bool get supportsMapbox => enabled && mapboxToken.trim().startsWith('pk.');
  EvacuationMapStyle get defaultStyle => supportsMapbox
      ? EvacuationMapStyle.satellite
      : EvacuationMapStyle.openStreetMap;

  String tileUrl(EvacuationMapStyle style) {
    if (style.usesMapbox && !supportsMapbox) {
      throw StateError('Mapbox belum tersedia.');
    }
    if (!style.usesMapbox) {
      return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
    return 'https://api.mapbox.com/styles/v1/${style.styleId}/tiles/256/{z}/{x}/{y}@2x?access_token=${Uri.encodeQueryComponent(mapboxToken.trim())}';
  }
}
