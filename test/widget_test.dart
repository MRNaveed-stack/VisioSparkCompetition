import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_navigator/main.dart';

void main() {
  testWidgets('Campus Navigator initial launch test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CampusNavigatorApp()));
    await tester.pumpAndSettle();

    // Verify Screen 1 initial title
    expect(find.text('Explore Your Campus'), findsOneWidget);
    expect(find.text('User / Visitor'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });
}
