// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/presentation/lesson_practice/lab_prediction.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

class ForceLab extends StatefulWidget {
  const ForceLab({
    required this.spanish,
    required this.session,
    required this.onObserved,
    this.highlight,
    this.highlightLabel,
    super.key,
  });

  final bool spanish;
  final LessonLabState session;
  final ValueChanged<LabObservation> onObserved;
  final CoachHighlight? highlight;
  final String? highlightLabel;

  @override
  State<ForceLab> createState() => _ForceLabState();
}

class _ForceLabState extends State<ForceLab> {
  String t(String en, String es) => widget.spanish ? es : en;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.session,
    builder: (context, _) => _buildForce(context),
  );

  Widget _buildForce(BuildContext context) {
    final s = context.l10n;
    final state = widget.session;
    final left = state.leftForce.round();
    final right = state.rightForce.round();
    final net = right - left;
    final theme = Theme.of(context);
    final cool = theme.brightness == Brightness.dark
        ? const Color(0xff9fc5ff)
        : const Color(0xff22528c);
    final warm = theme.brightness == Brightness.dark
        ? const Color(0xffffc78c)
        : const Color(0xff8b460a);
    final success = lessonSuccessColor(context);
    final direction = net < 0 ? t('left', 'izquierda') : t('right', 'derecha');
    final status = net == 0
        ? t(
            'Balanced forces. Velocity stays constant.',
            'Fuerzas equilibradas. La velocidad se mantiene constante.',
          )
        : t(
            'Net force: ${net.abs()} N to the $direction.',
            'Fuerza neta: ${net.abs()} N hacia la $direction.',
          );
    final explanation = net == 0
        ? status
        : '$status ${t('The object accelerates in that direction.', 'El objeto acelera en esa dirección.')}';
    final leftLabel = t('Left force', 'Fuerza hacia la izquierda');
    final rightLabel = t('Right force', 'Fuerza hacia la derecha');

    void report() {
      final predictionLabel = switch (state.forcePrediction) {
        -1 => s.labLeft,
        0 => s.labBalanced,
        1 => s.labRight,
        _ => null,
      };
      final prediction = state.checkForcePrediction();
      widget.onObserved((
        input:
            '$leftLabel: ${state.leftForce.round()} N · $rightLabel: ${state.rightForce.round()} N${predictionLabel == null ? '' : ' · ${s.labPredictForce} $predictionLabel'}',
        result:
            '${_result(state.leftForce.round(), state.rightForce.round())} ${prediction == null
                ? ''
                : prediction
                ? s.labPredictionCorrect
                : s.labPredictionIncorrect}',
        correct: prediction,
      ));
    }

    return _ConceptLayout(
      title: t('Force diagram', 'Diagrama de fuerzas'),
      instruction: t(
        'Push the object in opposite directions. Compare the two arrows and their net force.',
        'Empuja el objeto en sentidos opuestos. Compara las dos flechas y su fuerza neta.',
      ),
      highlightLabel: widget.highlightLabel,
      diagram: _AnimatedDiagram(
        highlight: widget.highlight,
        target: Offset(state.leftForce, state.rightForce),
        painter: (value, focus) =>
            _ForcePainter(value, theme.colorScheme, cool, warm, success, focus),
      ),
      result: explanation,
      accent: net == 0
          ? success
          : net > 0
          ? warm
          : cool,
      controls: [
        LabPrediction(
          prompt: s.labPredictForce,
          labels: {-1: s.labLeft, 0: s.labBalanced, 1: s.labRight},
          selected: state.forcePrediction,
          correct: state.forcePredictionCorrect,
          onSelected: state.predictForce,
        ),
        _ConceptSlider(
          label: leftLabel,
          value: state.leftForce,
          units: 'N',
          min: 0,
          max: 12,
          divisions: 12,
          color: cool,
          onChanged: (value) => state.update(() => state.leftForce = value),
          onDone: report,
        ),
        _ConceptSlider(
          label: rightLabel,
          value: state.rightForce,
          units: 'N',
          min: 0,
          max: 12,
          divisions: 12,
          color: warm,
          onChanged: (value) => state.update(() => state.rightForce = value),
          onDone: report,
        ),
        OutlinedButton(
          onPressed: net == 0
              ? null
              : () {
                  state.update(() => state.rightForce = state.leftForce);
                  report();
                },
          child: Text(t('Balance the forces', 'Equilibrar las fuerzas')),
        ),
      ],
    );
  }

  String _result(int left, int right) {
    final net = right - left;
    if (net == 0) {
      return t(
        'The two forces cancel. Velocity stays constant.',
        'Las fuerzas se compensan. La velocidad se mantiene constante.',
      );
    }
    final direction = net < 0 ? t('left', 'izquierda') : t('right', 'derecha');
    return t(
      'The object accelerates to the $direction. The net force is ${net.abs()} N.',
      'El objeto acelera hacia la $direction. La fuerza neta es de ${net.abs()} N.',
    );
  }
}

