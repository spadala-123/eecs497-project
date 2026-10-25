// - Tests that filtering by Sidewalks returns the expected sample barrier.
// - Checks that submitting an update adds its text to the barrier's history.
// - Verifies that resolving a barrier removes it from the visible reports.
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_access/store.dart';
void main() {
  test('Filters and resolution affect both map and list data', () {
    final store = BarrierStore();
    store.filter({'Sidewalks'});
    expect(store.visible.length, 1);
    final barrier = store.visible.single;
    store.update(barrier, 'Still blocked');
    expect(barrier.updates.single, contains('Still blocked'));
    store.resolve(barrier);
    expect(store.visible, isEmpty);
    store.dispose();
  });
}
