import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  testWidgets('status badge shows the status in Serbian', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: RafTheme.light(),
        home: const Scaffold(body: StatusBadge(status: Pending())),
      ),
    );
    expect(find.text('Na čekanju'), findsOneWidget);
  });
}