class HeatFlowLab extends StatefulWidget {
  const HeatFlowLab({
    required this.spanish,
    required this.session,
    required this.onObserved,
    this.highlight,
    this.highlightLabel,
    super.key,
  });

  final bool spanish;
  final LessonLabState session;
  final ValueChanged<LabObservation> onObserved;
  final CoachHighlight? highlight;
  final String? highlightLabel;

  @override
  State<HeatFlowLab> createState() => _HeatFlowLabState();
}

class _HeatFlowLabState extends State<HeatFlowLab> {
  String t(String en, String es) => widget.spanish ? es : en;

  String _temperature(double value) {
    final formatted = value.toStringAsFixed(1);
    return widget.spanish ? formatted.replaceFirst('.', ',') : formatted;
  }

  String _direction(double difference) => difference > 0
      ? t('left to right', 'izquierda a derecha')
      : t('right to left', 'derecha a izquierda');

  void _observe({required bool transferred}) {
    final state = widget.session;
    final difference = state.leftTemperature - state.rightTemperature;
    widget.onObserved((
      input: transferred
          ? t('Transfer one step', 'Transferir un paso')
          : t('Set temperatures', 'Ajustar temperaturas'),
      result:
          '${_temperature(state.leftTemperature)} °C · ${_temperature(state.rightTemperature)} °C. '
          '${difference.abs() < .05 ? t('The temperatures match. No net heat flows.', 'Las temperaturas son iguales. No fluye calor neto.') : t('Heat moves from ${_direction(difference)}.', 'El calor fluye de ${_direction(difference)}.')}',
      correct: null,
    ));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.session,
    builder: (context, _) => _buildHeat(context),
  );

