// the three visiability choices for pins
enum PinVisibility { always, zoomedOut, zoomedIn }

// zoomedOut = general area pin, hides once the map reaches detailZoom
// zoomedIn = individual pin, shows once the map reaches detailZoom
({double? showAtZoom, double? hideAtZoom}) zoomRangeFor(
  PinVisibility visibility,
  double detailZoom,
) {
  switch (visibility) {
    case PinVisibility.always:
      return (showAtZoom: null, hideAtZoom: null);
    case PinVisibility.zoomedOut:
      return (showAtZoom: null, hideAtZoom: detailZoom);
    case PinVisibility.zoomedIn:
      return (showAtZoom: detailZoom, hideAtZoom: null);
  }
}