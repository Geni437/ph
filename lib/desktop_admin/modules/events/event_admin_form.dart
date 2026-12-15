import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/premium_date_time_field.dart';
import '../../../core/widgets/premium_image_picker_field.dart';
import '../../../features/events/data/repositories/events_repository_impl.dart';
import '../../../features/events/domain/entities/church_event.dart';
import '../../widgets/admin_field.dart';

/// Create or edit an event. Saves through the events repository and calls
/// [onSaved] on success; a refused save stays open with the reason.
class EventAdminForm extends ConsumerStatefulWidget {
  const EventAdminForm({required this.onSaved, this.existing, super.key});

  final ChurchEvent? existing;
  final VoidCallback onSaved;

  @override
  ConsumerState<EventAdminForm> createState() => _EventAdminFormState();
}

DateTime _defaultStart() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1, 18);
}

class _EventAdminFormState extends ConsumerState<EventAdminForm> {
  late final ChurchEvent? _e = widget.existing;
  late final TextEditingController _title = TextEditingController(text: _e?.title ?? '');
  late final TextEditingController _cover = TextEditingController(text: _e?.imageUrl ?? '');
  late final TextEditingController _place = TextEditingController(text: _e?.location ?? '');
  late final TextEditingController _address = TextEditingController(text: _e?.address ?? '');
  late final TextEditingController _map = TextEditingController(text: _e?.mapUrl ?? '');
  late final TextEditingController _about = TextEditingController(text: _e?.description ?? '');
  late DateTime _starts = _e?.startsAt ?? _defaultStart();
  late DateTime? _ends = _e?.endsAt;
  late bool _published = _e?.isPublished ?? false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final TextEditingController c in [_title, _cover, _place, _address, _map, _about]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final Result<void> result = await ref
        .read(eventsRepositoryProvider)
        .saveEvent(
          EventDraft(
            id: _e?.id,
            title: _title.text,
            startsAt: _starts,
            endsAt: _ends,
            description: _about.text,
            location: _place.text,
            address: _address.text,
            mapUrl: _map.text,
            imageUrl: _cover.text,
            isPublished: _published,
          ),
        );
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    setState(() {
      _saving = false;
      _error = failure == null ? null : failureMessage(failure);
    });
    if (failure == null) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AdminField(label: 'Title', controller: _title, hint: 'Youth night'),
        gap,
        PremiumImagePickerField(label: 'Cover picture', controller: _cover, storageFolder: 'events', height: 112),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PremiumDateTimeField(label: 'Starts', value: _starts, onChanged: (v) => setState(() => _starts = v)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PremiumDateTimeField(
                    label: 'Ends (optional)',
                    value: _ends,
                    onChanged: (v) => setState(() => _ends = v),
                  ),
                  if (_ends != null)
                    TextButton(onPressed: () => setState(() => _ends = null), child: const Text('Clear end time')),
                ],
              ),
            ),
          ],
        ),
        gap,
        AdminField(label: 'Place name', controller: _place, hint: 'Main hall'),
        gap,
        AdminField(label: 'Address', controller: _address, hint: 'Street and town', helper: 'Used for directions.'),
        gap,
        AdminField(
          label: 'Map link (optional)',
          controller: _map,
          hint: 'https://maps.app.goo.gl/…',
          helper: 'Paste a Google Maps link. Without one, directions search the address.',
        ),
        gap,
        AdminField(label: 'About this event', controller: _about, maxLines: 5),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Published'),
          subtitle: const Text('Members see it in the app.'),
          value: _published,
          onChanged: (v) => setState(() => _published = v),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: text.bodyMedium?.copyWith(color: scheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save event'),
          ),
        ),
      ],
    );
  }
}
