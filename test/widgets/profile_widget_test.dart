import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/models/user.dart';
import 'package:flutter_widgets_taras/widgets/profile_widget.dart';
import 'package:material_ui/material_ui.dart';

const user = User(name: 'Вадим Тарас', email: 'v@example.com', role: 'Студент');
Widget wrap(Widget child, {double width = 500}) =>
    MaterialApp(home: Scaffold(body: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: child))));

void main() {
  test('initials беруться з перших двох слів', () {
    expect(user.initials, 'ВТ');
    expect(const User(name: '  ', email: 'a@b').initials, '');
    expect(const User(name: 'Іван', email: 'a@b').initials, 'І');
  });

  testWidgets('expanded показує ім’я, роль, email і кнопку редагування', (tester) async {
    var edits = 0;
    await tester.pumpWidget(wrap(ProfileWidget(user: user, onEditPressed: () => edits++)));
    expect(find.text('Вадим Тарас'), findsOneWidget);
    expect(find.text('Студент'), findsOneWidget);
    expect(find.text('v@example.com'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    expect(edits, 1);
  });

  testWidgets('compact показує тільки аватар і ім’я', (tester) async {
    await tester.pumpWidget(wrap(const ProfileWidget(user: user, isCompact: true)));
    expect(find.text('Вадим Тарас'), findsOneWidget);
    expect(find.text('v@example.com'), findsNothing);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('без onEditPressed кнопки редагування немає', (tester) async {
    await tester.pumpWidget(wrap(const ProfileWidget(user: user)));
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('вузький контейнер перебудовує вміст у колонку (аватар над ім’ям)', (tester) async {
    await tester.pumpWidget(wrap(ProfileWidget(user: user, onEditPressed: () {}), width: 280));
    final avatar = tester.getCenter(find.byType(CircleAvatar));
    final name = tester.getCenter(find.text('Вадим Тарас'));
    expect(name.dy, greaterThan(avatar.dy));
    expect((name.dx - avatar.dx).abs(), lessThan(5));
  });
}
