import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/detective_case.dart';
import '../theme/app_theme.dart';

class SceneCanvas extends StatelessWidget {
  const SceneCanvas({
    super.key,
    required this.sceneId,
    required this.objects,
    this.selectedObjectIds = const {},
    this.falseClues = const [],
    this.interactive = false,
    this.showReferenceLabels = false,
    this.onObjectTap,
    this.onBackgroundTap,
    this.onFalseClueTap,
  });

  final String sceneId;
  final List<SceneObject> objects;
  final Set<String> selectedObjectIds;
  final List<FalseClue> falseClues;
  final bool interactive;
  final bool showReferenceLabels;
  final ValueChanged<String>? onObjectTap;
  final VoidCallback? onBackgroundTap;
  final ValueChanged<String>? onFalseClueTap;

  @override
  Widget build(BuildContext context) {
    final palette = _ScenePalette.fromId(sceneId);

    return AspectRatio(
      aspectRatio: 4 / 5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                palette.wallTop,
                palette.wallBottom,
                palette.floorBottom,
              ],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final orderedObjects = [...objects]
                ..sort((left, right) => left.zIndex.compareTo(right.zIndex));

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: interactive ? onBackgroundTap : null,
                child: Stack(
                  children: [
                    _SceneBackdrop(
                      sceneId: sceneId,
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      palette: palette,
                    ),
                    ...orderedObjects.map(
                      (object) => _ObjectPositioned(
                        sceneWidth: constraints.maxWidth,
                        sceneHeight: constraints.maxHeight,
                        alignment: object.alignment,
                        size: object.size,
                        child: GestureDetector(
                          onTap: interactive && object.interactive
                              ? () => onObjectTap?.call(object.id)
                              : null,
                          child: _SceneObjectTile(
                            object: object,
                            palette: palette,
                            highlighted: selectedObjectIds.contains(object.id),
                            showReferenceLabel:
                                showReferenceLabels && object.interactive,
                          ),
                        ),
                      ),
                    ),
                    if (interactive)
                      ...falseClues.map(
                        (clue) => _ObjectPositioned(
                          sceneWidth: constraints.maxWidth,
                          sceneHeight: constraints.maxHeight,
                          alignment: clue.alignment,
                          size: clue.size,
                          child: GestureDetector(
                            onTap: () => onFalseClueTap?.call(clue.id),
                            child: _FalseClueTile(
                              clue: clue,
                              color: palette.glow,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ObjectPositioned extends StatelessWidget {
  const _ObjectPositioned({
    required this.sceneWidth,
    required this.sceneHeight,
    required this.alignment,
    required this.size,
    required this.child,
  });

  final double sceneWidth;
  final double sceneHeight;
  final Alignment alignment;
  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = sceneWidth * size.width;
    final height = sceneHeight * size.height;
    final rawLeft = ((alignment.x + 1) / 2 * sceneWidth) - (width / 2);
    final rawTop = ((alignment.y + 1) / 2 * sceneHeight) - (height / 2);
    final left = rawLeft
        .clamp(4.0, math.max(4.0, sceneWidth - width - 4.0))
        .toDouble();
    final top = rawTop
        .clamp(4.0, math.max(4.0, sceneHeight - height - 4.0))
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: child,
    );
  }
}

class _SceneBackdrop extends StatelessWidget {
  const _SceneBackdrop({
    required this.sceneId,
    required this.width,
    required this.height,
    required this.palette,
  });

  final String sceneId;
  final double width;
  final double height;
  final _ScenePalette palette;

  @override
  Widget build(BuildContext context) {
    final isWarm = sceneId.contains('otel');

    return Stack(
      children: [
        Positioned(
          left: width * 0.06,
          top: height * 0.11,
          width: width * 0.48,
          height: height * 0.18,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: palette.panel.withValues(alpha: 0.36),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: width * 0.07,
          top: height * 0.08,
          width: width * 0.2,
          height: height * 0.3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.window.withValues(alpha: 0.95),
                  palette.window.withValues(alpha: 0.2),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                  color: palette.glow.withValues(alpha: 0.18),
                  blurRadius: 38,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: width * 0.11,
          top: height * 0.13,
          width: width * 0.12,
          height: height * 0.18,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              3,
              (_) => Container(
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: height * 0.42,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.floorTop, palette.floorBottom],
              ),
            ),
          ),
        ),
        Positioned(
          left: width * 0.04,
          right: width * 0.04,
          bottom: height * 0.17,
          child: Container(
            height: 1,
            color: palette.floorLine.withValues(alpha: 0.24),
          ),
        ),
        Positioned(
          left: width * 0.16,
          top: height * 0.12,
          width: width * 0.4,
          height: height * 0.42,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: isWarm ? 0.9 : 1.1,
                  colors: [
                    palette.glow.withValues(alpha: isWarm ? 0.14 : 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SceneObjectTile extends StatelessWidget {
  const _SceneObjectTile({
    required this.object,
    required this.palette,
    required this.highlighted,
    required this.showReferenceLabel,
  });

  final SceneObject object;
  final _ScenePalette palette;
  final bool highlighted;
  final bool showReferenceLabel;

  @override
  Widget build(BuildContext context) {
    final interactiveObject = object.interactive;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Transform.rotate(
            angle: object.rotation,
            child: _ObjectVisual(object: object, palette: palette),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (interactiveObject ? object.color : Colors.black)
                        .withValues(alpha: interactiveObject ? 0.16 : 0.1),
                    blurRadius: interactiveObject ? 22 : 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (interactiveObject || highlighted)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: highlighted
                        ? AppTheme.success
                        : object.color.withValues(alpha: 0.24),
                    width: highlighted ? 2.2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (highlighted ? AppTheme.success : object.color)
                          .withValues(alpha: highlighted ? 0.22 : 0.08),
                      blurRadius: highlighted ? 18 : 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (showReferenceLabel)
          Positioned(
            left: -2,
            right: -2,
            bottom: -16,
            child: IgnorePointer(
              child: Center(child: _ReferenceLabel(text: object.label)),
            ),
          ),
      ],
    );
  }
}

class _ObjectVisual extends StatelessWidget {
  const _ObjectVisual({required this.object, required this.palette});

  final SceneObject object;
  final _ScenePalette palette;

  @override
  Widget build(BuildContext context) {
    return switch (object.kind) {
      SceneObjectKind.rug => CustomPaint(
        painter: _RugPainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.sofa => CustomPaint(
        painter: _SofaPainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.table => CustomPaint(
        painter: _TablePainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.cup => CustomPaint(
        painter: _CupPainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.clock => CustomPaint(
        painter: _ClockPainter(
          faceColor: object.color,
          glowColor: palette.glow,
          hourText: object.value,
        ),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.lamp => CustomPaint(
        painter: _LampPainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.plant => CustomPaint(
        painter: _PlantPainter(leafColor: object.color),
        child: const SizedBox.expand(),
      ),
      SceneObjectKind.bookshelf => CustomPaint(
        painter: _BookshelfPainter(baseColor: object.color),
        child: const SizedBox.expand(),
      ),
    };
  }
}

class _RugPainter extends CustomPainter {
  const _RugPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height * 0.24),
    );

    canvas.drawRRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _lighten(baseColor, 0.16),
            baseColor,
            _darken(baseColor, 0.18),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawRRect(
      rect.deflate(size.height * 0.08),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.05
        ..color = Colors.white.withValues(alpha: 0.14),
    );

    final band = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.45,
      size.width * 0.84,
      size.height * 0.08,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(band, Radius.circular(size.height * 0.04)),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant _RugPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _SofaPainter extends CustomPainter {
  const _SofaPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.78,
        size.width * 0.72,
        size.height * 0.12,
      ),
      Radius.circular(size.height * 0.06),
    );
    canvas.drawRRect(
      shadow,
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );

    final armColor = _darken(baseColor, 0.18);
    final seatColor = _lighten(baseColor, 0.04);
    final backColor = _lighten(baseColor, 0.12);

    final back = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.16,
        size.height * 0.16,
        size.width * 0.68,
        size.height * 0.28,
      ),
      Radius.circular(size.height * 0.12),
    );
    canvas.drawRRect(
      back,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [backColor, seatColor],
        ).createShader(back.outerRect),
    );

    final seat = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.42,
        size.width * 0.76,
        size.height * 0.28,
      ),
      Radius.circular(size.height * 0.14),
    );
    canvas.drawRRect(
      seat,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [seatColor, armColor],
        ).createShader(seat.outerRect),
    );

    final armPaint = Paint()..color = armColor;
    for (final dx in [0.02, 0.80]) {
      final arm = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * dx,
          size.height * 0.34,
          size.width * 0.18,
          size.height * 0.36,
        ),
        Radius.circular(size.height * 0.12),
      );
      canvas.drawRRect(arm, armPaint);
    }

    for (final dx in [0.28, 0.54]) {
      final cushion = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * dx,
          size.height * 0.28,
          size.width * 0.2,
          size.height * 0.18,
        ),
        Radius.circular(size.height * 0.1),
      );
      canvas.drawRRect(
        cushion,
        Paint()..color = Colors.white.withValues(alpha: 0.12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SofaPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _TablePainter extends CustomPainter {
  const _TablePainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.12,
        size.width * 0.84,
        size.height * 0.34,
      ),
      Radius.circular(size.height * 0.08),
    );
    canvas.drawRRect(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _lighten(baseColor, 0.12),
            baseColor,
            _darken(baseColor, 0.16),
          ],
        ).createShader(top.outerRect),
    );

    for (final dx in [0.18, 0.76]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * dx,
          size.height * 0.46,
          size.width * 0.08,
          size.height * 0.36,
        ),
        Radius.circular(size.width * 0.02),
      );
      canvas.drawRRect(leg, Paint()..color = _darken(baseColor, 0.1));
    }
  }

  @override
  bool shouldRepaint(covariant _TablePainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _CupPainter extends CustomPainter {
  const _CupPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final saucer = Rect.fromLTWH(
      size.width * 0.16,
      size.height * 0.72,
      size.width * 0.68,
      size.height * 0.12,
    );
    canvas.drawOval(
      saucer,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawOval(
      saucer.shift(Offset(0, -size.height * 0.03)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, _lighten(baseColor, 0.22)],
        ).createShader(saucer),
    );

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.28,
        size.height * 0.24,
        size.width * 0.38,
        size.height * 0.42,
      ),
      Radius.circular(size.width * 0.1),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, _lighten(baseColor, 0.08), baseColor],
        ).createShader(body.outerRect),
    );

    final handle = Path()
      ..addOval(
        Rect.fromLTWH(
          size.width * 0.58,
          size.height * 0.32,
          size.width * 0.22,
          size.height * 0.22,
        ),
      );
    final handleHole = Path()
      ..addOval(
        Rect.fromLTWH(
          size.width * 0.63,
          size.height * 0.36,
          size.width * 0.12,
          size.height * 0.12,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, handle, handleHole),
      Paint()..color = _lighten(baseColor, 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _CupPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({
    required this.faceColor,
    required this.glowColor,
    required this.hourText,
  });

  final Color faceColor;
  final Color glowColor;
  final String? hourText;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    canvas.drawCircle(
      center,
      radius * 0.98,
      Paint()..color = glowColor.withValues(alpha: 0.12),
    );
    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, faceColor, _darken(faceColor, 0.06)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.12
        ..color = Colors.white.withValues(alpha: 0.22),
    );

    for (int i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + (i / 12) * math.pi * 2;
      final start = Offset(
        center.dx + math.cos(angle) * radius * 0.62,
        center.dy + math.sin(angle) * radius * 0.62,
      );
      final end = Offset(
        center.dx + math.cos(angle) * radius * 0.76,
        center.dy + math.sin(angle) * radius * 0.76,
      );
      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = radius * 0.05
          ..strokeCap = StrokeCap.round
          ..color = AppTheme.background.withValues(alpha: 0.44),
      );
    }

    final hour = int.tryParse(hourText ?? '12') ?? 12;
    final hourAngle = -math.pi / 2 + ((hour % 12) / 12) * math.pi * 2;
    final minuteEnd = Offset(center.dx, center.dy - radius * 0.42);
    final hourEnd = Offset(
      center.dx + math.cos(hourAngle) * radius * 0.36,
      center.dy + math.sin(hourAngle) * radius * 0.36,
    );

    canvas.drawLine(
      center,
      minuteEnd,
      Paint()
        ..strokeWidth = radius * 0.06
        ..strokeCap = StrokeCap.round
        ..color = AppTheme.background.withValues(alpha: 0.55),
    );
    canvas.drawLine(
      center,
      hourEnd,
      Paint()
        ..strokeWidth = radius * 0.08
        ..strokeCap = StrokeCap.round
        ..color = AppTheme.background,
    );
    canvas.drawCircle(
      center,
      radius * 0.09,
      Paint()..color = AppTheme.background,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) {
    return oldDelegate.faceColor != faceColor ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.hourText != hourText;
  }
}

