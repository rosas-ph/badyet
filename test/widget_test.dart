import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BadyetApp launches progressive setup when no accounts exist', (
    WidgetTester tester,
  ) async {
    final db = BadyetDatabase(openBadyetInMemoryExecutor());
    final state = BadyetAppState(
      handle: ManagedDatabaseHandle(
        database: db,
        accessMode: DatabaseAccessMode.readWrite,
      ),
      clock: () => DateTime.utc(2027, 3, 15, 8, 0, 0),
    );
    await state.refresh();

    await tester.pumpWidget(BadyetApp(injectedState: state));
    await tester.pumpAndSettle();

    expect(find.text('Start Your Bádyet'), findsOneWidget);
    expect(find.text('Money I already have'), findsOneWidget);
    expect(find.text('Newly received income'), findsOneWidget);

    await state.disposeDatabase();
    state.dispose();
  });
}
