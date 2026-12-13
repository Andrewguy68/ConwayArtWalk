import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/firestore_service.dart';
import 'package:flutter_application_1/models/artist_request.dart';

// admins review people who signed up as artists and approve or deny them
class ArtistRequestsPage extends StatefulWidget {
  const ArtistRequestsPage({super.key});

  @override
  State<ArtistRequestsPage> createState() => _ArtistRequestsPageState();
}

class _ArtistRequestsPageState extends State<ArtistRequestsPage> {
  final FirestoreService _service = FirestoreService();
  late final Stream<List<ArtistRequest>> _requests =
      _service.pendingArtistRequests();

  Future<bool> _confirm(String title, String body, String actionLabel) async {
    final textTheme = Theme.of(context).textTheme;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title, style: textTheme.headlineMedium),
        content: Text(body, style: textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: textTheme.bodyLarge),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(actionLabel, style: textTheme.bodyLarge),
          ),
        ],
      ),
    );
    return sure == true;
  }

  Future<void> _approve(ArtistRequest request) async {
    final ok = await _confirm(
      'Approve this artist?',
      '${request.email} will be able to log in as an artist.',
      'Approve',
    );
    if (!ok || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _service.approveArtist(
        request.email,
        approvedBy: FirebaseAuth.instance.currentUser?.email,
      );
      messenger.showSnackBar(SnackBar(content: Text('${request.email} approved.')));
    } catch (e) {
      debugPrint('Could not approve ${request.email}: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not approve. Please try again.')),
      );
    }
  }

  Future<void> _deny(ArtistRequest request) async {
    final ok = await _confirm(
      'Deny this request?',
      '${request.email} will not be able to log in as an artist.',
      'Deny',
    );
    if (!ok || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _service.denyArtist(request.email);
      messenger.showSnackBar(SnackBar(content: Text('${request.email} denied.')));
    } catch (e) {
      debugPrint('Could not deny ${request.email}: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not deny. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final loc = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Artist Requests', style: textTheme.headlineLarge),
        centerTitle: true,
      ),
      body: StreamBuilder<List<ArtistRequest>>(
        stream: _requests,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Could not load requests: ${snapshot.error}');
            return Center(child: Text('Could not load requests.', style: textTheme.bodyLarge));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!;
          if (requests.isEmpty) {
            return Center(child: Text('No requests waiting.', style: textTheme.bodyLarge));
          }
          return ListView.separated(
            itemCount: requests.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final request = requests[index];
              final when = request.requestedAt;
              return ListTile(
                title: Text(request.email, style: textTheme.bodyLarge),
                subtitle: when == null
                    ? null
                    : Text('Requested ${loc.formatMediumDate(when)}', style: textTheme.bodySmall),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Deny',
                      icon: const Icon(Icons.close),
                      onPressed: () => _deny(request),
                    ),
                    IconButton(
                      tooltip: 'Approve',
                      icon: const Icon(Icons.check),
                      onPressed: () => _approve(request),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}