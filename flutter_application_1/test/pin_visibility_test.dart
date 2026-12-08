import 'package:flutter_application_1/models/pin.dart';
import 'package:flutter_application_1/models/pin_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('always has no zoom range', () {
    final range = zoomRangeFor(PinVisibility.always, 18);
    expect(range.showAtZoom, isNull);
    expect(range.hideAtZoom, isNull);
  });

  test('zoomed out hides at the detail zoom', () {
    final range = zoomRangeFor(PinVisibility.zoomedOut, 18);
    expect(range.showAtZoom, isNull);
    expect(range.hideAtZoom, 18);
  });

  test('zoomed in shows at the detail zoom', () {
    final range = zoomRangeFor(PinVisibility.zoomedIn, 18);
    expect(range.showAtZoom, 18);
    expect(range.hideAtZoom, isNull);
  });

  test('a zoomed out pin and a zoomed in pin never show together', () {
    Pin pinFor(({double? showAtZoom, double? hideAtZoom}) range) => Pin(
          id: 'x',
          type: 'booth',
          title: 't',
          description: 'd',
          lat: 35.09,
          long: -92.44,
          showAtZoom: range.showAtZoom,
          hideAtZoom: range.hideAtZoom,
        );
    final general = pinFor(zoomRangeFor(PinVisibility.zoomedOut, 18));
    final detailed = pinFor(zoomRangeFor(PinVisibility.zoomedIn, 18));
    for (final zoom in [17.0, 17.9, 18.0, 19.0, 20.0]) {
      expect(general.isVisibleAt(zoom) != detailed.isVisibleAt(zoom), isTrue);
    }
  });
}