  Widget _buildHeat(BuildContext context) {
    final state = widget.session;
    final difference = state.leftTemperature - state.rightTemperature;
    final balanced = difference.abs() < .05;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final cool = dark ? const Color(0xff9fc5ff) : const Color(0xff22528c);
    final warm = dark ? const Color(0xffffbd8a) : const Color(0xff90430b);
    final neutral = lessonSuccessColor(context);
    final status = balanced
        ? t(
            'Same temperature. No net heat flow.',
            'Misma temperatura. No hay flujo neto de calor.',
          )
        : t(
            'Heat flows from ${_direction(difference)}.',
            'El calor fluye de ${_direction(difference)}.',
          );
    final leftLabel = t(
      'Left block temperature',
      'Temperatura del bloque izquierdo',
    );
    final rightLabel = t(
      'Right block temperature',
      'Temperatura del bloque derecho',
    );

    return _ConceptLayout(
      title: t('Heat flow', 'Flujo de calor'),
      instruction: t(
        'Compare two touching blocks. Each step transfers energy from warmer to cooler. This model uses equal heat capacities.',
        'Compara dos bloques en contacto. Cada paso transfiere energía del más caliente al más frío. El modelo usa capacidades térmicas iguales.',
      ),
      highlightLabel: widget.highlightLabel,
      diagram: _AnimatedDiagram(
        highlight: widget.highlight,
        target: Offset(state.leftTemperature, state.rightTemperature),
        painter: (value, focus) =>
            _HeatPainter(value, theme.colorScheme, cool, warm, neutral, focus),
      ),
      result: status,
      accent: balanced ? neutral : warm,
      controls: [
        _ConceptSlider(
          label: leftLabel,
          value: state.leftTemperature,
          units: '°C',
          min: 0,
          max: 80,
          divisions: 16,
          color: cool,
          valueText: _temperature,
          onChanged: (value) =>
              state.update(() => state.leftTemperature = value),
          onDone: () => _observe(transferred: false),
        ),
        _ConceptSlider(
          label: rightLabel,
          value: state.rightTemperature,
          units: '°C',
          min: 0,
          max: 80,
          divisions: 16,
          color: warm,
          valueText: _temperature,
          onChanged: (value) =>
              state.update(() => state.rightTemperature = value),
          onDone: () => _observe(transferred: false),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: balanced
                  ? null
                  : () {
                      // Both blocks have the same heat capacity, so the mean is conserved.
                      final transfer = difference.abs() <= 1
                          ? difference / 2
                          : difference * .25;
                      state.update(() {
                        state.leftTemperature -= transfer;
                        state.rightTemperature += transfer;
                      });
                      _observe(transferred: true);
                    },
              child: Text(t('Transfer one step', 'Transferir un paso')),
            ),
            TextButton(
              onPressed: () {
                state.update(() {
                  state.leftTemperature = 60;
                  state.rightTemperature = 20;
                });
                _observe(transferred: false);
              },
              child: Text(t('Reset', 'Reiniciar')),
            ),
          ],
        ),
      ],
    );
  }
}

class LatitudeLab extends StatefulWidget {
  const LatitudeLab({
    required this.spanish,
    required this.session,
    required this.onObserved,
    this.readLatitude,
    this.onLatitudeChanged,
    this.highlight,
    this.highlightLabel,
    super.key,
  });

  final ValueGetter<double>? readLatitude;
  final ValueChanged<double>? onLatitudeChanged;
  final bool spanish;
  final LessonLabState session;
  final ValueChanged<LabObservation> onObserved;
  final CoachHighlight? highlight;
  final String? highlightLabel;

  @override
  State<LatitudeLab> createState() => _LatitudeLabState();
}

class _LatitudeLabState extends State<LatitudeLab> {
  String t(String en, String es) => widget.spanish ? es : en;

  String _label(double value) {
    final degrees = value.round();
    return degrees == 0 ? '0°' : '${degrees.abs()}° ${degrees < 0 ? 'S' : 'N'}';
  }

  String _where(double latitude) => latitude == 0
      ? t('0° is the equator.', 'El ecuador está a 0°.')
      : latitude > 0
      ? t(
          '${_label(latitude)} is north of the equator.',
          '${_label(latitude)} está al norte del ecuador.',
        )
      : t(
          '${_label(latitude)} is south of the equator.',
          '${_label(latitude)} está al sur del ecuador.',
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.session,
    builder: (context, _) => _buildLatitude(context),
  );

  Widget _buildLatitude(BuildContext context) {
    double current() => widget.readLatitude?.call() ?? widget.session.latitude;
    final latitude = current();
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final north = dark ? const Color(0xffa3c9ff) : const Color(0xff245d83);
    final south = dark ? const Color(0xffffc588) : const Color(0xff89440b);
    final equator = lessonSuccessColor(context);
    final accent = latitude == 0
        ? equator
        : latitude > 0
        ? north
        : south;
    return _ConceptLayout(
      title: t('Latitude explorer', 'Explorador de latitud'),
      instruction: t(
        'Move the point across the equator. Latitude measures how far north or south the point is.',
        'Mueve el punto a través del ecuador. La latitud mide su posición al norte o al sur.',
      ),
      highlightLabel: widget.highlightLabel,
      diagram: _AnimatedDiagram(
        highlight: widget.highlight,
        target: Offset(latitude, 0),
        painter: (value, focus) => _LatitudePainter(
          value.dx,
          theme.colorScheme,
          north,
          south,
          equator,
          focus,
        ),
      ),
      result: _where(latitude),
      accent: accent,
      controls: [
        _ConceptSlider(
          label: t('Latitude', 'Latitud'),
          value: latitude,
          units: '',
          min: -90,
          max: 90,
          divisions: 18,
          valueText: _label,
          color: accent,
          onChanged:
              widget.onLatitudeChanged ??
              (value) =>
                  widget.session.update(() => widget.session.latitude = value),
          onDone: () => widget.onObserved((
            input:
                '${t('Selected latitude', 'Latitud elegida')}: ${_label(current())}',
            result: _where(current()),
            correct: null,
          )),
        ),
      ],
    );
  }
}

