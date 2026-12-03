import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

// each pin is one item on the map
// can be a booth, live music, or an accessibility point
class Pin {
  final String id;

  // pin type could be booth, music, accessibility
  final String type;
  final String title;
  final String description;

  // pin location
  final double lat;
  final double long;

  // booth only
  final String? boothNum;
  // we want booths to point to the artit's page
  // final String? vendorId;

  // music only 
  // timestamp data type btw
  final DateTime? startTime; 
  final DateTime? endTime;

  // leave both empty and the pin shows at every zoom level
  // showAtZoom: pin appears once the map zoom reaches this number
  // hideAtZoom: pin disappears same way
  final double? showAtZoom;
  final double? hideAtZoom;

  // optional rectangle for area pins, 4 corners that follow a street
  // when it is set, the map can draw a shape instead of one pin
  final List<LatLng>? corners;

  const Pin({
    // the req parts on the pin
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.lat,
    required this.long,

    // not req bc not all are booths or music
    this.boothNum,
    // this.vendorId
    this.startTime,
    this.endTime,

    // not req
    this.showAtZoom,
    this.hideAtZoom,

    this.corners,
  });

  // https://dart.dev/language/constructors#factory-constructors
  // this builds a pin from the firestore doc
  // [id] is the doc ID, seperate from the docs fields
  factory Pin.fromMap(String id, Map<String, dynamic> data) {
    return Pin(
      id: id,

      // type is defaulted to 'booth' if it doesn't have one
      type: data['type'] as String? ?? 'booth',

      // these two fallback into empty strings
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',

      // no fallback bc we need a location for the pin
      lat: (data['lat'] as num).toDouble(),
      long: (data['long'] as num).toDouble(),

      boothNum: data['boothNum'] as String?,

      // vendorId: data['vendorId'] as String?,
      // firestore timestamp into Dart date
      startTime: (data['startTime'] as Timestamp?)?.toDate(),
      endTime: (data['endTime'] as Timestamp?)?.toDate(),

      // firestore numbers can come back as int or double so cast
      showAtZoom: (data['showAtZoom'] as num?)?.toDouble(),
      hideAtZoom: (data['hideAtZoom'] as num?)?.toDouble(),

      // firestore stores each corner as a GeoPoint
      corners: (data['corners'] as List?)?.map((g) {
        final point = g as GeoPoint;
        return LatLng(point.latitude, point.longitude);
      }).toList(),
    );
  }

  // should we be showing this pin?
  bool isVisibleAt(double zoom) {
    if (showAtZoom != null && zoom < showAtZoom!) return false;
    if (hideAtZoom != null && zoom >= hideAtZoom!) return false;
    return true;
  }

  // true when this pin has enough corners to draw as a shape
  bool get hasShape => corners != null && corners!.length >= 3;

  // converts a pin to a map 
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'description': description,
      'lat': lat,
      'long': long,
      if (boothNum != null)'boothNum': boothNum,

      // https://stackoverflow.com/questions/66446873/flutter-convert-datetime-to-timestamp
      // want to convert dart to firebase
      if (startTime != null) 'startTime': Timestamp.fromDate(startTime!),
      if (endTime != null) 'endTime': Timestamp.fromDate(endTime!),

      // zoom range, only written when it's set
      if (showAtZoom != null) 'showAtZoom': showAtZoom,
      if (hideAtZoom != null) 'hideAtZoom': hideAtZoom,

      if (corners != null)
        'corners': corners!.map((c) => GeoPoint(c.latitude, c.longitude)).toList(),
    };
  }
}