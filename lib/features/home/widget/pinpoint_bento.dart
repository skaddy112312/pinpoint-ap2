import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

enum PinpointStyle { hyperBento, iosLiquidGlass, materialYou, obsidian }
enum ParticleMode { aurora, neural, prism, embers, warp, off }
enum RuleAction { proxy, direct, block }

class PinpointDesignState {
  final PinpointStyle style;
  final Color accent;
  final double glassBlur;
  final ParticleMode particleMode;
  final double particleDensity;
  final double particleSpeed;
  final String routePreset;
  final bool bypassLan;
  final bool blockAds;
  final bool directRu;
  final bool tunMode;
  final bool tlsFragment;
  final bool mux;
  final bool killSwitch;
  final bool ipv6;
  final String dnsServer;

  const PinpointDesignState({
    this.style = PinpointStyle.hyperBento,
    this.accent = const Color(0xFFC8FF00),
    this.glassBlur = 24,
    this.particleMode = ParticleMode.aurora,
    this.particleDensity = 0.65,
    this.particleSpeed = 1.0,
    this.routePreset = 'Smart',
    this.bypassLan = true,
    this.blockAds = true,
    this.directRu = true,
    this.tunMode = true,
    this.tlsFragment = true,
    this.mux = false,
    this.killSwitch = false,
    this.ipv6 = false,
    this.dnsServer = 'Cloudflare DoH',
  });

  Color get accentInk => accent.computeLuminance() > 0.45 ? const Color(0xFF0A0D07) : Colors.white;

  Color get screenBg => switch (style) {
        PinpointStyle.hyperBento => const Color(0xFF07080C),
        PinpointStyle.iosLiquidGlass => const Color(0xFF0A0F1A),
        PinpointStyle.materialYou => const Color(0xFF101318),
        PinpointStyle.obsidian => const Color(0xFF050507),
      };

  Color get cardBg => switch (style) {
        PinpointStyle.hyperBento => const Color(0xD912151E),
        PinpointStyle.iosLiquidGlass => const Color(0x38FFFFFF),
        PinpointStyle.materialYou => const Color(0xE61A2029),
        PinpointStyle.obsidian => const Color(0xE60C0E12),
      };

  Color get borderColor => switch (style) {
        PinpointStyle.iosLiquidGlass => const Color(0x55FFFFFF),
        PinpointStyle.obsidian => const Color(0x1EFFFFFF),
        _ => const Color(0x22FFFFFF),
      };

  double get cardRadius => switch (style) {
        PinpointStyle.iosLiquidGlass => 26,
        PinpointStyle.materialYou => 28,
        PinpointStyle.obsidian => 18,
        PinpointStyle.hyperBento => 22,
      };

  PinpointDesignState copyWith({
    PinpointStyle? style,
    Color? accent,
    double? glassBlur,
    ParticleMode? particleMode,
    double? particleDensity,
    double? particleSpeed,
    String? routePreset,
    bool? bypassLan,
    bool? blockAds,
    bool? directRu,
    bool? tunMode,
    bool? tlsFragment,
    bool? mux,
    bool? killSwitch,
    bool? ipv6,
    String? dnsServer,
  }) =>
      PinpointDesignState(
        style: style ?? this.style,
        accent: accent ?? this.accent,
        glassBlur: glassBlur ?? this.glassBlur,
        particleMode: particleMode ?? this.particleMode,
        particleDensity: particleDensity ?? this.particleDensity,
        particleSpeed: particleSpeed ?? this.particleSpeed,
        routePreset: routePreset ?? this.routePreset,
        bypassLan: bypassLan ?? this.bypassLan,
        blockAds: blockAds ?? this.blockAds,
        directRu: directRu ?? this.directRu,
        tunMode: tunMode ?? this.tunMode,
        tlsFragment: tlsFragment ?? this.tlsFragment,
        mux: mux ?? this.mux,
        killSwitch: killSwitch ?? this.killSwitch,
        ipv6: ipv6 ?? this.ipv6,
        dnsServer: dnsServer ?? this.dnsServer,
      );
}

class PinpointDesignNotifier extends Notifier<PinpointDesignState> {
  @override
  PinpointDesignState build() => const PinpointDesignState();
  void update(PinpointDesignState Function(PinpointDesignState s) fn) => state = fn(state);
}

final pinpointDesignProvider = NotifierProvider<PinpointDesignNotifier, PinpointDesignState>(
  PinpointDesignNotifier.new,
);

class CustomProxyNode {
  final String id;
  final String name;
  final String protocol;
  final String uri;
  const CustomProxyNode({required this.id, required this.name, required this.protocol, required this.uri});
}

class PinpointProxiesNotifier extends Notifier<List<CustomProxyNode>> {
  @override
  List<CustomProxyNode> build() => const [];

