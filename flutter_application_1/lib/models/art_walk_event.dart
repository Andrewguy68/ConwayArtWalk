class ArtWalkEvent {
  const ArtWalkEvent({required this.venue, required this.title});

  final String venue;
  final String title;

  factory ArtWalkEvent.fromMap(Map<String, dynamic> data) {
    final venue = data['venue'];
    final title = data['title'];
    if (venue is! String ||
        venue.trim().isEmpty ||
        title is! String ||
        title.trim().isEmpty) {
      throw const FormatException('Event venue and title are required.');
    }

    return ArtWalkEvent(venue: venue.trim(), title: title.trim());
  }

  Map<String, dynamic> toMap() => {'venue': venue, 'title': title};

  static const defaults = [
    ArtWalkEvent(
      venue: 'Simon Park - Kris Allen Stage',
      title: "The Stompin' Crows",
    ),
    ArtWalkEvent(
      venue: 'Simon Park - Kris Allen Stage',
      title: "La'Chaz Holloway",
    ),
    ArtWalkEvent(
      venue: 'Conductor - Arnold Innovations Center',
      title: "Exhibiting Artists' Booths",
    ),
    ArtWalkEvent(
      venue: 'Conductor - Arnold Innovations Center',
      title: 'Cardboard Gingerbread Houses',
    ),
  ];
}
