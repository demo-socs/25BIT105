import 'package:flutter_test/flutter_test.dart';
import 'package:capora/services/database_service.dart';

void main() {
  test('DatabaseService initializes, writes, reads, and clears tables', () async {
    final db = DatabaseService.instance;
    await db.init();
    expect(db.isInitialized, isTrue);

    await db.writeTable('test_items', [
      {'id': '1', 'name': 'Capora Item'},
    ]);
    final rows = db.readTable('test_items');
    expect(rows.length, 1);
    expect(rows.first['name'], 'Capora Item');

    await db.clearAll();
    expect(db.readTable('test_items'), isEmpty);
  });
}
