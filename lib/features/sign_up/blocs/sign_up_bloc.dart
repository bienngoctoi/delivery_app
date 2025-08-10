import 'dart:async';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_event.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc(this.repository) : super(SignUpInitial()) {
    on<GetVehicleEvent>(getVehicle);
    on<SendSignUpEvent>(signup);
  }

  final Repository repository;

  FutureOr<void> getVehicle(
      GetVehicleEvent event, Emitter<SignUpState> emit) async {
    try {
      emit(LoadVehicleState());
      final response = await repository.getVehicles();
      emit(SuccessVehicleState(vehicleList: response));
    } catch (e) {
      emit(ErrorVehicleState());
    }
  }

  FutureOr<void> signup(
      SendSignUpEvent event, Emitter<SignUpState> emit) async {
    try {
      emit(SignUpLoadingState());
      final response = await repository.signUp(
          fullName: event.fullName,
          phone: event.phone,
          email: event.email,
          address: event.address,
          avatar: event.avatar,
          password: event.password,
          vehicleType: event.vehicleType,
          licensePlate: event.licensePlate,
          referralCode: event.referralCode);
      if (response.code != 200) {
        emit(SignUpErrorState(msg: response.msg));
        return;
      }
      emit(SignUpSuccessState());
    } catch (e) {
      emit(SignUpErrorState(msg: e.toString()));
    }
  }
}
