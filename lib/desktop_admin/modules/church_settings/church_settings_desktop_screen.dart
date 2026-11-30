import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/theme_mode_provider.dart';
import '../../../core/widgets/premium_image_picker_field.dart';
import '../../../features/admin_console/domain/entities/church_settings.dart';
import '../../../features/admin_console/presentation/providers/admin_church_settings_provider.dart';
import '../../../features/admin_console/presentation/providers/church_settings_form_view_model.dart';
import '../dashboard/broadcast_status.dart';
import '../dashboard/dashboard_widgets.dart' show signalColor;

/// Desktop settings, laid out like a product's settings page: a section
/// list on the left, one card per section on the right, and a save bar that
/// appears only when something changed. (Mobile keeps its single form.)
class ChurchSettingsDesktopScreen extends ConsumerWidget {
  const ChurchSettingsDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSettings = ref.watch(adminChurchSettingsProvider);
    return asyncSettings.when(
      data: (settings) => _SettingsPage(settings: settings),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Couldn't load the church settings."),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () => ref.invalidate(adminChurchSettingsProvider),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Section { profile, contact, online, appearance, system }

extension on _Section {
  String get label => switch (this) {
    _Section.profile => 'Church profile',
    _Section.contact => 'Contact',
    _Section.online => 'Online presence',
    _Section.appearance => 'Appearance',
    _Section.system => 'System',
  };

  IconData get icon => switch (this) {
    _Section.profile => Icons.church_outlined,
    _Section.contact => Icons.contact_phone_outlined,
    _Section.online => Icons.public,
    _Section.appearance => Icons.palette_outlined,
    _Section.system => Icons.dns_outlined,
  };
}

class _SettingsPage extends ConsumerStatefulWidget {
  const _SettingsPage({required this.settings});

  final ChurchSettings settings;

  @override
  ConsumerState<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<_SettingsPage> {
  late final Map<String, TextEditingController> _c = {
    'church_name': TextEditingController(text: widget.settings.churchName),
    'about_text': TextEditingController(text: widget.settings.aboutText ?? ''),
    'logo_url': TextEditingController(text: widget.settings.logoUrl ?? ''),
    'address': TextEditingController(text: widget.settings.address ?? ''),
    'phone': TextEditingController(text: widget.settings.phone ?? ''),
    'email': TextEditingController(text: widget.settings.email ?? ''),
    'website_url': TextEditingController(text: widget.settings.websiteUrl ?? ''),
    'facebook_url': TextEditingController(text: widget.settings.facebookUrl ?? ''),
    'instagram_url': TextEditingController(text: widget.settings.instagramUrl ?? ''),
    'youtube_url': TextEditingController(text: widget.settings.youtubeUrl ?? ''),
  };
  late Map<String, String> _saved = {for (final e in _c.entries) e.key: e.value.text};
  final Map<_Section, GlobalKey> _anchors = {for (final s in _Section.values) s: GlobalKey()};
  final ScrollController _scroll = ScrollController();
  _Section _current = _Section.profile;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    for (final controller in _c.values) {
      controller.addListener(_onEdit);
    }
    _scroll.addListener(_trackSection);
  }

  @override
  void dispose() {
    for (final controller in _c.values) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  bool get _dirty => _c.entries.any((e) => e.value.text != _saved[e.key]);

  void _onEdit() => setState(() {});

  /// Highlights the section whose card is at the top of the view.
  void _trackSection() {
    _Section best = _current;
    double bestTop = double.negativeInfinity;
    for (final s in _Section.values) {
      final RenderObject? box = _anchors[s]!.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final double top = box.localToGlobal(Offset.zero).dy;
      if (top <= 220 && top > bestTop) {
        bestTop = top;
        best = s;
      }
    }
    if (best != _current) setState(() => _current = best);
  }

  void _jumpTo(_Section s) {
    setState(() => _current = s);
    final BuildContext? ctx = _anchors[s]!.currentContext;
    if (ctx != null) {
      unawaited(Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic));
    }
  }

  void _discard() {
    for (final e in _c.entries) {
      e.value.text = _saved[e.key]!;
    }
    setState(() => _nameError = null);
  }

  Future<void> _save() async {
    final String name = _c['church_name']!.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'The church needs a name.');
      _jumpTo(_Section.profile);
      return;
    }
    setState(() => _nameError = null);
    String? orNull(String key) {
      final String v = _c[key]!.text.trim();
      return v.isEmpty ? null : v;
    }

    await ref.read(churchSettingsFormViewModelProvider.notifier).save({
      'church_name': name,
      for (final key in _c.keys.where((k) => k != 'church_name')) key: orNull(key),
    });
    if (!mounted) return;
    final state = ref.read(churchSettingsFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error is Failure ? failureMessage(error) : 'Saving failed. Please try again.')),
      );
      return;
    }
    setState(() => _saved = {for (final e in _c.entries) e.key: e.value.text});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  @override
  Widget build(BuildContext context) {
    final bool saving = ref.watch(churchSettingsFormViewModelProvider.select((s) => s.isLoading));
    return LayoutBuilder(
      builder: (context, c) {
        final bool showNav = c.maxWidth >= 980;
        final bool twoColumns = c.maxWidth >= 760;
        final Widget content = SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 120),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionCard(
                    key: _anchors[_Section.profile],
                    section: _Section.profile,
                    description: 'How the church appears in the members app.',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 200,
                          child: PremiumImagePickerField(
                            label: 'Logo',
                            controller: _c['logo_url']!,
                            storageFolder: 'church-settings',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        Expanded(
                          child: Column(
                            children: [
                              _Field(label: 'Church name', controller: _c['church_name']!, errorText: _nameError),
                              const SizedBox(height: AppSpacing.md),
                              _Field(
                                label: 'About',
                                hint: 'A short welcome shown on the About page.',
                                controller: _c['about_text']!,
                                maxLines: 5,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    key: _anchors[_Section.contact],
                    section: _Section.contact,
                    description: 'Where members can find and reach the church.',
                    child: _Grid(
                      twoColumns: twoColumns,
                      children: [
                        _Field(
                          label: 'Street address',
                          controller: _c['address']!,
                          icon: Icons.place_outlined,
                          wide: true,
                        ),
                        _Field(label: 'Phone', controller: _c['phone']!, icon: Icons.call_outlined),
                        _Field(label: 'Email', controller: _c['email']!, icon: Icons.mail_outline),
                      ],
                    ),
                  ),
                  _SectionCard(
                    key: _anchors[_Section.online],
                    section: _Section.online,
                    description: 'Links shown in the members app. Live services stay inside the app.',
                    child: _Grid(
                      twoColumns: twoColumns,
                      children: [
                        _Field(
                          label: 'Website',
                          controller: _c['website_url']!,
                          icon: Icons.language,
                          hint: 'https://',
                        ),
                        _Field(
                          label: 'YouTube',
                          controller: _c['youtube_url']!,
                          icon: Icons.smart_display_outlined,
                          hint: 'https://youtube.com/@',
                        ),
                        _Field(
                          label: 'Facebook',
                          controller: _c['facebook_url']!,
                          icon: Icons.facebook,
                          hint: 'https://facebook.com/',
                        ),
                        _Field(
                          label: 'Instagram',
                          controller: _c['instagram_url']!,
                          icon: Icons.camera_alt_outlined,
                          hint: 'https://instagram.com/',
                        ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    key: _anchors[_Section.appearance],
                    section: _Section.appearance,
                    description: 'Applies to this admin app straight away, on this computer.',
                    child: const _ThemeChooser(),
                  ),
                  _SectionCard(
                    key: _anchors[_Section.system],
                    section: _Section.system,
                    description: 'The self-hosted services this app talks to. Read only.',
                    child: const _SystemStatus(),
                  ),
                ],
              ),
            ),
          ),
        );

        return Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showNav) _SectionNav(current: _current, onSelect: _jumpTo, dirty: _dirty),
                Expanded(child: content),
              ],
            ),
            // Save bar: only when there is something to save.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              left: showNav ? 248 : AppSpacing.xl,
              right: AppSpacing.xl,
              bottom: _dirty ? AppSpacing.lg : -96,
              child: _SaveBar(saving: saving, onDiscard: _discard, onSave: _save),
            ),
          ],
        );
      },
    );
  }
}

