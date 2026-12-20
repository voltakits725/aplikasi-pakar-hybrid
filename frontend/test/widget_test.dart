import 'package:flutter_test/flutter_test.dart';
import 'package:tingkat_stres_karyawan/main.dart';

void main() {
  testWidgets('MindSync app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StresDeteksiApp());
    expect(find.text('MindSync'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Hai, apa kabarmu hari ini?'), findsOneWidget);
  });
}
