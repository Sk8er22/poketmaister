// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/presentation/lesson_practice/lab_prediction.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

/// An offline scale experiment: a fixed 4 cm route represents more or less
/// ground as the map scale changes.
class MapScaleLab extends StatefulWidget {
  const MapScaleLab({
    required this.spanish,
    this.session,
    this.onObserved,
    super.key,
  });

  final bool spanish;
  final LessonLabState? session;
  final ValueChanged<LabObservation>? onObserved;

  @override
  State<MapScaleLab> createState() => _MapScaleLabState();
}

class _MapScaleLabState extends State<MapScaleLab> {
  final _local = LessonLabState();
  LessonLabState get _state => widget.session ?? _local;
  double get _kilometresPerCm => _state.kilometresPerCm;

  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _state,
    builder: (context, _) => _buildMap(context),
  );

  Widget _buildMap(BuildContext context) {
    final es = widget.spanish;
    final s = context.l10n;
    final theme = Theme.of(context);
    final distance = _kilometresPerCm.round() * 4;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ratio = (_kilometresPerCm.round() * 100000)
        .toString()
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => es ? '.' : ',',
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          es ? 'Escala del mapa' : 'Map scale',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          es
              ? 'La ruta mide 4 cm en el mapa.'
              : 'The route is 4 cm on the map.',
        ),
        const SizedBox(height: 12),
        Semantics(
          label: es
              ? 'Ruta de 4 centímetros entre dos puntos'
              : 'Four centimetre route between two points',
          child: ExcludeSemantics(
            child: SizedBox(
              height: 64,
              child: CustomPaint(painter: _MapPainter(theme.colorScheme)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        LabPrediction(
          prompt: s.labPredictMap,
          labels: {-1: s.labDecrease, 0: s.labSame, 1: s.labIncrease},
          selected: _state.mapPrediction,
          correct: _state.mapPredictionCorrect,
          onSelected: _state.predictMap,
        ),
        Text('1 cm = ${_kilometresPerCm.round()} km · 1:$ratio'),
        Slider(
          value: _kilometresPerCm,
          min: 1,
          max: 10,
          divisions: 9,
          label: '1 cm = ${_kilometresPerCm.round()} km',
          semanticFormatterCallback: (value) => es
              ? '1 centímetro equivale a ${value.round()} kilómetros'
              : '1 centimetre equals ${value.round()} kilometres',
          onChanged: (value) =>
              _state.update(() => _state.kilometresPerCm = value),
          onChangeEnd: (value) {
            final scale = value.round();
            final predicted = _state.mapPrediction;
            final predictionLabel = switch (predicted) {
              -1 => s.labDecrease,
              0 => s.labSame,
              1 => s.labIncrease,
              _ => null,
            };
            final prediction = _state.checkMapPrediction();
            widget.onObserved?.call((
              input:
                  '${es ? 'Escala elegida: 1 cm = $scale km' : 'Selected scale: 1 cm = $scale km'}${predictionLabel == null ? '' : ' · ${s.labPredictMap} $predictionLabel'}',
              result:
                  '${es ? 'A esta escala, cada centímetro representa $scale km. La ruta de 4 cm mide ${scale * 4} km.' : 'At this scale, each centimetre represents $scale km. The 4 cm route covers ${scale * 4} km.'} ${prediction == null
                      ? ''
                      : prediction
                      ? s.labPredictionCorrect
                      : s.labPredictionIncorrect}',
              correct: prediction,
            ));
          },
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            es ? 'Distancia real: $distance km' : 'Real distance: $distance km',
            style: theme.textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                width: constraints.maxWidth * distance / 40,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Text(
          es
              ? '4 × ${_kilometresPerCm.round()} = $distance km'
              : '4 × ${_kilometresPerCm.round()} = $distance km',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// A 100 m race where speed can be changed during the run.
class MotionLab extends StatefulWidget {
  const MotionLab({
    required this.spanish,
    this.active = true,
    this.session,
    this.onObserved,
    super.key,
  });

  final bool spanish;
  final bool active;
  final LessonLabState? session;
  final ValueChanged<LabObservation>? onObserved;

  @override
  State<MotionLab> createState() => _MotionLabState();
}

class _MotionLabState extends State<MotionLab> {
  final _local = LessonLabState();
  LessonLabState get _state => widget.session ?? _local;
  double get _speed => _state.speed;
  double get _distance => _state.distance;
  double get _seconds => _state.seconds;
  Timer? _timer;
  final Stopwatch _watch = Stopwatch();
  int _lastMicros = 0;

  bool get _running => _timer != null;

  void _advance(double seconds) {
    final remaining = 100 - _distance;
    final used = math.min(seconds, remaining / _speed);
    _state.distance += _speed * used;
    _state.seconds += used;
    if (_distance >= 100 - 0.000001) {
      _state.distance = 100;
      _stop();
    }
  }

  void _sync() {
    final now = _watch.elapsedMicroseconds;
    _advance((now - _lastMicros) / Duration.microsecondsPerSecond);
    _lastMicros = now;
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _watch.stop();
  }

  void _start() {
    if (_distance >= 100 || !widget.active) return;
    _watch
      ..reset()
      ..start();
    _lastMicros = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      _state.update(_sync);
      if (!_running) _report(finished: true);
    });
  }

  @override
  void didUpdateWidget(covariant MotionLab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active && _running) {
      _sync();
      _stop();
    }
  }

  @override
  void dispose() {
    if (_running) _sync();
    _stop();
    super.dispose();
  }

  void _report({bool finished = false, bool speedChanged = false}) {
    final es = widget.spanish;
    final speed = _speed.round();
    final distance = _distance.toStringAsFixed(1);
    final seconds = _seconds.toStringAsFixed(1);
    final input = speedChanged
        ? (es ? 'Velocidad elegida: $speed m/s' : 'Selected speed: $speed m/s')
        : (es
              ? 'Distancia medida: $distance m'
              : 'Measured distance: $distance m');
    widget.onObserved?.call((
      input: input,
      result: finished
          ? (es
                ? '¡Meta! Recorriste 100 m en $seconds s.'
                : 'You reached the finish! The 100 m race took $seconds s.')
          : (es
                ? 'La pista marca $distance m tras $seconds s. A $speed m/s, cada segundo añade $speed metros.'
                : 'The track shows $distance m after $seconds s. At $speed m/s, each second adds $speed metres.'),
      correct: null,
    ));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _state,
    builder: (context, _) => _buildMotion(context),
  );

  Widget _buildMotion(BuildContext context) {
    final es = widget.spanish;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // A setting change while the race is running must stop the animation.
    if (reduceMotion && _running) {
      _sync();
      _stop();
    }
    final distance = _distance.toStringAsFixed(1);
    final seconds = _seconds.toStringAsFixed(1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          es ? 'Carrera de 100 m' : '100 m race',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          es
              ? 'Cambia la velocidad y observa la distancia recorrida.'
              : 'Change the speed and watch the distance travelled.',
        ),
        const SizedBox(height: 12),
        Semantics(
          label: es
              ? 'Posición en la pista: $distance de 100 metros'
              : 'Track position: $distance of 100 metres',
          child: ExcludeSemantics(
            child: SizedBox(
              height: 48,
              child: CustomPaint(
                painter: _TrackPainter(theme.colorScheme, _distance / 100),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: !_running,
          child: Text(
            '$distance m · $seconds s',
            style: theme.textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          es
              ? 'Velocidad: ${_speed.round()} m/s'
              : 'Speed: ${_speed.round()} m/s',
        ),
        Slider(
          value: _speed,
          min: 1,
          max: 10,
          divisions: 9,
          label: '${_speed.round()} m/s',
          semanticFormatterCallback: (value) => es
              ? '${value.round()} metros por segundo'
              : '${value.round()} metres per second',
          onChanged: (value) => _state.update(() {
            if (_running) _sync();
            _state.speed = value;
          }),
          onChangeEnd: (_) => _report(speedChanged: true),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (reduceMotion)
              FilledButton(
                onPressed: _distance >= 100
                    ? null
                    : () {
                        _state.update(() => _advance(1));
                        _report(finished: _distance >= 100);
                      },
                child: Text(es ? 'Avanzar 1 s' : 'Advance 1 s'),
              )
            else
              FilledButton(
                onPressed: _distance >= 100
                    ? null
                    : () {
                        final wasRunning = _running;
                        setState(() {
                          if (wasRunning) {
                            _sync();
                            _stop();
                          } else {
                            _start();
                          }
                        });
                        if (wasRunning) _report(finished: _distance >= 100);
                      },
                child: Text(
                  _running
                      ? (es ? 'Pausar' : 'Pause')
                      : (es ? 'Iniciar' : 'Start'),
                ),
              ),
            OutlinedButton(
              onPressed: () => _state.update(() {
                _stop();
                _state.distance = 0;
                _state.seconds = 0;
              }),
              child: Text(es ? 'Reiniciar' : 'Reset'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.colors);
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = colors.surfaceContainerHighest;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      background,
    );
    final river = Path()
      ..moveTo(size.width * .25, 0)
      ..cubicTo(
        size.width * .4,
        size.height * .3,
        size.width * .18,
        size.height * .7,
        size.width * .35,
        size.height,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = colors.secondary.withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    final route = Path()
      ..moveTo(20, size.height * .65)
      ..quadraticBezierTo(
        size.width * .38,
        size.height * .13,
        size.width - 20,
        size.height * .35,
      );
    canvas.drawPath(
      route,
      Paint()
        ..color = colors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final point in [
      Offset(20, size.height * .65),
      Offset(size.width - 20, size.height * .35),
    ]) {
      canvas.drawCircle(point, 5, Paint()..color = colors.primary);
      canvas.drawCircle(point, 2, Paint()..color = colors.onPrimary);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.colors, this.progress);
  final ColorScheme colors;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 12.0;
    final width = math.max(0.0, size.width - inset * 2);
    final y = size.height * .65;
    canvas.drawLine(
      Offset(inset, y),
      Offset(inset + width, y),
      Paint()
        ..color = colors.outline
        ..strokeWidth = 2,
    );
    for (var i = 0; i <= 4; i++) {
      final x = inset + width * i / 4;
      canvas.drawLine(
        Offset(x, y - 4),
        Offset(x, y + 4),
        Paint()
          ..color = colors.outline
          ..strokeWidth = 2,
      );
    }
    final x = inset + width * progress.clamp(0.0, 1.0);
    canvas.drawCircle(Offset(x, y - 10), 7, Paint()..color = colors.primary);
    canvas.drawCircle(Offset(x, y - 10), 3, Paint()..color = colors.onPrimary);
  }

  @override
  bool shouldRepaint(covariant _TrackPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}