  void addUri(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final lower = text.toLowerCase();
    String proto = 'SUB';
    if (lower.startsWith('vless://')) proto = 'VLESS';
    else if (lower.startsWith('hy2://') || lower.startsWith('hysteria2://')) proto = 'Hysteria2';
    else if (lower.startsWith('tuic://')) proto = 'TUIC';
    else if (lower.startsWith('vmess://')) proto = 'VMess';
    else if (lower.startsWith('trojan://')) proto = 'Trojan';
    String name = 'Сервер ${state.length + 1}';
    final hashIdx = text.indexOf('#');
    if (hashIdx != -1 && hashIdx + 1 < text.length) {
      name = Uri.decodeComponent(text.substring(hashIdx + 1).trim());
    }
    state = [
      ...state,
      CustomProxyNode(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, protocol: proto, uri: text),
    ];
  }

  void remove(String id) => state = state.where((e) => e.id != id).toList();
}

final pinpointProxiesProvider = NotifierProvider<PinpointProxiesNotifier, List<CustomProxyNode>>(
  PinpointProxiesNotifier.new,
);

class CustomRouteRule {
  final String id;
  final String pattern;
  final RuleAction action;
  const CustomRouteRule({required this.id, required this.pattern, required this.action});
}

class PinpointRoutingNotifier extends Notifier<List<CustomRouteRule>> {
  @override
  List<CustomRouteRule> build() => const [];
  void add(String pattern, RuleAction action) {
    final p = pattern.trim();
    if (p.isEmpty) return;
    state = [...state, CustomRouteRule(id: DateTime.now().microsecondsSinceEpoch.toString(), pattern: p, action: action)];
  }
  void remove(String id) => state = state.where((e) => e.id != id).toList();
}

final pinpointRoutingProvider = NotifierProvider<PinpointRoutingNotifier, List<CustomRouteRule>>(
  PinpointRoutingNotifier.new,
);

class PinpointSurface extends StatelessWidget {
  final PinpointDesignState d;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? radius;
  const PinpointSurface({super.key, required this.d, required this.child, this.padding = const EdgeInsets.all(16), this.radius});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius ?? d.cardRadius);
    final blur = d.style == PinpointStyle.iosLiquidGlass ? d.glassBlur : (d.glassBlur * 0.45);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: d.cardBg,
            borderRadius: r,
            border: Border.all(color: d.borderColor, width: d.style == PinpointStyle.iosLiquidGlass ? 1.2 : 1.0),
          ),
          child: child,
        ),
      ),
    );
  }
}

class PinpointParticles extends StatefulWidget {
  final PinpointDesignState d;
  final Widget child;
  const PinpointParticles({super.key, required this.d, required this.child});
  @override
  State<PinpointParticles> createState() => _PinpointParticlesState();
}

