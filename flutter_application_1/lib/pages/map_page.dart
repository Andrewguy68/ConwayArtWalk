import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/pages/event_page.dart';
import 'package:flutter_application_1/Widgets/button_setup.dart';
import 'package:flutter_application_1/pages/about_page.dart';
import 'package:flutter_application_1/pages/Main_menu.dart';
import 'package:flutter_application_1/pages/map_build.dart';
import 'package:flutter_application_1/models/pin.dart';
import 'package:flutter_application_1/firestore_service.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_application_1/pages/add_pin.dart';
import 'package:flutter_application_1/Widgets/app_title.dart';

class MapSetup extends StatefulWidget {
  const MapSetup({super.key});

  @override
  State<MapSetup> createState() => _MapSetupState();
}

class _MapSetupState extends State<MapSetup> {
  // pins will now come from firestore and they will replace the hardcoded ones
  // not final so it can read again after a new pin is saved
  late Future<List<Pin>> _pinsFuture = FirestoreService().getPins();

  // which pin types are showing
  final Set<String> _visibleTypes = {...kAllPinTypes};

  // is the signed in user an admin? decides if the add pin button shows
  late final Future<bool> _isAdminFuture = AuthService().isAdmin();

  // lets us read the center of the map when an admin places a pin
  final MapController _mapController = MapController();

  // true while an admin is choosing where a new pin goes
  bool _placing = false;
  bool _showSurveyHint = true;

