import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/pin.dart';
import 'package:flutter_application_1/models/about_info.dart';
import 'package:flutter_application_1/models/artist_request.dart';
import 'package:flutter_application_1/models/art_walk_event.dart';

// reading from firestore will happen here
// our screens will use this instead of firestore directly
class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<List<ArtWalkEvent>> getEvents() async {
    final doc = await db.collection('config').doc('event_schedule').get();
    if (!doc.exists) return ArtWalkEvent.defaults;

    final events = doc.data()?['events'];
    if (events is! List) {
      throw const FormatException(
        'The event schedule is not in a valid format.',
      );
    }
    return events.map((event) {
      if (event is! Map<String, dynamic>) {
        throw const FormatException('An event is not in a valid format.');
      }
      return ArtWalkEvent.fromMap(event);
    }).toList();
  }

  Future<void> saveEvents(List<ArtWalkEvent> events) async {
    await db.collection('config').doc('event_schedule').set({
      'events': events.map((event) => event.toMap()).toList(),
    });
  }

  // reads every doc in the pins 
  Future<List<Pin>> getPins() async {
    final snapshot = await db.collection('pins').get();
    final pins = <Pin>[];
    for (final doc in snapshot.docs) {
      try {
        pins.add(Pin.fromMap(doc.id, doc.data()));
      }
      catch (e) {
        // if we have one bad pin, it shouldnt break the whole thing
        debugPrint('Skipping pin ${doc.id}: $e');
      }
    }
    return pins;
  }

  // saves a new pin and gives back the id firestore made for it
  Future<String> addPin(Pin pin) async {
    final doc = await db.collection('pins').add(pin.toMap());
    return doc.id;
  }

  // removes a pin, the rules only let admins do this
  Future<void> deletePin(String id) async {
    await db.collection('pins').doc(id).delete();
  }

  // reads the about page info from config/about
  // if the doc is missing or cant be read, the defaults are used
  Future<AboutInfo> getAboutInfo() async {
    try {
      final doc = await db.collection('config').doc('about').get();
      final data = doc.data();
      if (data == null) return AboutInfo.defaults;
      return AboutInfo.fromMap(data);
    }
    catch (e) {
      debugPrint('Could not load about info: $e');
      return AboutInfo.defaults;
    }
  }

  // pending artist requests, newest first, updates live
  Stream<List<ArtistRequest>> pendingArtistRequests() {
    return db
        .collection('artist_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      final requests = snapshot.docs
          .map((doc) => ArtistRequest.fromMap(doc.id, doc.data()))
          .toList();
      // sorted here so the query doesn't need a custom index
      requests.sort((a, b) =>
          (b.requestedAt ?? DateTime(0)).compareTo(a.requestedAt ?? DateTime(0)));
      return requests;
    });
  }

  // approves an artist: adds them to approved_artists and marks the request
  Future<void> approveArtist(String email, {String? approvedBy}) async {
    final batch = db.batch();
        batch.set(
      db.collection('approved_artists').doc(email),
      {
        'approvedAt': FieldValue.serverTimestamp(),
        if (approvedBy != null) 'approvedBy': approvedBy,
      },
      SetOptions(merge: true),
    );
    batch.update(
      db.collection('artist_requests').doc(email),
      {'status': 'approved'},
    );
    await batch.commit();
  }

  // denies a request, it stays on record so it doesn't come back as pending
  Future<void> denyArtist(String email) async {
    await db.collection('artist_requests').doc(email).update({'status': 'denied'});
  }
}
