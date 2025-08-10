part of 'cubit.dart';

abstract class BaseState extends Equatable {
  final bool isLoading;
  final String? msg;
  final int? code;
  final bool? success;

  const BaseState({
    this.isLoading = false,
    this.msg,
    this.code,
    this.success,
  });

  @override
  List<Object?> get props => [isLoading, msg, code, success];

  BaseState copyWith({bool? isLoading, String? msg, int? code, bool? success});

  bool get hasError =>
      !isLoading && (success == false || (code != null && code != 200));
}