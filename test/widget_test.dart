import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_2/main.dart';

void main() {
  testWidgets('CurrencyConverterApp запускается без ошибок', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(CurrencyConverterApp(prefs: prefs));

    expect(find.text('Конвертер валют'), findsOneWidget);
  });
}