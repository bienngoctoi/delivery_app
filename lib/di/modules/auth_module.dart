import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_cubit.dart';
import 'package:delivery_app/features/reset_password/reset_password_cubit.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_bloc.dart';
import 'package:delivery_app/features/sign_up/sign_up_cubit.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_bloc.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_cubit.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_cubit.dart';
import 'package:get_it/get_it.dart';

void registerAuthModule(GetIt locator) {
  locator
    ..registerLazySingleton(() => LoginCubit(locator()))
    ..registerLazySingleton(() => SignUpCubit(locator()))
    ..registerLazySingleton(() => SignUpBloc(locator()))
    ..registerLazySingleton(() => VerifyPhoneCubit(locator()))
    ..registerLazySingleton(() => VerifyPhoneBloc(locator()))
    ..registerLazySingleton(() => PhoneForgotPassCubit(locator()))
    ..registerLazySingleton(() => VerifyForgotCubit(locator()))
    ..registerLazySingleton(() => ResetPasswordCubit(locator()));
}
