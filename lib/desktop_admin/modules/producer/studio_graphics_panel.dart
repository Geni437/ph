part of 'studio_desktop_screen.dart';

// ---------------------------------------------------------------------------
// Graphics: everything the engine draws over the programme. Each graphic is
// transparent (outlined text, the logo's own alpha) and has its own tab.

enum _Graphic {
  ticker('Ticker'),
  logo('Logo'),
  lowerThird('Lower third'),
  title('Title'),
  social('Social')
  ;

  const _Graphic(this.label);
  final String label;
}

/// Text colours that read on camera pictures.
const List<(String, String)> _textColors = [
  ('White', '#FFFFFF'),
  ('Ivory', '#F1ECE3'),
  ('Lime', '#C2DD3B'),
  ('Gold', '#E3B25C'),
  ('Black', '#111111'),
];

/// Logo sizes as a share of the picture width.
const List<(String, String, double)> _logoSizes = [('S', 'Small', 0.08), ('M', 'Medium', 0.12), ('L', 'Large', 0.18)];

const String _logoPrefKey = 'studio.logo';
const String _socialPrefKey = 'studio.social';
const String _tickerPrefKey = 'studio.ticker';

class _GraphicsPanel extends ConsumerStatefulWidget {
  const _GraphicsPanel({required this.mixer});

  final MixerState mixer;

  @override
  ConsumerState<_GraphicsPanel> createState() => _GraphicsPanelState();
}

class _GraphicsPanelState extends ConsumerState<_GraphicsPanel> {
  _Graphic _tab = _Graphic.lowerThird;
  final TextEditingController _ticker = TextEditingController();
  final TextEditingController _ltTitle = TextEditingController();
  final TextEditingController _ltSub = TextEditingController();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _titleSub = TextEditingController();
  final TextEditingController _social = TextEditingController();

  StudioController get _c => ref.read(studioControllerProvider.notifier);
  MixerState get _m => widget.mixer;

  @override
  void initState() {
    super.initState();
    // What's already on air, so an Update doesn't blank it.
    _ticker.text = _m.ticker.text;
    _ltTitle.text = _m.lowerThirdTitle;
    _ltSub.text = _m.lowerThirdSubtitle;
    _title.text = _m.title.title;
    _titleSub.text = _m.title.subtitle;
    _social.text = _m.social.handles.join(', ');
    unawaited(_restore());
  }

