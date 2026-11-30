import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _imports = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

Iterable<File> _dartFiles(String directory) => Directory(directory)
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

bool _isDataUiImport(String uri) =>
    uri.contains('/presentation/') ||
    const {
      'package:flutter/material.dart',
      'package:flutter/cupertino.dart',
      'package:flutter/widgets.dart',
      'package:material_ui/material_ui.dart',
      'package:cupertino_ui/cupertino_ui.dart',
      'package:a2ui_flutter/a2ui_flutter.dart',
    }.contains(uri);

bool _isPresentationTransportImport(String uri) =>
    uri.startsWith('package:dio/') || uri.endsWith('_api_model.dart');

void main() {
  test('Pocketmaister data and presentation respect layer boundaries', () {
    final data = [
      for (final module in ['access', 'chess', 'coach', 'studio'])
        ..._dartFiles('lib/data/$module'),
    ];
    final presentation = [
      for (final module in ['access', 'studio'])
        ..._dartFiles('lib/presentation/$module'),
    ];
    expect(data, isNotEmpty);
    expect(presentation, isNotEmpty);
    for (final (files, forbidden) in [
      (data, _isDataUiImport),
      (presentation, _isPresentationTransportImport),
    ]) {
      for (final file in files) {
        for (final match in _imports.allMatches(file.readAsStringSync())) {
          expect(
            forbidden(match[1]!),
            isFalse,
            reason: '${file.path}: ${match[1]}',
          );
        }
      }
    }
  });

  test('layer rules reject synthetic UI and transport imports', () {
    expect(
      _isDataUiImport('package:poketmaister/presentation/studio/page.dart'),
      isTrue,
    );
    expect(_isDataUiImport('package:flutter/material.dart'), isTrue);
    expect(_isDataUiImport('package:material_ui/material_ui.dart'), isTrue);
    expect(_isDataUiImport('package:cupertino_ui/cupertino_ui.dart'), isTrue);
    expect(_isPresentationTransportImport('package:dio/dio.dart'), isTrue);
    expect(
      _isPresentationTransportImport(
        'package:poketmaister/data/coach/local_coach.dart',
      ),
      isFalse,
    );
  });
}
