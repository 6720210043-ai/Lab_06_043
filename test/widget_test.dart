import 'package:flutter_test/flutter_test.dart';

import 'package:lab06_043/main.dart';

void main() {
  testWidgets('หน้าลงทะเบียนกิจกรรมนิสิตแสดงฟอร์มครบ', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('ลงทะเบียนเข้าร่วมกิจกรรมนิสิต'), findsOneWidget);
    expect(find.text('ข้อมูลพื้นฐาน'), findsOneWidget);
    expect(find.text('รายละเอียดเพิ่มเติม'), findsOneWidget);
    expect(find.text('เลือกวันที่จัดกิจกรรม *'), findsOneWidget);
    expect(find.text('ล้างข้อมูล'), findsOneWidget);
    expect(find.text('บันทึกข้อมูล'), findsOneWidget);
  });
}
