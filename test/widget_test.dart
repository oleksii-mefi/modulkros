import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:untitled/main.dart';

void main() {
  testWidgets('Додавання нової книги до списку', (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());

    expect(find.text('Книги (6)'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Нова книга');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Книги (7)'), findsOneWidget);
  });
}
