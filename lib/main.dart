import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReliquaryPreviewApp());
}

class ReliquaryPreviewApp extends StatelessWidget {
  const ReliquaryPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reliquary Preview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF091116),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFBFE8D1),
          surface: Color(0xFF101920),
        ),
      ),
      home: const PreviewHomeScreen(),
    );
  }
}

class PreviewRank {
  final int level;
  final String name;
  final String title;
  final String perkSummary;
  final Color accent;

  const PreviewRank({
    required this.level,
    required this.name,
    required this.title,
    required this.perkSummary,
    required this.accent,
  });
}

const _sampleRanks = <PreviewRank>[
  PreviewRank(
    level: 4,
    name: 'Guardian',
    title: 'Aegis of Focus',
    perkSummary: 'Your discipline just leveled up. Keep locking in daily blocks.',
    accent: Color(0xFF4CD4A9),
  ),
  PreviewRank(
    level: 7,
    name: 'Ascendant',
    title: 'Edge of Mastery',
    perkSummary: 'Unbroken momentum across deep study sessions.',
    accent: Color(0xFF6D8EFF),
  ),
  PreviewRank(
    level: 10,
    name: 'Eternal',
    title: 'Sovereign Blade',
    perkSummary: '300h focused, 12 consistent weeks, and 8 clean weeks achieved.',
    accent: Color(0xFFE0A43E),
  ),
];

class PreviewHomeScreen extends StatefulWidget {
  const PreviewHomeScreen({super.key});

  @override
  State<PreviewHomeScreen> createState() => _PreviewHomeScreenState();
}

class _PreviewHomeScreenState extends State<PreviewHomeScreen> {
  int _selectedIdx = 0;
  PreviewRank? _activeOverlayRank;

  @override
  Widget build(BuildContext context) {
    final selected = _sampleRanks[_selectedIdx];

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  const Text(
                    'Reliquary Chest Preview',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Option B (Forged Reliquary) + Option 2 Copy + Extra Polish',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8EA3AD),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_sampleRanks.length, (i) {
                      final r = _sampleRanks[i];
                      return ChoiceChip(
                        label: Text('Lv ${r.level} · ${r.name}'),
                        selected: _selectedIdx == i,
                        onSelected: (_) => setState(() => _selectedIdx = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: selected.accent,
                      foregroundColor: const Color(0xFF0A1418),
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: () =>
                        setState(() => _activeOverlayRank = selected),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      'Trigger ${selected.name} Chest',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          if (_activeOverlayRank != null)
            _SwordReliquaryOverlay(
              rank: _activeOverlayRank!,
              onDismiss: () => setState(() => _activeOverlayRank = null),
            ),
        ],
      ),
    );
  }
}

class _PreviewSwordEmblem extends StatefulWidget {
  final PreviewRank rank;
  final double size;

  const _PreviewSwordEmblem({
    required this.rank,
    required this.size,
  });

  @override
  State<_PreviewSwordEmblem> createState() => _PreviewSwordEmblemState();
}

class _PreviewSwordEmblemState extends State<_PreviewSwordEmblem>
    with TickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  late final AnimationController _sheenCtrl;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _sheenCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _sheenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blade = CustomPaint(
      size: Size.square(widget.size),
      painter: _StylizedSwordPainter(accent: widget.rank.accent),
    );

    final sheened = AnimatedBuilder(
      animation: _sheenCtrl,
      builder: (_, child) {
        final bandPos = (_sheenCtrl.value * 1.65) - 0.32;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(bandPos - 0.45, bandPos - 0.45),
            end: Alignment(bandPos + 0.45, bandPos + 0.45),
            colors: [
              Colors.transparent,
              Colors.white.withAlpha(0),
              Colors.white.withAlpha(165),
              Colors.white.withAlpha(0),
              Colors.transparent,
            ],
            stops: const [0.0, 0.32, 0.5, 0.68, 1.0],
          ).createShader(bounds),
          child: child,
        );
      },
      child: blade,
    );

    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _spinCtrl,
        builder: (_, child) {
          final angleY = _spinCtrl.value * math.pi * 2;
          return Transform.rotate(
            angle: math.pi / 4, // +45° clockwise: tip points upper-right
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateY(angleY),
              child: child,
            ),
          );
        },
        child: Transform.scale(scale: 1.25, child: sheened),
      ),
    );
  }
}

