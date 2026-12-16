import 'package:delivery_app/features/splash/splash_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash ignores completion after early disposal', (tester) async {
    final cubit = SplashCubit();
    final pending = cubit.onInit();
    await cubit.close();
    await tester.pump(const Duration(seconds: 1));
    await pending;
    expect(cubit.state.code, isNull);
  });
}
