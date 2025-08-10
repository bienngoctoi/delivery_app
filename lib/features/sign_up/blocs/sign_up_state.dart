import 'package:delivery_app/data/models/vehicle_model.dart';

abstract class SignUpState {}

class SignUpInitial extends SignUpState {}

class SignUpLoadingState extends SignUpState {}

class SignUpSuccessState extends SignUpState {}

class SignUpErrorState extends SignUpState {
  final String msg;
  SignUpErrorState({required this.msg});
}

class LoadVehicleState extends SignUpState {}

class SuccessVehicleState extends SignUpState {
  final List<VehicleModel>? vehicleList;
  SuccessVehicleState({this.vehicleList});
}

class ErrorVehicleState extends SignUpState {}
