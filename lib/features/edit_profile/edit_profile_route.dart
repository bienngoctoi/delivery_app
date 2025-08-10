import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/features/edit_profile/edit_profile_screen.dart';
import 'package:go_router/go_router.dart';

class EditProfileRoute {
  EditProfileRoute._();

  static const routeName = '/main-screen/edit_profile';

  static final routes = [
    GoRoute(
      path: "edit_profile",
      name: routeName,
      builder: (_, state) {
        final profileData = state.extra as ProfileDriverData;

        return EditProfileScreen(
          profileData: profileData,
        );
      },
      routes: const [],
    )
  ];
}
