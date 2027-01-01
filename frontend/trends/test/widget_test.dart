import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trends/main.dart';
import 'package:trends/state/app_state.dart';

void main() {
  testWidgets('App shell renders bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const TrendyApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });
}
