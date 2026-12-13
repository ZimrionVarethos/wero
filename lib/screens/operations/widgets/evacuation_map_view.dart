import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../services/map_tile_client.dart';
import '../../../core/providers/volunteer_providers.dart';
import '../../../models/evacuation_point.dart';
import '../../../models/public_sos_event.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';
import 'active_route_banner.dart';
import 'active_volunteer_banner.dart';
import 'evacuation_map_markers.dart';
import 'map_layer_button.dart';
import 'map_location_button.dart';
import 'map_zoom_controls.dart';
import 'offline_map_button.dart';

class EvacuationMapView extends StatefulWidget {
  const EvacuationMapView({
    super.key,
    required this.points,
    required this.onPointSelected,
    this.activeRoutePoint,
    this.onClearRoute,
    this.initialCenter = const LatLng(-7.7956, 110.3695),
    this.userLocation = const LatLng(-7.7956, 110.3695),
    this.onLocationSynced,
    this.publicSosList,
    this.onSosSelected,
    this.activeVolunteerMission,
    this.onClearVolunteerRoute,
    this.onVolunteerArrived,
    this.onDownloadOfflineMap,
  });

  final List<EvacuationPoint> points;
  final ValueChanged<EvacuationPoint> onPointSelected;
  final EvacuationPoint? activeRoutePoint;
  final VoidCallback? onClearRoute;
  final LatLng initialCenter;
  final LatLng userLocation;
  final ValueChanged<LatLng>? onLocationSynced;
  final List<PublicSosEvent>? publicSosList;
  final ValueChanged<PublicSosEvent>? onSosSelected;
  final ActiveVolunteerMission? activeVolunteerMission;
  final VoidCallback? onClearVolunteerRoute;
  final VoidCallback? onVolunteerArrived;
  final VoidCallback? onDownloadOfflineMap;

  @override
  State<EvacuationMapView> createState() => _EvacuationMapViewState();
}