class _ConceptLayout extends StatelessWidget {
  const _ConceptLayout({
    required this.title,
    required this.instruction,
    required this.diagram,
    required this.result,
    required this.accent,
    required this.controls,
    this.highlightLabel,
  });

  final String title;
  final String instruction;
  final Widget diagram;
  final String result;
  final Color accent;
  final List<Widget> controls;
  final String? highlightLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 5),
        Text(instruction),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: .68,
            ),
          ),
          child: ExcludeSemantics(child: SizedBox(height: 116, child: diagram)),
        ),
        const SizedBox(height: 10),
        if (highlightLabel case final label?)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(label, style: theme.textTheme.labelLarge),
            ),
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            result,
            style: theme.textTheme.titleSmall?.copyWith(color: accent),
          ),
        ),
        const SizedBox(height: 12),
        ...controls,
      ],
    );
  }
}

class _ConceptSlider extends StatelessWidget {
  const _ConceptSlider({
    required this.label,
    required this.value,
    required this.units,
    required this.min,
    required this.max,
    required this.divisions,
    required this.color,
    required this.onChanged,
    required this.onDone,
    this.valueText,
  });

  final String label;
  final String units;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color color;
  final ValueChanged<double> onChanged;
  final VoidCallback onDone;
  final String Function(double)? valueText;

  @override
  Widget build(BuildContext context) {
    String format(double number) =>
        valueText?.call(number) ?? '${number.round()}';
    String measurement(double number) =>
        units.isEmpty ? format(number) : '${format(number)} $units';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$label · ${measurement(value)}'),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: color,
          label: measurement(value),
          semanticFormatterCallback: (n) => '$label: ${measurement(n)}',
          onChanged: onChanged,
          onChangeEnd: (_) => onDone(),
        ),
      ],
    );
  }
}

class _AnimatedDiagram extends StatelessWidget {
  const _AnimatedDiagram({
    required this.target,
    required this.highlight,
    required this.painter,
  });

  final Offset target;
  final CoachHighlight? highlight;
  final CustomPainter Function(Offset value, _DiagramFocus focus) painter;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<Offset>(
      tween: Tween(end: target),
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 230),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        if (highlight == null || reducedMotion) {
          return CustomPaint(
            painter: painter(value, (part: highlight, pulse: 0)),
          );
        }
        return TweenAnimationBuilder<double>(
          key: ValueKey(highlight),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 360),
          builder: (context, progress, _) => CustomPaint(
            painter: painter(value, (
              part: highlight,
              pulse: math.sin(math.pi * progress),
            )),
          ),
        );
      },
    );
  }
}

typedef _DiagramFocus = ({CoachHighlight? part, double pulse});

void _focusedArrow(
  Canvas canvas,
  Offset from,
  Offset end,
  Color color,
  _DiagramFocus focus,
  CoachHighlight part, {
  double stroke = 3,
}) {
  final selected = focus.part == part;
  if (selected && (end - from).distance < 3) {
    _focusedDot(canvas, from, color, focus, part, radius: 3);
    return;
  }
  if (selected) {
    _arrow(
      canvas,
      from,
      end,
      color.withValues(alpha: .20),
      stroke: stroke + 6 + 6 * focus.pulse,
    );
  }
  _arrow(canvas, from, end, color, stroke: selected ? stroke + 2 : stroke);
}

