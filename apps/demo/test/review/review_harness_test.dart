/// Runs the review matrix's own machinery over small stories, so a gap in
/// the harness fails here rather than passing a real route.
library;

import 'package:demo/main.directories.g.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_matrix_test.dart';

void main() {
  group('a run filtered to one story', () {
    final scope = reviewScope([
      ...directories,
      plantedStories,
    ], only: 'remixdialog/dialog-component');

    test('names every route it skips', () {
      expect(scope.routes, contains('components/remixdialog/dialog-component'));
      expect(
        scope.skipped,
        contains('components/fortalactionbutton/action-button-component'),
      );
      expect(
        scope.skipped,
        isNot(contains('components/remixdialog/dialog-component')),
      );
    });
  });
}
