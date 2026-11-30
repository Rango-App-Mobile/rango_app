import 'package:flutter_test/flutter_test.dart';
import 'package:rango_app/app/app.dart';
import 'package:rango_app/app/missing_keys_app.dart';
import 'package:rango_app/main.dart' as app;

void main() {
  // `flutter test` runs without env.json, so there is no Firebase key here.
  testWidgets('without the Firebase keys the app only says so', (tester) async {
    await app.main();
    await tester.pump();

    expect(find.byType(MissingKeysApp), findsOneWidget);
    expect(find.textContaining('Faltam as chaves'), findsOneWidget);
    expect(find.byType(RangoApp), findsNothing);
  });
}