void _focusedDot(
  Canvas canvas,
  Offset centre,
  Color color,
  _DiagramFocus focus,
  CoachHighlight part, {
  required double radius,
}) {
  if (focus.part == part) {
    canvas.drawCircle(
      centre,
      radius + 5 + focus.pulse * 6,
      Paint()..color = color.withValues(alpha: .28),
    );
  }
  canvas.drawCircle(centre, radius, Paint()..color = color);
}

void _arrow(
  Canvas canvas,
  Offset from,
  Offset end,
  Color color, {
  double stroke = 3,
}) {
  final delta = end - from;
  if (delta.distance < 3) return;
  final paint = Paint()
    ..color = color
    ..strokeWidth = stroke
    ..strokeCap = StrokeCap.round;
  final direction = delta / delta.distance;
  final cross = Offset(-direction.dy, direction.dx);
  final tip = end - direction * math.min(delta.distance / 2, 10);
  canvas.drawLine(from, end, paint);
  canvas.drawLine(end, tip + cross * 5, paint);
  canvas.drawLine(end, tip - cross * 5, paint);
}

class _ForcePainter extends CustomPainter {
  const _ForcePainter(
    this.values,
    this.colors,
    this.cool,
    this.warm,
    this.success,
    this.focus,
  );

  final Offset values;
  final ColorScheme colors;
  final Color cool;
  final Color warm;
  final Color success;
  final _DiagramFocus focus;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * .39);
    final room = math.max(0.0, size.width / 2 - 39);
    final block = RRect.fromRectAndRadius(
      Rect.fromCenter(center: centre, width: 47, height: 35),
      const Radius.circular(9),
    );
    canvas.drawRRect(block, Paint()..color = colors.surface);
    canvas.drawRRect(
      block,
      Paint()
        ..color = colors.outline
        ..style = PaintingStyle.stroke,
    );
    final left = centre.translate(-26, 0);
    final right = centre.translate(26, 0);
    _focusedArrow(
      canvas,
      left,
      left.translate(-room * values.dx / 12, 0),
      cool,
      focus,
      CoachHighlight.leftForce,
    );
    _focusedArrow(
      canvas,
      right,
      right.translate(room * values.dy / 12, 0),
      warm,
      focus,
      CoachHighlight.rightForce,
    );
    final baseline = centre.translate(0, 38);
    final net = values.dy - values.dx;
    canvas.drawLine(
      baseline.translate(-room, 0),
      baseline.translate(room, 0),
      Paint()
        ..color = colors.outlineVariant
        ..strokeWidth = 1.5,
    );
    if (net.abs() < .1) {
      _focusedDot(
        canvas,
        baseline,
        success,
        focus,
        CoachHighlight.netForce,
        radius: 5,
      );
    } else {
      _focusedArrow(
        canvas,
        baseline,
        baseline.translate(room * net / 12, 0),
        net > 0 ? warm : cool,
        focus,
        CoachHighlight.netForce,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ForcePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.colors != colors ||
      oldDelegate.focus != focus;
}

class _HeatPainter extends CustomPainter {
  const _HeatPainter(
    this.values,
    this.colors,
    this.cool,
    this.warm,
    this.neutral,
    this.focus,
  );

  final Offset values;
  final ColorScheme colors;
  final Color cool;
  final Color warm;
  final Color neutral;
  final _DiagramFocus focus;

  @override
  void paint(Canvas canvas, Size size) {
    final left = Offset(size.width * .24, size.height / 2);
    final right = Offset(size.width * .76, size.height / 2);
    final side = math.min(size.width * .28, 68.0);

    void block(Offset centre, double temperature, CoachHighlight part) {
      final color = Color.lerp(cool, warm, temperature / 80)!;
      final box = RRect.fromRectAndRadius(
        Rect.fromCenter(center: centre, width: side, height: side),
        const Radius.circular(17),
      );
      if (focus.part == part) {
        canvas.drawRRect(
          box.inflate(3 + 4 * focus.pulse),
          Paint()..color = color.withValues(alpha: .28),
        );
      }
      canvas.drawRRect(
        box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: .86),
              color.withValues(alpha: .28),
            ],
          ).createShader(box.outerRect),
      );
      canvas.drawRRect(
        box,
        Paint()
          ..color = color
          ..strokeWidth = focus.part == part ? 3 : 1
          ..style = PaintingStyle.stroke,
      );
    }

    block(left, values.dx, CoachHighlight.leftHeatBlock);
    block(right, values.dy, CoachHighlight.rightHeatBlock);
    final delta = values.dx - values.dy;
    final a = left.translate(side / 2 + 10, 0);
    final b = right.translate(-side / 2 - 10, 0);
    if (delta.abs() < .1) {
      _focusedDot(
        canvas,
        size.center(Offset.zero),
        neutral,
        focus,
        CoachHighlight.heatTransfer,
        radius: 6,
      );
      return;
    }
    _focusedArrow(
      canvas,
      delta > 0 ? a : b,
      delta > 0 ? b : a,
      warm,
      focus,
      CoachHighlight.heatTransfer,
      stroke: 2 + delta.abs() / 35,
    );
    for (var i = 1; i <= 4; i++) {
      final point = Offset.lerp(a, b, i / 5)!;
      canvas.drawCircle(
        point.translate(0, -11),
        1.3 + delta.abs() / 40,
        Paint()..color = colors.secondary.withValues(alpha: .58),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeatPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.colors != colors ||
      oldDelegate.focus != focus;
}

class _LatitudePainter extends CustomPainter {
  const _LatitudePainter(
    this.degrees,
    this.colors,
    this.north,
    this.south,
    this.equator,
    this.focus,
  );

  final double degrees;
  final ColorScheme colors;
  final Color north;
  final Color south;
  final Color equator;
  final _DiagramFocus focus;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = math.min(size.shortestSide / 2 - 8, 50.0);
    final globe = Rect.fromCircle(center: centre, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(globe));
    canvas.drawRect(
      Rect.fromLTRB(globe.left, globe.top, globe.right, centre.dy),
      Paint()..color = north.withValues(alpha: .23),
    );
    canvas.drawRect(
      Rect.fromLTRB(globe.left, centre.dy, globe.right, globe.bottom),
      Paint()..color = south.withValues(alpha: .23),
    );
    final grid = Paint()
      ..color = colors.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    for (final width in [radius * .74, radius * 1.44, radius * 2]) {
      canvas.drawOval(
        Rect.fromCenter(center: centre, width: width, height: radius * 2),
        grid,
      );
    }
    for (final ordinate in [-.64, -.34, .34, .64]) {
      final y = centre.dy + radius * ordinate;
      canvas.drawLine(Offset(globe.left, y), Offset(globe.right, y), grid);
    }
    final left = Offset(globe.left, centre.dy);
    final right = Offset(globe.right, centre.dy);
    final selected = focus.part == CoachHighlight.equator;
    if (selected) {
      canvas.drawLine(
        left,
        right,
        Paint()
          ..color = equator.withValues(alpha: .25)
          ..strokeWidth = 8 + focus.pulse * 6,
      );
    }
    canvas.drawLine(
      left,
      right,
      Paint()
        ..color = equator
        ..strokeWidth = selected ? 4 : 2,
    );

    canvas.restore();
    canvas.drawOval(globe, grid);
    final radians = degrees * math.pi / 180;
    final point = centre.translate(
      radius * .27 * math.cos(radians),
      -radius * math.sin(radians),
    );
    final color = degrees.abs() < .1
        ? equator
        : degrees > 0
        ? north
        : south;
    canvas.drawCircle(point, 9, Paint()..color = color.withValues(alpha: .24));
    _focusedDot(
      canvas,
      point,
      color,
      focus,
      CoachHighlight.latitudeMarker,
      radius: 4.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LatitudePainter oldDelegate) =>
      oldDelegate.degrees != degrees ||
      oldDelegate.colors != colors ||
      oldDelegate.focus != focus;
}