  /// The engine starts empty each session: bring back the last logo, ticker
  /// text and handles, which rarely change from service to service.
  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (_ticker.text.isEmpty) _ticker.text = prefs.getString(_tickerPrefKey) ?? '';
    if (_social.text.isEmpty) _social.text = prefs.getString(_socialPrefKey) ?? '';
    final List<String>? logo = prefs.getStringList(_logoPrefKey);
    if (_m.logo.path.isEmpty && logo != null && logo.length == 3) {
      _c.logo(visible: false, path: logo[0], position: logo[1], size: double.tryParse(logo[2]));
    }
  }

  Future<void> _save(String key, String value) async => (await SharedPreferences.getInstance()).setString(key, value);

  Future<void> _rememberLogo({String? path, String? position, double? size}) async {
    final MixerLogo logo = _m.logo;
    final String p = path ?? logo.path;
    if (p.isEmpty) return;
    await (await SharedPreferences.getInstance()).setStringList(_logoPrefKey, [
      p,
      position ?? logo.position,
      '${size ?? logo.size}',
    ]);
  }

  @override
  void dispose() {
    for (final c in [_ticker, _ltTitle, _ltSub, _title, _titleSub, _social]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _handles =>
      _social.text.split(RegExp(r'[,\n]')).map((h) => h.trim()).where((h) => h.isNotEmpty).take(4).toList();

  bool _onAir(_Graphic g) => switch (g) {
    _Graphic.ticker => _m.ticker.visible,
    _Graphic.logo => _m.logo.visible,
    _Graphic.lowerThird => _m.lowerThirdVisible,
    _Graphic.title => _m.title.visible,
    _Graphic.social => _m.social.visible,
  };

  String? _colorOf(_Graphic g) => switch (g) {
    _Graphic.ticker => _m.ticker.color,
    _Graphic.logo => null,
    _Graphic.lowerThird => _m.lowerThirdColor,
    _Graphic.title => _m.title.color,
    _Graphic.social => _m.social.color,
  };

  /// Changes the colour in place: on air, it shows straight away.
  void _setColor(_Graphic g, String hex) {
    switch (g) {
      case _Graphic.ticker:
        _c.ticker(visible: _m.ticker.visible, color: hex);
      case _Graphic.lowerThird:
        _c.lowerThird(
          visible: _m.lowerThirdVisible,
          title: _m.lowerThirdTitle,
          subtitle: _m.lowerThirdSubtitle,
          color: hex,
        );
      case _Graphic.title:
        _c.title(visible: _m.title.visible, title: _m.title.title, subtitle: _m.title.subtitle, color: hex);
      case _Graphic.social:
        _c.social(visible: _m.social.visible, color: hex);
      case _Graphic.logo:
        break;
    }
  }

  void _show(_Graphic g) {
    switch (g) {
      case _Graphic.ticker:
        _c.ticker(visible: true, text: _ticker.text.trim());
        unawaited(_save(_tickerPrefKey, _ticker.text.trim()));
      case _Graphic.logo:
        _c.logo(visible: true);
      case _Graphic.lowerThird:
        _c.lowerThird(visible: true, title: _ltTitle.text.trim(), subtitle: _ltSub.text.trim());
      case _Graphic.title:
        _c.title(visible: true, title: _title.text.trim(), subtitle: _titleSub.text.trim());
      case _Graphic.social:
        _c.social(visible: true, handles: _handles);
        unawaited(_save(_socialPrefKey, _handles.join(', ')));
    }
  }

  void _hide(_Graphic g) {
    switch (g) {
      case _Graphic.ticker:
        _c.ticker(visible: false);
      case _Graphic.logo:
        _c.logo(visible: false);
      case _Graphic.lowerThird:
        _c.lowerThird(visible: false, title: _m.lowerThirdTitle, subtitle: _m.lowerThirdSubtitle);
      case _Graphic.title:
        _c.title(visible: false, title: _m.title.title, subtitle: _m.title.subtitle);
      case _Graphic.social:
        _c.social(visible: false);
    }
  }

  Future<void> _chooseLogo() async {
    final XFile? picked = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'PNG or JPEG image', extensions: ['png', 'jpg', 'jpeg']),
      ],
    );
    if (picked == null) return;
    _c.logo(visible: _m.logo.visible, path: picked.path);
    await _rememberLogo(path: picked.path);
  }

  @override
  Widget build(BuildContext context) {
    final bool onAir = _onAir(_tab);
    final String? color = _colorOf(_tab);
    final bool canShow = switch (_tab) {
      _Graphic.logo => _m.logo.path.isNotEmpty && !_m.logo.visible,
      _ => true,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.studioPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.studioLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final g in _Graphic.values)
                        _GraphicTab(
                          label: g.label,
                          selected: g == _tab,
                          onAir: _onAir(g),
                          onTap: () => setState(() => _tab = g),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _body(context)),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 112,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ConsoleButton(
                          label: onAir && _tab != _Graphic.logo ? 'Update' : 'Show',
                          filled: true,
                          onPressed: canShow ? () => _show(_tab) : null,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _ConsoleButton(label: 'Hide', onPressed: onAir ? () => _hide(_tab) : null),
                        if (color != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          // Text colour for this graphic.
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final (String name, String hex) in _textColors)
                                _Swatch(
                                  name: name,
                                  color: _hexColor(hex),
                                  selected: hex.toUpperCase() == color.toUpperCase(),
                                  onTap: () => _setColor(_tab, hex),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String hint) => TextField(
    controller: c,
    style: Theme.of(context).textTheme.bodyMedium,
    decoration: InputDecoration(hintText: hint),
  );

  Widget _choices<T>(List<(String, String, T)> options, T current, ValueChanged<T> onTap) => Row(
    children: [
      for (int i = 0; i < options.length; i++)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
            child: _ChoiceBox(
              label: options[i].$1,
              tooltip: options[i].$2,
              selected: options[i].$3 == current,
              onTap: () => onTap(options[i].$3),
            ),
          ),
        ),
    ],
  );

  Widget _body(BuildContext context) {
    const SizedBox gap = SizedBox(height: AppSpacing.sm);
    switch (_tab) {
      case _Graphic.ticker:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_ticker, 'Scrolling text, e.g. Prayer night this Wednesday at 7pm'),
            gap,
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _choices<String>(
                    const [('Top', 'Along the top', 'top'), ('Bottom', 'Along the bottom', 'bottom')],
                    _m.ticker.position,
                    (p) => _c.ticker(visible: _m.ticker.visible, position: p),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 3,
                  child: _choices<int>(
                    const [('Slow', 'Slow scroll', 1), ('Normal', 'Normal scroll', 2), ('Fast', 'Fast scroll', 3)],
                    _m.ticker.speed,
                    (v) => _c.ticker(visible: _m.ticker.visible, speed: v),
                  ),
                ),
              ],
            ),
          ],
        );
      case _Graphic.logo:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CornerPicker(
              position: _m.logo.position,
              onChanged: (p) {
                _c.logo(visible: _m.logo.visible, position: p);
                unawaited(_rememberLogo(position: p));
              },
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ConsoleButton(
                    label: _m.logo.path.isEmpty ? 'Choose image' : _fileName(_m.logo.path),
                    icon: Icons.image_outlined,
                    onPressed: _chooseLogo,
                  ),
                  gap,
                  _choices<double>(
                    _logoSizes,
                    _logoSizes.map((s) => s.$3).firstWhere((v) => (v - _m.logo.size).abs() < 0.01, orElse: () => -1),
                    (v) {
                      _c.logo(visible: _m.logo.visible, size: v);
                      unawaited(_rememberLogo(size: v));
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      case _Graphic.lowerThird:
        return Column(
          children: [
            _field(_ltTitle, 'Name, e.g. Pastor John'),
            gap,
            _field(_ltSub, 'Line two, e.g. Sunday Service'),
          ],
        );
      case _Graphic.title:
        return Column(
          children: [
            _field(_title, 'Title, e.g. Welcome to Sunday Service'),
            gap,
            _field(_titleSub, 'Line two, optional'),
          ],
        );
      case _Graphic.social:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CornerPicker(
              position: _m.social.position,
              onChanged: (p) => _c.social(visible: _m.social.visible, position: p),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _field(_social, 'Instagram @awakencity, YouTube @awakencity'),
                  const SizedBox(height: 6),
                  Text(
                    'Separate handles with commas, up to four.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.studioMuted),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}

/// One graphics tab; a red dot says that graphic is on air.
class _GraphicTab extends StatelessWidget {
  const _GraphicTab({required this.label, required this.selected, required this.onAir, required this.onTap});

  final String label;
  final bool selected;
  final bool onAir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: onAir ? '$label, on air' : label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: selected ? AppColors.railAccent : Colors.transparent, width: 2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onAir) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(color: AppColors.tallyProgram, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.studioInk : AppColors.studioMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _hexColor(String hex) => Color(0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16));

String _fileName(String path) => path.split(RegExp(r'[\\/]')).last;

/// One lower-third text colour.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, required this.selected, required this.onTap});

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '$name text',
      child: Semantics(
        button: true,
        selected: selected,
        label: '$name text',
        child: InkResponse(
          onTap: onTap,
          radius: 14,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.railAccent : AppColors.studioLine,
                  width: selected ? 2 : 1,
                ),
              ),
              child: selected
                  ? Icon(
                      Icons.check,
                      size: 12,
                      color: color.computeLuminance() > 0.5 ? AppColors.studioGround : AppColors.studioInk,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small picture of the programme frame: click a corner to put the logo there.
class _CornerPicker extends StatelessWidget {
  const _CornerPicker({required this.position, required this.onChanged});

  final String position;
  final ValueChanged<String> onChanged;

  static const List<(String, String, Alignment)> _corners = [
    ('topLeft', 'Top left', Alignment.topLeft),
    ('topRight', 'Top right', Alignment.topRight),
    ('bottomLeft', 'Bottom left', Alignment.bottomLeft),
    ('bottomRight', 'Bottom right', Alignment.bottomRight),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // As wide as fits beside the controls, never taller than the panel.
        final double w = [128.0, c.maxHeight * 16 / 9].reduce((a, b) => a < b ? a : b);
        return SizedBox(
          width: w,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.studioGround,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.studioLine),
              ),
              child: Stack(
                children: [
                  for (final (String value, String label, Alignment align) in _corners)
                    Align(
                      alignment: align,
                      child: FractionallySizedBox(
                        widthFactor: 0.34,
                        heightFactor: 0.4,
                        child: Tooltip(
                          message: label,
                          child: Semantics(
                            button: true,
                            selected: value == position,
                            label: 'Logo $label',
                            child: Material(
                              color: value == position ? AppColors.railAccent : AppColors.studioRaised,
                              borderRadius: BorderRadius.circular(3),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(3),
                                onTap: () => onChanged(value),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A compact one-of-several option, e.g. a logo size.
class _ChoiceBox extends StatelessWidget {
  const _ChoiceBox({required this.label, required this.tooltip, required this.selected, required this.onTap});

  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppColors.railAccent : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: selected ? AppColors.railAccent : AppColors.studioLine),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: SizedBox(
              height: 36,
              child: Center(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.studioGround : AppColors.studioInk,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