class _LampPainter extends CustomPainter {
  const _LampPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final shade = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.2,
        size.height * 0.02,
        size.width * 0.6,
        size.height * 0.16,
      ),
      Radius.circular(size.width * 0.1),
    );
    canvas.drawRRect(
      shade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_lighten(baseColor, 0.14), baseColor],
        ).createShader(shade.outerRect),
    );

    final glow = Path()
      ..moveTo(size.width * 0.28, size.height * 0.16)
      ..lineTo(size.width * 0.72, size.height * 0.16)
      ..lineTo(size.width * 0.54, size.height * 0.54)
      ..lineTo(size.width * 0.46, size.height * 0.54)
      ..close();
    canvas.drawPath(
      glow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [baseColor.withValues(alpha: 0.22), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.46,
          size.height * 0.18,
          size.width * 0.08,
          size.height * 0.56,
        ),
        Radius.circular(size.width * 0.03),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.64),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.28,
          size.height * 0.78,
          size.width * 0.44,
          size.height * 0.09,
        ),
        Radius.circular(size.height * 0.06),
      ),
      Paint()..color = const Color(0xFF8A93A8),
    );
  }

  @override
  bool shouldRepaint(covariant _LampPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _PlantPainter extends CustomPainter {
  const _PlantPainter({required this.leafColor});

  final Color leafColor;

  @override
  void paint(Canvas canvas, Size size) {
    final pot = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.28,
        size.height * 0.72,
        size.width * 0.44,
        size.height * 0.18,
      ),
      Radius.circular(size.width * 0.08),
    );
    canvas.drawRRect(
      pot,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFFA98266), const Color(0xFF6E503D)],
        ).createShader(pot.outerRect),
    );

    final stem = Paint()
      ..strokeWidth = size.width * 0.03
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF4E7C4E);
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.72),
      Offset(size.width * 0.5, size.height * 0.42),
      stem,
    );

    for (final leaf in [
      Rect.fromLTWH(
        size.width * 0.18,
        size.height * 0.34,
        size.width * 0.24,
        size.height * 0.18,
      ),
      Rect.fromLTWH(
        size.width * 0.42,
        size.height * 0.24,
        size.width * 0.24,
        size.height * 0.2,
      ),
      Rect.fromLTWH(
        size.width * 0.34,
        size.height * 0.08,
        size.width * 0.22,
        size.height * 0.2,
      ),
      Rect.fromLTWH(
        size.width * 0.54,
        size.height * 0.38,
        size.width * 0.22,
        size.height * 0.16,
      ),
    ]) {
      canvas.drawOval(
        leaf,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _lighten(leafColor, 0.18),
              leafColor,
              _darken(leafColor, 0.16),
            ],
          ).createShader(leaf),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) {
    return oldDelegate.leafColor != leafColor;
  }
}