class _StylizedSwordPainter extends CustomPainter {
  final Color accent;

  const _StylizedSwordPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Blade
    final bladePath = Path()
      ..moveTo(cx, size.height * 0.06)
      ..lineTo(cx + size.width * 0.075, size.height * 0.20)
      ..lineTo(cx + size.width * 0.055, size.height * 0.66)
      ..lineTo(cx - size.width * 0.055, size.height * 0.66)
      ..lineTo(cx - size.width * 0.075, size.height * 0.20)
      ..close();
    canvas.drawPath(
      bladePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFDCE6EC),
            Colors.white,
            accent.withAlpha(220),
          ],
        ).createShader(Offset.zero & size),
    );

    // Center fuller
    canvas.drawLine(
      Offset(cx, size.height * 0.16),
      Offset(cx, size.height * 0.62),
      Paint()
        ..color = accent
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Crossguard
    final guard = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.68),
        width: size.width * 0.34,
        height: size.height * 0.065,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(guard, Paint()..color = const Color(0xFFC99B55));

    // Grip & Pommel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, size.height * 0.80),
          width: size.width * 0.08,
          height: size.height * 0.19,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF28303A),
    );
    canvas.drawCircle(
      Offset(cx, size.height * 0.91),
      size.width * 0.06,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _StylizedSwordPainter old) =>
      old.accent != accent;
}

class _SwordReliquaryOverlay extends StatefulWidget {
  final PreviewRank rank;
  final VoidCallback onDismiss;

  const _SwordReliquaryOverlay({
    required this.rank,
    required this.onDismiss,
  });

  @override
  State<_SwordReliquaryOverlay> createState() => _SwordReliquaryOverlayState();
}

