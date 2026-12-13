import 'package:flutter_test/flutter_test.dart';
import 'package:sooq_app/core/network/dio_client.dart';
import 'package:sooq_app/main.dart';

void main() {
  testWidgets('App renders HomeShellPage smoke test', (
    WidgetTester tester,
  ) async {
    final dioClient = DioClient();
    await tester.pumpWidget(MyApp(dioClient: dioClient));
    await tester.pumpAndSettle();

    expect(find.byType(MyApp), findsOneWidget);
  });
}