class _EvacuationMapViewState extends State<EvacuationMapView> {
  late final MapController _mapController;
  late final MapTileClient _tileClient;
  late final NetworkTileProvider _tileProvider;
  late LatLng _currentLocation;
  late EvacuationMapStyle _currentStyle;
  bool _configLoading = false;
  bool _userSelectedStyle = false;
  String? _tileError;
  int _tileRevision = 0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _currentLocation = widget.userLocation;
    _currentStyle = AppConfig.mapConfiguration.defaultStyle;
    _tileClient = MapTileClient(
      onFailure: (uri, status) {
        final currentSource = _currentStyle.usesMapbox
            ? uri.path.contains('/${_currentStyle.styleId}/tiles/')
            : uri.host == 'tile.openstreetmap.org';
        if (!currentSource) return;
        _reportTileFailure(status, _tileRevision);
      },
    );
    _tileProvider = NetworkTileProvider(
      httpClient: _tileClient,
      cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
        maxCacheSize: 100 * 1024 * 1024,
      ),
      silenceExceptions: true,
      attemptDecodeOfHttpErrorResponses: false,
    );
    _loadConfiguration();
  }

  Future<void> _loadConfiguration({bool force = false}) async {
    if (_configLoading) return;
    setState(() => _configLoading = true);
    await AppConfig.loadDynamicConfig(force: force);
    if (!mounted) return;
    setState(() {
      _configLoading = false;
      if (!_userSelectedStyle ||
          (_currentStyle.usesMapbox && !AppConfig.isMapboxConfigured)) {
        _currentStyle = AppConfig.mapConfiguration.defaultStyle;
      }
      _tileError = null;
      _tileRevision++;
    });
  }

  void _changeStyle(EvacuationMapStyle style) {
    if (style.usesMapbox && !AppConfig.isMapboxConfigured) return;
    setState(() {
      _userSelectedStyle = true;
      _currentStyle = style;
      _tileError = null;
      _tileRevision++;
    });
  }

  void _onTileError(Object error, int revision) {
    _reportTileFailure(
      error is NetworkImageLoadException ? error.statusCode : null,
      revision,
    );
  }

  void _reportTileFailure(int? status, int revision) {
    if (_tileError != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || revision != _tileRevision || _tileError != null) return;
      setState(() {
        final denied = status == 401 || status == 403;
        _tileError = denied && _currentStyle.usesMapbox
            ? 'Mapbox menolak akses peta. Gunakan OpenStreetMap atau coba lagi setelah akses diperbarui.'
            : 'Peta belum dapat dimuat. Periksa koneksi, coba lagi, atau pilih tampilan lain.';
      });
    });
  }

  @override
  void dispose() {
    _tileClient.close();
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant EvacuationMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userLocation != oldWidget.userLocation) {
      _currentLocation = widget.userLocation;
      if (widget.activeRoutePoint == null &&
          widget.activeVolunteerMission == null) {
        _mapController.move(_currentLocation, 14.0);
      }
    }
    final newRoute = widget.activeRoutePoint;
    if (newRoute != null &&
        newRoute != oldWidget.activeRoutePoint &&
        newRoute.latitude != null &&
        newRoute.longitude != null) {
      _mapController.move(
        LatLng(newRoute.latitude!, newRoute.longitude!),
        14.5,
      );
    }
    final newMission = widget.activeVolunteerMission;
    if (newMission != null &&
        newMission.event.id != oldWidget.activeVolunteerMission?.event.id) {
      _mapController.move(
        LatLng(newMission.event.latitude, newMission.event.longitude),
        15.0,
      );
    }
  }

  List<LatLng> _buildRoutePath(LatLng start, LatLng end) => <LatLng>[];

  @override
  Widget build(BuildContext context) {
    final validPoints = widget.points
        .where((p) => p.latitude != null && p.longitude != null)
        .toList();
    final targetPoint = widget.activeRoutePoint;
    final targetLatLng =
        (targetPoint?.latitude != null && targetPoint?.longitude != null)
        ? LatLng(targetPoint!.latitude!, targetPoint.longitude!)
        : null;

    final mission = widget.activeVolunteerMission;
    final missionLatLng = mission != null
        ? LatLng(mission.event.latitude, mission.event.longitude)
        : null;

    final routePoints = missionLatLng != null
        ? _buildRoutePath(_currentLocation, missionLatLng)
        : (targetLatLng != null
              ? _buildRoutePath(_currentLocation, targetLatLng)
              : <LatLng>[]);

    final tileUrl = AppConfig.mapConfiguration.tileUrl(_currentStyle);
    final tileRevision = _tileRevision;

    final effectiveTarget = missionLatLng ?? targetLatLng;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: effectiveTarget ?? _currentLocation,
            initialZoom: effectiveTarget != null ? 14.5 : 12.5,
            minZoom: 4.0,
            maxZoom: 18.0,
          ),
          children: [
            TileLayer(
              key: ValueKey('map-tiles-$_tileRevision-${_currentStyle.name}'),
              urlTemplate: tileUrl,
              panBuffer: 0,
              errorTileCallback: (_, error, _) =>
                  _onTileError(error, tileRevision),
              evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
              tileDisplay: const TileDisplay.fadeIn(
                duration: Duration(milliseconds: 180),
              ),
              userAgentPackageName: 'com.siagaku.wero',
              tileProvider: _tileProvider,
            ),
            if (routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routePoints,
                    strokeWidth: 5.5,
                    color: mission != null
                        ? AppColors.awas
                        : AppColors.chartBlue,
                    borderStrokeWidth: 2.5,
                    borderColor: Colors.white,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                EvacuationMapMarkers.buildUserMarker(_currentLocation),
                ...validPoints.map(
                  (point) => EvacuationMapMarkers.buildFacilityMarker(
                    point: point,
                    isSelected: targetPoint?.id == point.id,
                    onTap: () => widget.onPointSelected(point),
                  ),
                ),
                if (widget.publicSosList != null)
                  ...widget.publicSosList!.map(
                    (sos) => EvacuationMapMarkers.buildPublicSosMarker(
                      latitude: sos.latitude,
                      longitude: sos.longitude,
                      isSelected: mission?.event.id == sos.id,
                      onTap: () => widget.onSosSelected?.call(sos),
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (mission != null && missionLatLng != null)
          ActiveVolunteerBanner(
            event: mission.event,
            targetLatLng: missionLatLng,
            userLocation: _currentLocation,
            status: mission.status,
            onMarkArrived: () => widget.onVolunteerArrived?.call(),
            onClearRoute: () => widget.onClearVolunteerRoute?.call(),
          )
        else if (targetPoint != null && targetLatLng != null)
          ActiveRouteBanner(
            point: targetPoint,
            targetLatLng: targetLatLng,
            userLocation: _currentLocation,
            onClearRoute: widget.onClearRoute,
          ),
        if (widget.onDownloadOfflineMap != null && effectiveTarget == null)
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.pagePadding,
            child: OfflineMapButton(onTap: widget.onDownloadOfflineMap!),
          ),
        Positioned(
          top: effectiveTarget == null ? AppSpacing.sm : 108,
          right: AppSpacing.pagePadding,
          child: MapLayerButton(
            selectedStyle: _currentStyle,
            mapboxAvailable: AppConfig.isMapboxConfigured,
            loading: _configLoading,
            onStyleChanged: _changeStyle,
          ),
        ),
        Positioned(
          bottom: AppSpacing.lg,
          left: AppSpacing.pagePadding,
          child: MapLocationButton(
            onLocationSynced: (loc) {
              setState(() => _currentLocation = loc);
              widget.onLocationSynced?.call(loc);
              _mapController.move(loc, 15.0);
            },
          ),
        ),
        MapZoomControls(
          mapController: _mapController,
          targetLocation: _currentLocation,
        ),
        if (_tileError != null)
          Positioned(
            top: effectiveTarget == null ? 70 : 164,
            left: 16,
            right: 16,
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tileError!, style: AppTextStyles.bodySecondary),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => _loadConfiguration(force: true),
                        child: const Text('Coba lagi'),
                      ),
                      if (_currentStyle.usesMapbox)
                        TextButton(
                          onPressed: () =>
                              _changeStyle(EvacuationMapStyle.openStreetMap),
                          child: const Text('Pakai OpenStreetMap'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          bottom: 3,
          left: 8,
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => launchUrl(
                Uri.parse(
                  _currentStyle.usesMapbox
                      ? 'https://www.mapbox.com/about/maps/'
                      : 'https://www.openstreetmap.org/copyright',
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Text(
                  _currentStyle.usesMapbox
                      ? '© Mapbox © OpenStreetMap'
                      : '© OpenStreetMap',
                  style: AppTextStyles.caption.copyWith(fontSize: 10),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