class _SwordReliquaryOverlayState extends State<_SwordReliquaryOverlay>
    with TickerProviderStateMixin {
  static const _gold = Color(0xFFE0A43E);

  late final AnimationController _floatCtrl;
  late final AnimationController _promptCtrl;
  late final AnimationController _breakCtrl;
  late final AnimationController _revealCtrl;

  bool _opening = false;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _promptCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
    _breakCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          HapticFeedback.heavyImpact();
          setState(() => _revealed = true);
          _revealCtrl.forward(from: 0);
        }
      });
    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _promptCtrl.dispose();
    _breakCtrl.dispose();
    _revealCtrl.dispose();
    super.dispose();
  }

  void _onChestTap() {
    if (_opening || _revealed) return;
    HapticFeedback.lightImpact();
    setState(() => _opening = true);
    _breakCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final rank = widget.rank;
    final isEternal = rank.level == 10;
    final glowColor = isEternal ? _gold : rank.accent;

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.black.withAlpha(206)),
            ),
            if (_opening || _revealed)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_breakCtrl, _revealCtrl]),
                    builder: (_, __) => CustomPaint(
                      painter: _ReliquaryBurstPainter(
                        breakProgress: _breakCtrl.value,
                        revealProgress: _revealCtrl.value,
                        revealed: _revealed,
                        accent: rank.accent,
                        isEternal: isEternal,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 340),
                    switchInCurve: Curves.easeOutBack,
                    child: _revealed
                        ? _buildRevealedCard(rank, glowColor, isEternal)
                        : _buildChestStage(rank, glowColor),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChestStage(PreviewRank rank, Color glowColor) {
    return GestureDetector(
      key: const ValueKey('chest_stage'),
      behavior: HitTestBehavior.opaque,
      onTap: _onChestTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'RANK ASCENDED',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
              color: glowColor,
            ),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: Listenable.merge([_floatCtrl, _breakCtrl]),
            builder: (_, __) {
              final bob = (-7.0 +
                      14.0 *
                          Curves.easeInOutSine.transform(_floatCtrl.value)) *
                  (1.0 - _breakCtrl.value);
              final b = _breakCtrl.value;
              final shakeX = _opening
                  ? math.sin(b * math.pi * 16) * (12.0 * (1.0 - b * 0.55))
                  : 0.0;
              final tilt = _opening
                  ? math.sin(b * math.pi * 12) * (0.06 * (1.0 - b * 0.5))
                  : 0.0;
              final lidLift = b > 0.55
                  ? Curves.easeInCubic.transform((b - 0.55) / 0.45) * -44.0
                  : 0.0;
              final lidFade = b > 0.65
                  ? (1.0 - ((b - 0.65) / 0.35)).clamp(0.0, 1.0)
                  : 1.0;

              return Transform.translate(
                offset: Offset(shakeX, bob),
                child: Transform.rotate(
                  angle: tilt,
                  child: SizedBox(
                    width: 224,
                    height: 196,
                    child: CustomPaint(
                      painter: _ForgedReliquaryPainter(
                        glowColor: glowColor,
                        crackIntensity: _opening ? b : 0.22,
                        lidLift: lidLift,
                        lidAlpha: lidFade,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const Text(
            'A New Blade Awaits.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFFF2F6F5),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Lv ${rank.level} · ${rank.name}',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: glowColor,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _promptCtrl,
            builder: (_, child) => Opacity(
              opacity: _opening
                  ? 0.45
                  : (0.45 + 0.55 * _promptCtrl.value).clamp(0.0, 1.0),
              child: child,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: glowColor.withAlpha(28),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: glowColor.withAlpha(110)),
              ),
              child: Text(
                _opening ? 'Breaking the seal...' : 'Tap the chest to open',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: glowColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevealedCard(PreviewRank rank, Color glowColor, bool isEternal) {
    return Container(
      key: const ValueKey('revealed_stage'),
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF101920),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: glowColor.withAlpha(95)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isEternal ? 'ETERNAL ASCENSION' : 'RANK ASCENDED',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: glowColor,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _revealCtrl,
            builder: (_, child) {
              final p = Curves.easeOutBack.transform(
                _revealCtrl.value.clamp(0.0, 1.0),
              );
              return Transform.translate(
                offset: Offset(0, (1.0 - p) * 28),
                child: Transform.scale(
                  scale: (0.72 + 0.28 * p).clamp(0.0, 1.2),
                  child: child,
                ),
              );
            },
            child: _PreviewSwordEmblem(rank: rank, size: 176),
          ),
          const SizedBox(height: 16),
          Text(
            'Rank Ascended: ${rank.name}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFFF2F6F5),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Lv ${rank.level} · ${rank.title}',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: glowColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rank.perkSummary,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF8EA3AD),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: widget.onDismiss,
              style: FilledButton.styleFrom(
                backgroundColor: glowColor,
                foregroundColor: const Color(0xFF0A1418),
              ),
              child: const Text('Claim Blade'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgedReliquaryPainter extends CustomPainter {
  final Color glowColor;
  final double crackIntensity;
  final double lidLift;
  final double lidAlpha;

  const _ForgedReliquaryPainter({
    required this.glowColor,
    required this.crackIntensity,
    required this.lidLift,
    required this.lidAlpha,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bodyRect = Rect.fromLTWH(20, 74, size.width - 40, size.height - 88);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.height - 10),
        width: size.width * 0.82,
        height: 28,
      ),
      Paint()
        ..color = glowColor.withAlpha(
          (60 + crackIntensity * 120).round().clamp(0, 255),
        ),
    );

    final bodyRRect = RRect.fromRectAndCorners(
      bodyRect,
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF28303A), Color(0xFF141A20)],
        ).createShader(bodyRect),
    );
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..color = const Color(0xFFB48746)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    for (final xOff in [-56.0, 56.0]) {
      canvas.drawRect(
        Rect.fromLTWH(cx + xOff - 8, 74, 16, bodyRect.height),
        Paint()..color = const Color(0xFF394452),
      );
      for (final ry in [92.0, 128.0, 162.0]) {
        canvas.drawCircle(
          Offset(cx + xOff, ry),
          2.6,
          Paint()..color = const Color(0xFFD9AE68),
        );
      }
    }

    final crackPath = Path()
      ..moveTo(cx - 26, 78)
      ..lineTo(cx - 12, 102)
      ..lineTo(cx - 22, 126)
      ..moveTo(cx + 28, 78)
      ..lineTo(cx + 10, 108)
      ..lineTo(cx + 20, 134);
    canvas.drawPath(
      crackPath,
      Paint()
        ..color = glowColor.withAlpha(
          (90 + crackIntensity * 165).round().clamp(0, 255),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 + crackIntensity * 2.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(cx, 78),
      15,
      Paint()..color = const Color(0xFF222933),
    );
    canvas.drawCircle(
      Offset(cx, 78),
      15,
      Paint()
        ..color = glowColor.withAlpha(190)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    canvas.save();
    canvas.translate(0, lidLift);
    final lidRect = Rect.fromLTWH(14, 24, size.width - 28, 56);
    final lidRRect = RRect.fromRectAndCorners(
      lidRect,
      topLeft: const Radius.circular(28),
      topRight: const Radius.circular(28),
    );
    canvas.drawRRect(
      lidRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A4554), Color(0xFF1A222B)],
        ).createShader(lidRect)
        ..color = Color.fromRGBO(255, 255, 255, lidAlpha),
    );
    canvas.drawRRect(
      lidRRect,
      Paint()
        ..color = const Color(0xFFC99B55).withAlpha((lidAlpha * 255).round())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ForgedReliquaryPainter old) =>
      old.crackIntensity != crackIntensity ||
      old.lidLift != lidLift ||
      old.lidAlpha != lidAlpha ||
      old.glowColor != glowColor;
}

class _ReliquaryBurstPainter extends CustomPainter {
  static const _gold = Color(0xFFE0A43E);

  final double breakProgress;
  final double revealProgress;
  final bool revealed;
  final Color accent;
  final bool isEternal;

  const _ReliquaryBurstPainter({
    required this.breakProgress,
    required this.revealProgress,
    required this.revealed,
    required this.accent,
    required this.isEternal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.45);
    final rayColor = isEternal ? _gold : accent;

    if (!revealed && breakProgress > 0.65) {
      final flash = ((breakProgress - 0.65) / 0.35).clamp(0.0, 1.0);
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = rayColor.withAlpha((flash * 95).round()),
      );
    }

    final p = revealed
        ? (1.0 - revealProgress * 0.45).clamp(0.35, 1.0)
        : breakProgress.clamp(0.0, 1.0);
    final maxR = math.min(size.width, size.height) * 0.56;
    for (int i = 0; i < 14; i++) {
      final angle = (i / 14) * math.pi * 2 + (revealProgress * 0.22);
      final len = maxR * (0.45 + 0.55 * p);
      canvas.drawLine(
        c,
        Offset(c.dx + math.cos(angle) * len, c.dy + math.sin(angle) * len),
        Paint()
          ..color = rayColor.withAlpha((p * 95).round().clamp(0, 255))
          ..strokeWidth = isEternal ? 7.5 : 5.0
          ..strokeCap = StrokeCap.round,
      );
    }

    if (isEternal && revealed) {
      canvas.drawCircle(
        c,
        118 + 26 * math.sin(revealProgress * math.pi),
        Paint()
          ..color = _gold.withAlpha(64)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    }

    final sparkP = revealed
        ? Curves.easeOutCubic.transform(revealProgress.clamp(0.0, 1.0))
        : breakProgress.clamp(0.0, 1.0);
    final fade = (1.0 - sparkP * 0.85).clamp(0.0, 1.0);
    for (int i = 0; i < 24; i++) {
      final angle = (i / 24) * math.pi * 2;
      final r = 28.0 + maxR * 0.85 * sparkP * (i.isEven ? 1.0 : 0.68);
      canvas.drawCircle(
        Offset(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r),
        (i.isEven ? 4.4 : 2.8) * (1.0 - sparkP * 0.4),
        Paint()
          ..color =
              (isEternal || i % 3 == 0 ? _gold : accent).withAlpha((fade * 225).round()),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReliquaryBurstPainter old) =>
      old.breakProgress != breakProgress ||
      old.revealProgress != revealProgress ||
      old.revealed != revealed;
}
