import 'package:cloud_firestore/cloud_firestore.dart';

// someone who signed up as an artist and is waiting for an admin to approve them
class ArtistRequest {
  // also the document id
  final String email; 
  final DateTime? requestedAt;

  const ArtistRequest({required this.email, this.requestedAt});

  factory ArtistRequest.fromMap(String id, Map<String, dynamic> data) {
    return ArtistRequest(
      email: data['email'] as String? ?? id,
      requestedAt: (data['requestedAt'] as Timestamp?)?.toDate(),
    );
  }
}