class _PinpointParticlesState extends State<PinpointParticles> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  }
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    if (widget.d.particleMode == ParticleMode.off) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(t: _ctrl.value * widget.d.particleSpeed, d: widget.d),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double t;
  final PinpointDesignState d;
  _ParticlePainter({required this.t, required this.d});

  @override
  void paint(Canvas canvas, Size size) {
    final count = (18 + d.particleDensity * 38).round();
    final paint = Paint()..style = PaintingStyle.fill;
    final pts = <Offset>[];
    for (int i = 0; i < count; i++) {
      final seed = i * 1.6180339;
      final phase = (t * 2 * math.pi) + seed * 4;
      final x = ((math.sin(phase * 0.6 + seed) * 0.5 + 0.5) * size.width);
      final y = ((math.cos(phase * 0.45 + seed * 1.3) * 0.5 + 0.5) * size.height);
      pts.add(Offset(x, y));
      final r = d.particleMode == ParticleMode.aurora ? (26 + (i % 4) * 14).toDouble() : (2.2 + (i % 4) * 1.3);
      paint.color = d.accent.withValues(alpha: d.particleMode == ParticleMode.aurora ? 0.08 : 0.32);
      if (d.particleMode == ParticleMode.aurora) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
      } else {
        paint.maskFilter = null;
      }
      canvas.drawCircle(Offset(x, y), r, paint);
    }
    if (d.particleMode == ParticleMode.neural) {
      final line = Paint()..color = d.accent.withValues(alpha: 0.14)..strokeWidth = 1;
      for (int i = 0; i < pts.length; i++) {
        for (int j = i + 1; j < math.min(i + 6, pts.length); j++) {
          if ((pts[i] - pts[j]).distance < 130) canvas.drawLine(pts[i], pts[j], line);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.t != t || old.d != d;
}

class PinpointBentoShell extends ConsumerStatefulWidget {
  final Widget connectionWidget;
  final VoidCallback onAddProfile;
  final VoidCallback onOpenQuickSettings;

  const PinpointBentoShell({
    super.key,
    required this.connectionWidget,
    required this.onAddProfile,
    required this.onOpenQuickSettings,
  });

  @override
  ConsumerState<PinpointBentoShell> createState() => _PinpointBentoShellState();
}

class _PinpointBentoShellState extends ConsumerState<PinpointBentoShell> {
  int _tab = 0;
  final _subCtrl = TextEditingController();
  final _ruleCtrl = TextEditingController();
  RuleAction _ruleAction = RuleAction.proxy;

  @override
  void dispose() {
    _subCtrl.dispose();
    _ruleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(pinpointDesignProvider);
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    return Theme(
      data: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: d.screenBg,
        colorScheme: ColorScheme.fromSeed(seedColor: d.accent, brightness: Brightness.dark),
      ),
      child: Scaffold(
        backgroundColor: d.screenBg,
        body: PinpointParticles(
          d: d,
          child: SafeArea(
            child: isDesktop ? _desktopLayout(d) : _mobileLayout(d),
          ),
        ),
      ),
    );
  }

  Widget _desktopLayout(PinpointDesignState d) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 232,
            child: PinpointSurface(
              d: d,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: d.accent, borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: Text('P', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: d.accentInk)),
                      ),
                      const SizedBox(width: 10),
                      const Text('Pinpoint', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _sideBtn(d, 0, Icons.home_rounded, 'Главная'),
                  _sideBtn(d, 1, Icons.public_rounded, 'Серверы'),
                  _sideBtn(d, 2, Icons.alt_route_rounded, 'Маршруты'),
                  _sideBtn(d, 3, Icons.tune_rounded, 'Стиль и ядро'),
                  const Spacer(),
                  Text('Pinpoint • Desktop', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.45))),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: SingleChildScrollView(child: _currentTab(d))),
        ],
      ),
    );
  }

  Widget _mobileLayout(PinpointDesignState d) {
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
            child: _currentTab(d),
          ),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: PinpointSurface(
            d: d,
            radius: 999,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                _dockBtn(d, 0, Icons.home_rounded, 'Главная'),
                _dockBtn(d, 1, Icons.public_rounded, 'Серверы'),
                _dockBtn(d, 2, Icons.alt_route_rounded, 'Маршруты'),
                _dockBtn(d, 3, Icons.tune_rounded, 'Стиль'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sideBtn(PinpointDesignState d, int i, IconData icon, String label) {
    final active = _tab == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _tab = i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: active ? d.accent.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: active ? d.accent : Colors.white70),
              const SizedBox(width: 10),
              Text(label, style: TextStyle(fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? d.accent : Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dockBtn(PinpointDesignState d, int i, IconData icon, String label) {
    final active = _tab == i;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => setState(() => _tab = i),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: active ? d.accent : Colors.transparent, borderRadius: BorderRadius.circular(999)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: active ? d.accentInk : Colors.white70),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: active ? d.accentInk : Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _currentTab(PinpointDesignState d) => switch (_tab) {
        0 => _homeTab(d),
        1 => _proxiesTab(d),
        2 => _routingTab(d),
        _ => _settingsTab(d),
      };

  Widget _homeTab(PinpointDesignState d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PinpointSurface(
          d: d,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(color: d.accent, borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: Text('P', style: TextStyle(fontWeight: FontWeight.w900, color: d.accentInk)),
                      ),
                      const SizedBox(width: 10),
                      const Text('Pinpoint', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle_outline_rounded, color: d.accent),
                    onPressed: widget.onAddProfile,
                    tooltip: 'Добавить подписку',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              widget.connectionWidget,
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ActionChip(
                    avatar: Icon(Icons.add_link_rounded, size: 16, color: d.accent),
                    label: const Text('Добавить подписку'),
                    onPressed: widget.onAddProfile,
                  ),
                  ActionChip(
                    avatar: Icon(Icons.tune_rounded, size: 16, color: d.accent),
                    label: const Text('Быстрые опции'),
                    onPressed: widget.onOpenQuickSettings,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PinpointSurface(
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('МАРШРУТ', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
                    const SizedBox(height: 4),
                    Text(d.routePreset, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PinpointSurface(
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DNS', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
                    const SizedBox(height: 4),
                    Text(d.dnsServer, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _proxiesTab(PinpointDesignState d) {
    final nodes = ref.watch(pinpointProxiesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PinpointSurface(
          d: d,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Добавить подписку или ключ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(
                controller: _subCtrl,
                decoration: InputDecoration(
                  hintText: 'vless://, hy2://, trojan:// или https://...',
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: d.accent, foregroundColor: d.accentInk),
                      onPressed: () {
                        ref.read(pinpointProxiesProvider.notifier).addUri(_subCtrl.text);
                        _subCtrl.clear();
                      },
                      child: const Text('Сохранить в список'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: widget.onAddProfile,
                    child: const Text('Импорт в ядро'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (nodes.isEmpty)
          PinpointSurface(
            d: d,
            child: const Text('Серверов пока нет — вставь свою подписку или ключ выше.', textAlign: TextAlign.center),
          )
        else
          ...nodes.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PinpointSurface(
                  d: d,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: d.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(8)),
                        child: Text(n.protocol, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: d.accent)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(n.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        onPressed: () => ref.read(pinpointProxiesProvider.notifier).remove(n.id),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _routingTab(PinpointDesignState d) {
    final rules = ref.watch(pinpointRoutingProvider);
    final notifier = ref.read(pinpointDesignProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PinpointSurface(
          d: d,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Маршрутизация', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['Smart', 'Global', 'Direct', 'Game'].map((p) {
                  final sel = d.routePreset == p;
                  return ChoiceChip(
                    label: Text(p),
                    selected: sel,
                    selectedColor: d.accent,
                    labelStyle: TextStyle(color: sel ? d.accentInk : Colors.white),
                    onSelected: (_) => notifier.update((s) => s.copyWith(routePreset: p)),
                  );
                }).toList(),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Обход локальной сети (LAN)'),
                value: d.bypassLan,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(bypassLan: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Блокировка рекламы (AdBlock)'),
                value: d.blockAds,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(blockAds: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('RU-сайты напрямую'),
                value: d.directRu,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(directRu: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PinpointSurface(
          d: d,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Свои правила доменов / IP', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ruleCtrl,
                      decoration: InputDecoration(
                        hintText: 'youtube.com или 1.1.1.1',
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<RuleAction>(
                    value: _ruleAction,
                    items: const [
                      DropdownMenuItem(value: RuleAction.proxy, child: Text('Proxy')),
                      DropdownMenuItem(value: RuleAction.direct, child: Text('Direct')),
                      DropdownMenuItem(value: RuleAction.block, child: Text('Block')),
                    ],
                    onChanged: (v) => setState(() => _ruleAction = v ?? RuleAction.proxy),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle_rounded, color: d.accent),
                    onPressed: () {
                      ref.read(pinpointRoutingProvider.notifier).add(_ruleCtrl.text, _ruleAction);
                      _ruleCtrl.clear();
                    },
                  ),
                ],
              ),
              ...rules.map((r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.pattern),
                    subtitle: Text(r.action.name.toUpperCase()),
                    trailing: IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => ref.read(pinpointRoutingProvider.notifier).remove(r.id),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsTab(PinpointDesignState d) {
    final notifier = ref.read(pinpointDesignProvider.notifier);
    const accents = [
      Color(0xFFC8FF00),
      Color(0xFF0A84FF),
      Color(0xFFFF375F),
      Color(0xFFBF5AF2),
      Color(0xFF30D158),
      Color(0xFFFF9F0A),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PinpointSurface(
          d: d,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Стиль интерфейса', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PinpointStyle.values.map((st) {
                  final sel = d.style == st;
                  final label = switch (st) {
                    PinpointStyle.hyperBento => 'Hyper Bento',
                    PinpointStyle.iosLiquidGlass => 'iOS Liquid Glass',
                    PinpointStyle.materialYou => 'Material You',
                    PinpointStyle.obsidian => 'Obsidian',
                  };
                  return ChoiceChip(
                    label: Text(label),
                    selected: sel,
                    selectedColor: d.accent,
                    labelStyle: TextStyle(color: sel ? d.accentInk : Colors.white),
                    onSelected: (_) => notifier.update((s) => s.copyWith(style: st)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Акцентный цвет', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: accents.map((c) => GestureDetector(
                      onTap: () => notifier.update((s) => s.copyWith(accent: c)),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: d.accent == c ? Border.all(color: Colors.white, width: 2.5) : null,
                        ),
                      ),
                    )).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Партиклы фона', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ParticleMode.values.map((m) {
                  final sel = d.particleMode == m;
                  return ChoiceChip(
                    label: Text(m.name),
                    selected: sel,
                    selectedColor: d.accent,
                    labelStyle: TextStyle(color: sel ? d.accentInk : Colors.white),
                    onSelected: (_) => notifier.update((s) => s.copyWith(particleMode: m)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Text('Размытие стекла: ${d.glassBlur.round()}'),
              Slider(
                value: d.glassBlur,
                min: 0,
                max: 40,
                activeColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(glassBlur: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PinpointSurface(
          d: d,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ядро и сеть', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('TUN режим (весь трафик)'),
                value: d.tunMode,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(tunMode: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('TLS Fragment (обход DPI)'),
                value: d.tlsFragment,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(tlsFragment: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mux мультиплексирование'),
                value: d.mux,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(mux: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kill Switch'),
                value: d.killSwitch,
                activeThumbColor: d.accent,
                onChanged: (v) => notifier.update((s) => s.copyWith(killSwitch: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
