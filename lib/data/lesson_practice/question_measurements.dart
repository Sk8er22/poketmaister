import 'dart:math' as math;

import 'package:poketmaister/data/coach/coach_visual.dart';

enum MeasurementKind { map, journey, forces }

class QuestionMeasurements {
  const QuestionMeasurements(
    this.kind,
    this.total,
    this.quantity,
    this.unit,
    this.outputUnit, {
    this.example = false,
  });

  final MeasurementKind kind;
  // For a journey or map, quantity is the distance per unit. For forces,
  // total and quantity are the original left and right force magnitudes.
  final int total;
  final double quantity;
  final String unit;
  final String outputUnit;
  final bool example;

  int get steps => kind == MeasurementKind.forces
      ? math.min(total, quantity.toInt())
      : total;

  Map<String, Object?> atStep(int requested) {
    final step = requested.clamp(0, steps);
    return {
      'kind': kind.name,
      'source': example
          ? 'separate example requested by learner'
          : 'question measurements',
      'step': step,
      if (kind == MeasurementKind.forces) ...{
        'originalLeftN': total,
        'originalRightN': quantity.toInt(),
        'remainingLeftN': total - step,
        'remainingRightN': quantity.toInt() - step,
      } else ...{
        'unitsInQuestion': total,
        'inputUnit': unit,
        'distancePerUnit': quantity,
        'distanceUnit': outputUnit,
        'distanceAtStep': step * quantity,
      },
    };
  }
}

final _ratio = RegExp(r'\b1\s*:\s*(\d{1,3}(?:[,\.\s]\d{3})+|\d+)\b');
final _length = RegExp(r'(?<![\d.,−-])\b(\d{1,6})\s*cm\b');
final _forces = RegExp(r'←\s*(\d{1,6})\s*N\s*\|\s*(\d{1,6})\s*N\s*→');
final _hours = RegExp(
  r'(?<![\d.,−-])\b(\d{1,6})\s*(?:h|hours?|horas?)\b',
  caseSensitive: false,
);
final _seconds = RegExp(
  r'(?<![\d.,−-])\b(\d{1,6})\s*(?:s|seconds?|segundos?)\b',
  caseSensitive: false,
);
final _km = RegExp(r'(?<![\d.,−-])\b(\d{1,6})\s*km\b(?!/)');
final _speed = RegExp(r'(?<![\d.,−-])\b(\d{1,6})\s*m/s\b');

QuestionMeasurements? questionMeasurements(
  String prompt,
  CoachVisual? visual, {
  bool example = false,
}) {
  int? read(RegExp regex) => int.tryParse(regex.firstMatch(prompt)?[1] ?? '');
  switch (visual) {
    case CoachVisual.forces:
      final forces = _forces.firstMatch(prompt);
      if (forces != null) {
        return QuestionMeasurements(
          MeasurementKind.forces,
          int.parse(forces[1]!),
          double.parse(forces[2]!),
          'N',
          'N',
        );
      }
      if (example) {
        return const QuestionMeasurements(
          MeasurementKind.forces,
          4,
          6,
          'N',
          'N',
          example: true,
        );
      }
    case CoachVisual.mapScale:
      final ratio = int.tryParse(
        (_ratio.firstMatch(prompt)?[1] ?? '').replaceAll(RegExp(r'\D'), ''),
      );
      final cm = read(_length);
      if (cm != null && cm > 0 && ratio != null && ratio > 0) {
        return QuestionMeasurements(
          MeasurementKind.map,
          cm,
          ratio / 100000,
          'cm',
          'km',
        );
      }
      if (example) {
        return const QuestionMeasurements(
          MeasurementKind.map,
          4,
          2,
          'cm',
          'km',
          example: true,
        );
      }
    case CoachVisual.motion:
      final hours = read(_hours);
      final distance = read(_km);
      if (hours != null && hours > 0 && distance != null) {
        return QuestionMeasurements(
          MeasurementKind.journey,
          hours,
          distance / hours,
          'h',
          'km',
        );
      }
      final seconds = read(_seconds);
      final speed = read(_speed);
      if (seconds != null && seconds > 0 && speed != null) {
        return QuestionMeasurements(
          MeasurementKind.journey,
          seconds,
          speed.toDouble(),
          's',
          'm',
        );
      }
      if (example) {
        return const QuestionMeasurements(
          MeasurementKind.journey,
          5,
          3,
          's',
          'm',
          example: true,
        );
      }
    default:
      return null;
  }
  return null;
}

int questionLatitude(String prompt) {
  final match = RegExp(
    r'\b(\d{1,2})\s*°\s*([NS])\b',
    caseSensitive: false,
  ).firstMatch(prompt);
  if (match == null) return 0;
  final degrees = int.parse(match[1]!);
  if (degrees > 90) return 0;
  return match[2]!.toUpperCase() == 'S' ? -degrees : degrees;
}