  @override
  // https://api.flutter.dev/flutter/scheduler/SchedulerBinding/addPostFrameCallback.html 
  void initState() { 
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showSurvey();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // Opens a popup containing the navigation buttons.
  void _showMenu() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NavStart().buildNavButton(dialogContext, 'Map!', MapSetup(), Icons.map_outlined, closePopupFirst: true, colorScheme: Scheme.primary),
              NavStart().buildNavButton(dialogContext, 'Event List!', EventPage(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.secondary),
              NavStart().buildNavButton(dialogContext, 'About Page!', AboutPage(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.tertiary),
              NavStart().buildNavButton(dialogContext, 'Back to Menu!', MainMenu(), Icons.abc, closePopupFirst: true, colorScheme: Scheme.secondary),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Close', style: Theme.of(context).textTheme.bodyLarge,),
          ),
        ],
      ),
    );
  }

  void _showSurvey() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Please take our survey!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        content: Text('We would like to hear your feedback about the art walk!', style: Theme.of(context).textTheme.bodyLarge,),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await launchUrl(
                Uri.parse('https://form.jotform.com/260534978822063'),
              );
            },
            child: Text('Take Survey!', style: Theme.of(context).textTheme.bodyLarge,),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Close', style: Theme.of(context).textTheme.bodyLarge,),
          ),
          
        ],
      ),
    );
  }

  void _startPlacing() => setState(() => _placing = true);

  void _cancelPlacing() => setState(() => _placing = false);

  // the crosshair is always at the center of the map, so that is the spot
  Future<void> _confirmPlacing() async {
    final center = _mapController.camera.center;
    setState(() => _placing = false);

    // the form hands back the new pin, or null if it was cancelled
    final pin = await showModalBottomSheet<Pin>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddPinForm(lat: center.latitude, long: center.longitude),
    );
    if (pin == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirestoreService().addPin(pin);
      // read the pins again so the new one shows up with its real id
      setState(() {
        _pinsFuture = FirestoreService().getPins();
      });
      messenger.showSnackBar(const SnackBar(content: Text('Pin added.')));
    } catch (e) {
      debugPrint('Could not save pin: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the pin. Please try again.')),
      );
    }
  }

  // shown at the top while an admin is placing a pin
  Widget _placementBanner() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Move the map so the dot is where the pin goes. Zoom in for a more exact spot.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            TextButton(
              onPressed: _cancelPlacing,
              child: Text('Cancel', style: Theme.of(context).textTheme.bodyLarge),
            ),
          ],
        ),
      ),
    );
  }

  // fixed in the middle of the screen, the dot is the exact spot
  Widget _crosshair() {
    const pinSize = 40.0;
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // the pin is moved up so its tip is on the dot
          Transform.translate(
            offset: const Offset(0, -pinSize / 2),
            child: const Icon(Icons.location_pin, size: pinSize, color: Colors.red),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  // short label for the type shown in the details
  String _typeLabel(String type) {
    switch (type) {
      case 'music':
        return 'Live music';
      case 'accessibility':
        return 'Accessibility';
      default:
        return 'Art booth';
    }
  }

  // 9:30 AM style time from a DateTime
  String _formatTime(DateTime time) {
    return TimeOfDay.fromDateTime(time).format(context);
  }

  // pops up the details when a pin is tapped
    // pops up the details when a pin is tapped
  Future<void> _showPinDetails(Pin pin) async {
    if (_showTapHint) setState(() => _showTapHint = false);
    final textTheme = Theme.of(context).textTheme;
    // only admins get the remove button
    final isAdmin = await _isAdminFuture;
    if (!mounted) return;

    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pin.title, style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                _typeLabel(pin.type),
                style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (pin.description.isNotEmpty)
                Text(pin.description, style: textTheme.bodyLarge),
              if (pin.boothNum != null)
                Text('Booth ${pin.boothNum}', style: textTheme.bodyLarge),
              if (pin.startTime != null && pin.endTime != null)
                Text(
                  '${_formatTime(pin.startTime!)} - ${_formatTime(pin.endTime!)}',
                  style: textTheme.bodyLarge,
                ),
              // admins only
              if (isAdmin) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(sheetContext, 'remove'),
                    icon: const Icon(Icons.delete_outline),
                    label: Text('Remove pin', style: textTheme.bodyLarge),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(sheetContext).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    // the sheet is closed, so ask before removing
    if (result == 'remove' && mounted) await _confirmRemovePin(pin);
  }

  // asks first, because removing a pin can't be undone
  Future<void> _confirmRemovePin(Pin pin) async {
    final textTheme = Theme.of(context).textTheme;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove this pin?', style: textTheme.headlineMedium),
        content: Text(
          '"${pin.title}" will be removed for everyone. This can\'t be undone.',
          style: textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: textTheme.bodyLarge),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text('Remove', style: textTheme.bodyLarge),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirestoreService().deletePin(pin.id);
      // read the pins again so the removed one goes away
      setState(() {
        _pinsFuture = FirestoreService().getPins();
      });
      messenger.showSnackBar(const SnackBar(content: Text('Pin removed.')));
    } catch (e) {
      debugPrint('Could not remove pin: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not remove the pin. Please try again.')),
      );
    }
  }

  Widget _tapHint() {
    return Material(
      color: Colors.black87,
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tap a pin to see details',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 20),
              tooltip: 'Dismiss',
              onPressed: () => setState(() => _showTapHint = false),
            ),
          ],
        ),
      ),
    );
  }

  // row of widgets to adjust visibility
  Widget _filterBar() {
    const labels = {
      'booth': 'Booths',
      'music': 'Music',
      // 'accessibility': 'Accessibility',
    };
    const labelColors = {
      'booth': Colors.red,
      'music': Color.fromARGB(255, 166, 67, 216),
    };
    return Wrap(
      spacing: 8,
      children: [
        Chip(
          label: Text(
            'Accessibility',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          backgroundColor: Colors.blue,
        ),
        for (final entry in labels.entries)
          FilterChip(
            label: Text(entry.value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white)),
            backgroundColor: labelColors[entry.key],
            selectedColor: labelColors[entry.key],
            selected: _visibleTypes.contains(entry.key),
            onSelected: (isOn) {
              setState(() {
                if (isOn) {
                  _visibleTypes.add(entry.key);
                } else {
                  _visibleTypes.remove(entry.key);
                }
              });
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppTitle(),
        centerTitle: true,
        actions: [
          // only admins see the add pin button, and not while placing a pin
          FutureBuilder<bool>(
            future: _isAdminFuture,
            builder: (context, snapshot) {
              if (snapshot.data != true || _placing) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.add_location_alt),
                tooltip: 'Add pin',
                onPressed: _startPlacing,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: _showMenu,
          ),
        ],
      ),
      // map shows first, then pins
      body: FutureBuilder<List<Pin>>(
        future: _pinsFuture,
        builder: (context, snapshot) {
          // errors
          if (snapshot.hasError) {
            debugPrint('Could not load pins: ${snapshot.error}');
          }
          final pins = snapshot.data ?? const <Pin>[];
          return Stack(
            fit: StackFit.expand,
            children: [
              MapBuild().build(
                context,
                pins: pins,
                visibleTypes: _visibleTypes,
                // pins can't be tapped while an admin is placing a new one
                onPinTap: _placing ? null : _showPinDetails,
                mapController: _mapController,
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: _placing ? _placementBanner() : _filterBar(),
              ),
              // the crosshair and the confirm button only show while placing a pin
              if (_showTapHint && !_placing && pins.isNotEmpty)
                Positioned(
                  bottom: 24,
                  left: 16,
                  right: 88,
                  child: Center(child: _tapHint()),
                ),
              if (_placing) _crosshair(),
              if (_placing)
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FilledButton.icon(
                      onPressed: _confirmPlacing,
                      icon: const Icon(Icons.check),
                      label: Text('Place pin here', style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: _placing
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_showSurveyHint) ...[
                  Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 12,
                        top: 4,
                        bottom: 4,
                        right: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Take our survey!',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _showSurveyHint = false),
                            tooltip: 'Dismiss',
                            icon: const Icon(Icons.close, size: 18),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                FloatingActionButton(
                  onPressed: _showSurvey,
                  tooltip: 'Please take our survey!',
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.question_answer),
                ),
              ],
            ),
    );
  }
}
