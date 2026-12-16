import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _form(TextEditingController controller, {FocusNode? node}) {
  return MaterialApp(
    home: Builder(builder: (context) {
      ScreenUtil.init(context);
      return Scaffold(
        body: AppTextFormField(
          labelText: 'Name',
          controller: controller,
          focusNode: node,
        ),
      );
    }),
  );
}

void main() {
  testWidgets('swaps focus listeners and leaves caller-owned nodes usable',
      (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    final controller = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_form(controller, node: first));
    first.requestFocus();
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.clear_circled), findsOneWidget);

    await tester.pumpWidget(_form(controller, node: second));
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.clear_circled), findsNothing);
    second.requestFocus();
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.clear_circled), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    // Both nodes still accept listeners after the field is gone.
    first.addListener(() {});
    second.addListener(() {});
  });

  testWidgets('clears prefilled text on the current controller only',
      (tester) async {
    final first = TextEditingController(text: 'first');
    final second = TextEditingController(text: 'second');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.pumpWidget(_form(first));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.clear_circled));
    await tester.pump();
    expect(first.text, isEmpty);

    await tester.pumpWidget(_form(second));
    await tester.tap(find.byIcon(CupertinoIcons.clear_circled));
    await tester.pump();
    expect(second.text, isEmpty);
  });
}
