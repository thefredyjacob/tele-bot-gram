import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tele_bot_gram/theme.dart';

void main() {
  testWidgets('app theme renders the basic application surface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(
          body: Center(child: Text('Tele Bot Gram')),
        ),
      ),
    );

    expect(find.text('Tele Bot Gram'), findsOneWidget);
  });
}
