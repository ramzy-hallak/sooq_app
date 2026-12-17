import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sooq_app/core/presentation/widgets/app_ui.dart';

void main() {
  testWidgets('responsive actions stack on a narrow, text-scaled screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: AppResponsiveActions(
                children: [
                  FilledButton(onPressed: null, child: Text('حفظ التعديلات')),
                  OutlinedButton(onPressed: null, child: Text('حذف العنصر')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('حفظ التعديلات'), findsOneWidget);
    expect(find.text('حذف العنصر'), findsOneWidget);
  });

  testWidgets('responsive actions stay on a row on a wide screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 640));
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AppResponsiveActions(
              children: [
                FilledButton(onPressed: null, child: Text('تعديل')),
                OutlinedButton(onPressed: null, child: Text('حذف')),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });
}
