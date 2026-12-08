import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribbl_clone/home.dart';
import 'package:skribbl_clone/create_room_screen.dart';
import 'package:skribbl_clone/join_room_screen.dart';

void main() {
  testWidgets('Home screen renders Create and Join buttons and navigates', (
    WidgetTester tester,
  ) async {
    // تشغيل شاشة البداية داخل MaterialApp
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    // التأكد من ظهور عنوان اللعبة وأزرار الإنشاء والانضمام
    expect(find.text('Create/Join a room to play!'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);

    // اختبار الضغط على زر Create والانتقال لشاشة إنشاء الغرفة
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateRoomScreen), findsOneWidget);

    // العودة لشاشة البداية
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // اختبار الضغط على زر Join والانتقال لشاشة الانضمام
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinRoomScreen), findsOneWidget);
  });
}
