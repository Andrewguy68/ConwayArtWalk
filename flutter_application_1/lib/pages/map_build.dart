import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_application_1/models/pin.dart';

// have to use OpenStreetMap's - https://www.openstreetmap.org/#map=5/38.01/-95.84
// if we move to another provider, change the url and the attribution 
const String kTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

// shows this app to the tile server
const String kUserAgent = 'ConwayArtWalk-StudentApp';

// starting settings to view artwalk
final LatLng kMapCenter = LatLng(35.0908, -92.4402);
const double kInitialZoom = 17;
const double kMinZoom = 17;
const double kMaxZoom = 20;

final LatLngBounds kMapBounds = LatLngBounds(
  // SW and NE corner
  LatLng(35.0885, -92.4420),
  LatLng(35.0930, -92.4385),
);

// every pin type used for the show/hide filter
const Set<String> kAllPinTypes = {'booth', 'music', 'accessibility'};

// pin size in pixels, size changing with zooming
// we can adjust so it works nicely
const double kPinSizeZoomedOut = 48;
const double kPinSizeZoomedIn = 28;

// how area pins look: 'pin' is one marker and 'rectangle' draws the shape
// pins without corners always stay a pin
const String kAreaStyle = 'rectangle';

// the add pin form uses it for "zoomed out" and "zoomed in"
const double kDetailZoom = 19;
	
// map building
class MapBuild {
  // pins are optional, so old calls will still work
  // visibleTypes is which pin types show up
  Widget build(
    BuildContext context, {
    List<Pin> pins = const [],
    Set<String> visibleTypes = kAllPinTypes,
    void Function(Pin pin)? onPinTap,
    MapController? mapController,
  }) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: kMapCenter,
        initialZoom: kInitialZoom,
        minZoom: kMinZoom,
        maxZoom: kMaxZoom,
        cameraConstraint: CameraConstraint.containCenter(bounds: kMapBounds),
      ),
      children: [
        TileLayer(
          urlTemplate: kTileUrl,
          userAgentPackageName: kUserAgent,
        ),

        // layers draw in order, so the pins/markers will be drawn on top of the tiles
        // areas (rectangles) draw first so the pins show on top of them
        _AreaLayer(pins: pins, visibleTypes: visibleTypes, onPinTap: onPinTap),

        // pinLayer decides which pins show at the current zoom
        _PinLayer(pins: pins, visibleTypes: visibleTypes, onPinTap: onPinTap),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution('OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}

// pins that pass the type filter and are showing at this zoom
List<Pin> _visiblePins(List<Pin> pins, Set<String> visibleTypes, double zoom) {
  return pins
      .where((pin) => visibleTypes.contains(pin.type) && pin.isVisibleAt(zoom))
      .toList();
}

// MapCamera.of(context) makes this rebuild whenever the map moves or zooms.
class _PinLayer extends StatelessWidget {
  final List<Pin> pins;
  final Set<String> visibleTypes;
  final void Function(Pin pin)? onPinTap;

  const _PinLayer({
    required this.pins,
    required this.visibleTypes,
    this.onPinTap,
  });

  @override
  Widget build(BuildContext context) {
    // temp, shows the zoom in the console to check the numbers
    // debugPrint('zoom: $zoom');
    final zoom = MapCamera.of(context).zoom;

    // areas drawn as rectangles are handled by _AreaLayer, so skip them here
    final shown = _visiblePins(pins, visibleTypes, zoom)
        .where((pin) => !(kAreaStyle == 'rectangle' && pin.hasShape));

    return MarkerLayer(
      markers: shown.map((pin) => _markerFor(pin, zoom, onPinTap)).toList(),
    );
  }
}

// draws pins that have corners as rectangles, tapping one opens its details
class _AreaLayer extends StatefulWidget {
  final List<Pin> pins;
  final Set<String> visibleTypes;
  final void Function(Pin pin)? onPinTap;

  const _AreaLayer({
    required this.pins,
    required this.visibleTypes,
    this.onPinTap,
  });

  @override
  State<_AreaLayer> createState() => _AreaLayerState();
}

class _AreaLayerState extends State<_AreaLayer> {
  // tells us which area was tapped, the hit value is the pin id
  final LayerHitNotifier<String> _hitNotifier = ValueNotifier(null);

  @override
  Widget build(BuildContext context) {
    if (kAreaStyle != 'rectangle') return const SizedBox.shrink();

    final zoom = MapCamera.of(context).zoom;
    final areas = _visiblePins(widget.pins, widget.visibleTypes, zoom)
        .where((pin) => pin.hasShape)
        .toList();
    if (areas.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        final result = _hitNotifier.value;
        if (result == null || result.hitValues.isEmpty) return;
        final tapped = areas.where((pin) => pin.id == result.hitValues.first);
        if (tapped.isNotEmpty) widget.onPinTap?.call(tapped.first);
      },
      child: PolygonLayer<String>(
        hitNotifier: _hitNotifier,
        polygons: [
          for (final pin in areas)
            Polygon<String>(
              points: pin.corners!,
              color: _colorFor(pin.type).withValues(alpha: 0.35),
              borderColor: _colorFor(pin.type),
              borderStrokeWidth: 2,
              hitValue: pin.id,
            ),
        ],
      ),
    );
  }
}

// turns one of our pins into a marker on the map
Marker _markerFor(Pin pin, double zoom, void Function(Pin pin)? onTap) {
  final size = _pinSizeAt(zoom);
  return Marker(
    point: LatLng(pin.lat, pin.long),
    width: kPinSizeZoomedOut,
    height: kPinSizeZoomedOut,
    // the tip of the pin is on the coords
    alignment: Alignment.topCenter,
    child: GestureDetector(
      // opaque allows for the whole box to be tapped
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap(pin),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Icon(
          Icons.location_pin,
          size: size,
          color: _colorFor(pin.type),
        ),
      ),
    ),
  );
}

// pin size shrinks as you zoom in
double _pinSizeAt(double zoom) {
  // 0 when fully zoomed out, 1 when fully zoomed in
  final t = ((zoom - kMinZoom) / (kMaxZoom - kMinZoom)).clamp(0.0, 1.0).toDouble();
  return kPinSizeZoomedOut + (kPinSizeZoomedIn - kPinSizeZoomedOut) * t;
}

// the colors of the pins
// change to fit the colors we want
Color _colorFor(String type) {
  switch (type) {
    case 'music':
      return Colors.purple;
    case 'accessibility':
      return Colors.blue;
    default:
      // default is red, which is an art booth
      return Colors.red;
    // maybe add a 4th color for the creative cove above the default
  }
}