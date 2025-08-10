part of 'profile_cubit.dart';

class ProfileState extends BaseState {
  const ProfileState({
    this.operating = false,
    super.isLoading,
    super.code,
    super.msg,
    this.currentUser,
    this.onlineSuccess,
  });

  final ProfileModel? currentUser;
  final bool operating;
  final bool? onlineSuccess;

  @override
  ProfileState copyWith({
    int? code,
    String? msg,
    bool? isLoading,
    ProfileModel? currentUser,
    bool? success,
    bool? isSuccess,
    bool? operating,
    bool? onlineSuccess,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      code: code ?? this.code,
      msg: msg ?? this.msg,
      currentUser: currentUser ?? this.currentUser,
      operating: operating ?? this.operating,
      onlineSuccess: onlineSuccess ?? this.onlineSuccess,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, code, msg, currentUser, operating, onlineSuccess];
}