class _SectionNav extends StatelessWidget {
  const _SectionNav({required this.current, required this.onSelect, required this.dirty});

  final _Section current;
  final ValueChanged<_Section> onSelect;
  final bool dirty;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      width: 232,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.sm, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in _Section.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Material(
                color: s == current ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelect(s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                    child: Row(
                      children: [
                        Icon(s.icon, size: 18, color: s == current ? scheme.primary : scheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          s.label,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: s == current ? FontWeight.w700 : FontWeight.w500,
                            color: s == current ? scheme.onPrimaryContainer : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (dirty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: signalColor(context, Signal.checking)),
                const SizedBox(width: AppSpacing.sm),
                Text('Unsaved changes', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.description, required this.child, super.key});

  final _Section section;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.label, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(description, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
          ],
        ),
      ),
    );
  }
}

/// Two columns when there's room; a field marked [_Field.wide] spans both.
class _Grid extends StatelessWidget {
  const _Grid({required this.twoColumns, required this.children});

  final bool twoColumns;
  final List<_Field> children;

  @override
  Widget build(BuildContext context) {
    if (!twoColumns) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            children[i],
          ],
        ],
      );
    }
    final List<Widget> rows = [];
    final List<_Field> pending = [];
    void flush() {
      if (pending.isEmpty) return;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: pending[0]),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: pending.length > 1 ? pending[1] : const SizedBox.shrink()),
          ],
        ),
      );
      pending.clear();
    }

    for (final f in children) {
      if (f.wide) {
        flush();
        rows.add(f);
      } else {
        pending.add(f);
        if (pending.length == 2) flush();
      }
    }
    flush();
    return Column(
      children: [
        for (int i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          rows[i],
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.maxLines = 1,
    this.errorText,
    this.wide = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final int maxLines;
  final String? errorText;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: text.bodyMedium,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            errorText: errorText,
            prefixIcon: icon == null ? null : Icon(icon, size: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _ThemeChooser extends ConsumerWidget {
  const _ThemeChooser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(appThemeModeProvider);
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.computer), label: Text('Match Windows')),
        ],
        selected: {mode},
        onSelectionChanged: (s) => ref.read(appThemeModeProvider.notifier).setThemeMode(s.first),
      ),
    );
  }
}

