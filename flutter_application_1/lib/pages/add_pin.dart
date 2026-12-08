import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/pin.dart';
import 'package:flutter_application_1/models/pin_visibility.dart';
import 'package:flutter_application_1/pages/map_build.dart';

// form an admin fills out after choosing a spot on the map
// closes with the new Pin, or null if it was cancelled
class AddPinForm extends StatefulWidget {
  final double lat;
  final double long;

  const AddPinForm({super.key, required this.lat, required this.long});

  @override
  State<AddPinForm> createState() => _AddPinFormState();
}

class _AddPinFormState extends State<AddPinForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _boothNumController = TextEditingController();

  String _type = 'booth';
  PinVisibility _visibility = PinVisibility.always;
  DateTime? _start;
  DateTime? _end;
  String? _timeError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _boothNumController.dispose();
    super.dispose();
  }

  // picks a date, then a time, and puts them together
  Future<DateTime?> _pickDateTime(DateTime? current) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current ?? now),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // checks the form, then closes with the new pin
  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_type == 'music') {
      if (_start == null || _end == null) {
        setState(() => _timeError = 'Pick a start and an end time.');
        return;
      }
      if (!_end!.isAfter(_start!)) {
        setState(() => _timeError = 'The end has to be after the start.');
        return;
      }
    }

    final range = zoomRangeFor(_visibility, kDetailZoom);
    final boothNum = _boothNumController.text.trim();

    final pin = Pin(
      // firestore makes the real id when it is saved
      id: '', 
      type: _type,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      lat: widget.lat,
      long: widget.long,
      boothNum: _type == 'booth' && boothNum.isNotEmpty ? boothNum : null,
      startTime: _type == 'music' ? _start : null,
      endTime: _type == 'music' ? _end : null,
      showAtZoom: range.showAtZoom,
      hideAtZoom: range.hideAtZoom,
    );
    Navigator.pop(context, pin);
  }

  // button that shows the picked date and time, or asks for one
  Widget _timeButton(String label, DateTime? value, VoidCallback onPressed) {
    final loc = MaterialLocalizations.of(context);
    final text = value == null
        ? 'Pick ${label.toLowerCase()} time'
        : '$label: ${loc.formatMediumDate(value)} '
            '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
    return OutlinedButton(onPressed: onPressed, child: Text(text));
  }

  String _visibilityHelp(PinVisibility visibility) {
    switch (visibility) {
      case PinVisibility.always:
        return 'Shows at every zoom level.';
      case PinVisibility.zoomedOut:
        return 'Shows for a general area, and hides once you zoom in.';
      case PinVisibility.zoomedIn:
        return 'Shows an individual spot once you zoom in.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      // keeps the form above the keyboard
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add a pin', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Spot: ${widget.lat.toStringAsFixed(6)}, ${widget.long.toStringAsFixed(6)}',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),

              // what kind of pin
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'booth', label: Text('Booth')),
                  ButtonSegment(value: 'music', label: Text('Music')),
                  ButtonSegment(value: 'accessibility', label: Text('Access')),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
              ),

              // booths only
              if (_type == 'booth') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _boothNumController,
                  decoration: const InputDecoration(labelText: 'Booth number (optional)'),
                ),
              ],

              // music only
              if (_type == 'music') ...[
                const SizedBox(height: 12),
                _timeButton('Start', _start, () async {
                  final picked = await _pickDateTime(_start);
                  if (picked != null) {
                    setState(() {
                      _start = picked;
                      _timeError = null;
                    });
                  }
                }),
                _timeButton('End', _end, () async {
                  final picked = await _pickDateTime(_end ?? _start);
                  if (picked != null) {
                    setState(() {
                      _end = picked;
                      _timeError = null;
                    });
                  }
                }),
                if (_timeError != null)
                  Text(
                    _timeError!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],

              const SizedBox(height: 16),
              Text('When should it show?', style: textTheme.bodyLarge),
              const SizedBox(height: 8),
              SegmentedButton<PinVisibility>(
                segments: const [
                  ButtonSegment(value: PinVisibility.always, label: Text('Always')),
                  ButtonSegment(value: PinVisibility.zoomedOut, label: Text('Zoomed out')),
                  ButtonSegment(value: PinVisibility.zoomedIn, label: Text('Zoomed in')),
                ],
                selected: {_visibility},
                onSelectionChanged: (selection) =>
                    setState(() => _visibility = selection.first),
              ),
              const SizedBox(height: 4),
              Text(_visibilityHelp(_visibility), style: textTheme.bodySmall),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: textTheme.bodyLarge),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _save,
                    child: Text('Save pin', style: textTheme.bodyLarge),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}