class _BookshelfPainter extends CustomPainter {
  const _BookshelfPainter({required this.baseColor});

  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.12),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _lighten(baseColor, 0.08),
            baseColor,
            _darken(baseColor, 0.14),
          ],
        ).createShader(outer.outerRect),
    );

    for (final y in [0.24, 0.5, 0.76]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.1,
            size.height * y,
            size.width * 0.8,
            size.height * 0.04,
          ),
          Radius.circular(size.height * 0.02),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      );
    }

    final bookColors = [
      const Color(0xFF8BC7FF),
      const Color(0xFFF9C874),
      const Color(0xFF8DE7D3),
      const Color(0xFFD8D1FF),
    ];
    for (int i = 0; i < 4; i++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * (0.12 + (i * 0.18)),
          size.height * 0.1,
          size.width * 0.12,
          size.height * 0.12,
        ),
        Radius.circular(size.width * 0.03),
      );
      canvas.drawRRect(rect, Paint()..color = bookColors[i]);
    }
  }

  @override
  bool shouldRepaint(covariant _BookshelfPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _ReferenceLabel extends StatelessWidget {
  const _ReferenceLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.94),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _FalseClueTile extends StatelessWidget {
  const _FalseClueTile({required this.clue, required this.color});

  final FalseClue clue;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final randomSeed = clue.id.codeUnits.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    final angle = ((randomSeed % 11) - 5) / 100;
    final opacity = 0.1 + ((randomSeed % 4) * 0.025);

    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              Colors.transparent,
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ScenePalette {
  const _ScenePalette({
    required this.wallTop,
    required this.wallBottom,
    required this.floorTop,
    required this.floorBottom,
    required this.panel,
    required this.window,
    required this.floorLine,
    required this.glow,
  });

  final Color wallTop;
  final Color wallBottom;
  final Color floorTop;
  final Color floorBottom;
  final Color panel;
  final Color window;
  final Color floorLine;
  final Color glow;

  factory _ScenePalette.fromId(String sceneId) {
    if (sceneId.contains('gece-ofisi')) {
      return const _ScenePalette(
        wallTop: Color(0xFF13283B),
        wallBottom: Color(0xFF0A131D),
        floorTop: Color(0xFF25485E),
        floorBottom: Color(0xFF091119),
        panel: Color(0xFF203A50),
        window: Color(0xFF6ACBFF),
        floorLine: Color(0xFF88DEFF),
        glow: Color(0xFF7FD7FF),
      );
    }

    if (sceneId.contains('arsiv')) {
      return const _ScenePalette(
        wallTop: Color(0xFF31273C),
        wallBottom: Color(0xFF161721),
        floorTop: Color(0xFF445268),
        floorBottom: Color(0xFF0B1016),
        panel: Color(0xFF473B57),
        window: Color(0xFFC6D1FF),
        floorLine: Color(0xFFC9D8FF),
        glow: Color(0xFFA8BCFF),
      );
    }

    if (sceneId.contains('otel')) {
      return const _ScenePalette(
        wallTop: Color(0xFF3E2A1C),
        wallBottom: Color(0xFF17110D),
        floorTop: Color(0xFF6A4B36),
        floorBottom: Color(0xFF0D0907),
        panel: Color(0xFF523726),
        window: Color(0xFFFFC887),
        floorLine: Color(0xFFFFD9B2),
        glow: Color(0xFFFFC58D),
      );
    }

    if (sceneId.contains('laboratuvar')) {
      return const _ScenePalette(
        wallTop: Color(0xFF12323A),
        wallBottom: Color(0xFF071217),
        floorTop: Color(0xFF20626B),
        floorBottom: Color(0xFF061114),
        panel: Color(0xFF194850),
        window: Color(0xFF83FFF2),
        floorLine: Color(0xFFA2FFF1),
        glow: Color(0xFF84F4E6),
      );
    }

    return const _ScenePalette(
      wallTop: Color(0xFF19334B),
      wallBottom: Color(0xFF0B1620),
      floorTop: Color(0xFF254A66),
      floorBottom: Color(0xFF09111A),
      panel: Color(0xFF254156),
      window: Color(0xFF83DFFF),
      floorLine: Color(0xFF99E8FF),
      glow: Color(0xFF7EDCFF),
    );
  }
}

Color _lighten(Color color, double amount) {
  return Color.lerp(color, Colors.white, amount)!;
}

Color _darken(Color color, double amount) {
  return Color.lerp(color, Colors.black, amount)!;
}