class _SystemStatus extends ConsumerWidget {
  const _SystemStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Signal? server = ref.watch(serverHealthProvider).value;
    final Signal? tv = ref.watch(tvChannelSignalProvider).value;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    Widget row(String label, String value, {Signal? signal, String? statusText}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: SelectableText(value, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
          if (statusText != null) ...[
            Icon(Icons.circle, size: 10, color: signalColor(context, signal ?? Signal.checking)),
            const SizedBox(width: 6),
            Text(statusText, style: text.bodySmall),
            const SizedBox(width: AppSpacing.sm),
          ],
          IconButton(
            tooltip: 'Copy',
            icon: const Icon(Icons.copy, size: 16),
            onPressed: value.isEmpty ? null : () => Clipboard.setData(ClipboardData(text: value)),
          ),
        ],
      ),
    );

    String label(Signal? s) => switch (s) {
      Signal.up => 'Healthy',
      Signal.down => 'Not responding',
      Signal.off => 'Off air',
      null => 'Checking…',
      _ => 'Unknown',
    };

    return Column(
      children: [
        row('Media server', Env.mediaServerBaseUrl, signal: server, statusText: label(server)),
        Divider(height: 1, color: scheme.outlineVariant),
        row('Live streams', Env.mediaLiveBaseUrl),
        Divider(height: 1, color: scheme.outlineVariant),
        row(
          '24/7 channel',
          Env.tvChannelHlsUrl ?? 'Not configured',
          signal: tv,
          statusText: tv == Signal.up ? 'On air' : label(tv),
        ),
      ],
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.saving, required this.onDiscard, required this.onSave});

  final bool saving;
  final VoidCallback onDiscard;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.bottomLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Material(
          color: scheme.inverseSurface,
          elevation: 6,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'You have unsaved changes',
                    style: TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: saving ? null : onDiscard,
                  style: TextButton.styleFrom(foregroundColor: scheme.onInverseSurface),
                  child: const Text('Discard'),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: saving ? null : onSave,
                  child: Text(saving ? 'Saving…' : 'Save changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
