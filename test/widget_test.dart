import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_pages.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/database/app_database.dart';
import 'package:krishikarobar/main.dart';

void main() {
  testWidgets('Initial welcome screen smoke test', (WidgetTester tester) async {
    Get.put<AppDatabase>(AppDatabase(), permanent: true);
    await tester.pumpWidget(const KrishiKarobarApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Krishi Karobar'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  test('Routes definition smoke test', () {
    expect(Routes.welcome, '/welcome');
    expect(AppPages.initial, Routes.welcome);
  });
}
