import 'package:flutter/material.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/Widgets/button_setup.dart';
import 'package:flutter_application_1/firestore_service.dart';
import 'package:flutter_application_1/models/art_walk_event.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/pages/Main_menu.dart';
import 'package:flutter_application_1/pages/about_page.dart';
import 'package:flutter_application_1/pages/map_page.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  final FirestoreService _firestore =
      FirestoreService(); //logic for fetching and saving events from Firestore
  late Future<List<ArtWalkEvent>> _eventsFuture;
  late final Future<bool> _isAdminFuture = AuthService()
      .isAdmin(); //Checks if the user is an admin to enable editing features

  @override
  void initState() {
    super.initState();
    _eventsFuture = _firestore.getEvents();
  }

  void _showMenu() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NavStart().buildNavButton(
                dialogContext,
                'Map!',
                const MapSetup(),
                Icons.map_outlined,
                closePopupFirst: true,
                colorScheme: Scheme.primary,
              ),
              NavStart().buildNavButton(
                dialogContext,
                'Event List!',
                const EventPage(),
                Icons.abc,
                closePopupFirst: true,
                colorScheme: Scheme.secondary,
              ),
              NavStart().buildNavButton(
                dialogContext,
                'About Page!',
                const AboutPage(),
                Icons.abc,
                closePopupFirst: true,
                colorScheme: Scheme.tertiary,
              ),
              NavStart().buildNavButton(
                dialogContext,
                'Back to Menu!',
                const MainMenu(),
                Icons.abc,
                closePopupFirst: true,
                colorScheme: Scheme.secondary,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _section(String name, Color color, {Color textColor = Colors.white}) {
    return Container(
      margin: const EdgeInsets.only(top: 24, bottom: 4),
      padding: const EdgeInsets.fromLTRB(24, 10, 28, 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Text(
        name.toUpperCase(),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.normal,
          color: textColor,
        ),
      ),
    );
  }

  Widget _venue(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 2),
      child: Text(
        name,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontSize: 28, color: Colors.white),
      ),
    );
  }

  Widget _event(
    ArtWalkEvent event, {
    required bool isAdmin,
    required int index,
  }) {
    final parts = event.title.split('*');
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 4, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(right: 6), child: Text('• ')),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  for (var i = 0; i < parts.length; i++)
                    TextSpan(
                      text: parts[i],
                      style: i.isOdd
                          ? const TextStyle(fontStyle: FontStyle.italic)
                          : null,
                    ),
                ],
              ),
            ),
          ),
          if (isAdmin) ...[
            IconButton(
              tooltip: 'Edit event',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              onPressed: () => _editEvent(index, event),
              icon: const Icon(
                Icons.edit_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            IconButton(
              tooltip: 'Delete event',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              onPressed: () => _deleteEvent(index),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _venueColor(String venue, int index) {
    if (venue.startsWith('Simon Park')) return const Color(0xFF627d4e);
    if (venue.startsWith('Conductor')) return const Color(0xFF63a6f2);
    const colors = [
      Color(0xFFffb809),
      Color(0xFFa3448b),
      Color(0xFF627d4e),
      Color(0xFF63a6f2),
    ];
    return colors[index % colors.length];
  }

  Widget _schedule(List<ArtWalkEvent> events, bool isAdmin) {
    final grouped = <String, List<ArtWalkEvent>>{};
    for (final event in events) {
      grouped.putIfAbsent(event.venue, () => []).add(event);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isAdmin)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _editEvent(null, null),
                icon: const Icon(Icons.add),
                label: const Text('Add event'),
              ),
            ),
          ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              isAdmin
                  ? 'No events yet. Add an event to publish the schedule.'
                  : 'The event schedule has not been posted yet.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: Colors.white),
            ),
          ),
        for (final entry in grouped.entries) ...[
          _section(
            entry.key.split(' - ').first,
            _venueColor(entry.key, grouped.keys.toList().indexOf(entry.key)),
            textColor: entry.key.startsWith('Conductor')
                ? Colors.black
                : Colors.white,
          ),
          _venue(
            entry.key.contains(' - ')
                ? entry.key.substring(entry.key.indexOf(' - ') + 3)
                : entry.key,
          ),
          for (var i = 0; i < entry.value.length; i++)
            _event(
              entry.value[i],
              isAdmin: isAdmin,
              index: events.indexOf(entry.value[i]),
            ),
        ],
      ],
    );
  }

  Future<void> _editEvent(int? index, ArtWalkEvent? initial) async {
    final event = await showDialog<ArtWalkEvent>(
      context: context,
      builder: (_) => _EventEditorDialog(initial: initial),
    );
    if (event == null || !mounted) return;

    final events = List<ArtWalkEvent>.of(await _eventsFuture);
    if (!mounted) return;
    if (index == null) {
      events.add(event);
    } else {
      events[index] = event;
    }
    await _saveEvents(
      events,
      index == null ? 'Event added.' : 'Event updated.',
    );
  }

  Future<void> _deleteEvent(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: const Text(
          'This event will be removed from the public schedule.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final events = List<ArtWalkEvent>.of(await _eventsFuture);
    if (!mounted) return;
    events.removeAt(index);
    await _saveEvents(events, 'Event deleted.');
  }

  Future<void> _saveEvents(
    List<ArtWalkEvent> events,
    String successMessage,
  ) async {
    try {
      await _firestore.saveEvents(events);
      if (!mounted) return;
      setState(() => _eventsFuture = _firestore.getEvents());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      debugPrint('Could not save event schedule: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Something went wrong.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Events',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to menu',
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const MainMenu()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: _showMenu,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1d1abc), Color(0xFF63a6f2)],
          ),
        ),
        child: DefaultTextStyle(
          style:
              Theme.of(context).textTheme.headlineMedium ?? const TextStyle(),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/ArtWalkLogo-Dark.png',
                      height: 160,
                    ),
                  ),
                  FutureBuilder<List<ArtWalkEvent>>(
                    future: _eventsFuture,
                    builder: (context, eventsSnapshot) {
                      if (eventsSnapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Text(
                                'Something went wrong.',
                                style: TextStyle(color: Colors.white),
                              ),
                              TextButton(
                                onPressed: () => setState(
                                  () => _eventsFuture = _firestore.getEvents(),
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }
                      if (!eventsSnapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      return FutureBuilder<bool>(
                        future: _isAdminFuture,
                        builder: (context, adminSnapshot) {
                          final isAdmin = adminSnapshot.data == true;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (adminSnapshot.hasError)
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text(
                                    'Something went wrong.',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              _schedule(eventsSnapshot.data!, isAdmin),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EventEditorDialog extends StatefulWidget {
  const _EventEditorDialog({this.initial});

  final ArtWalkEvent? initial;

  @override
  State<_EventEditorDialog> createState() => _EventEditorDialogState();
}

class _EventEditorDialogState extends State<_EventEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _venueController;
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _venueController = TextEditingController(text: initial?.venue ?? '');
    _titleController = TextEditingController(text: initial?.title ?? '');
  }

  @override
  void dispose() {
    _venueController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Add event' : 'Edit event'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _venueController,
                decoration: const InputDecoration(
                  labelText: 'Venue',
                  hintText: 'e.g. Simon Park - Kris Allen Stage',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Event name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              ArtWalkEvent(
                venue: _venueController.text.trim(),
                title: _titleController.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
