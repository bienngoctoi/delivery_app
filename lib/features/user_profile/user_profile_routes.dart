import 'package:delivery_app/features/edit_profile/edit_profile_route.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery_app/features/user_profile/user_profile_page.dart';

class UserProfileRoutes {
  UserProfileRoutes._();
  //
  static const routeName = '/main-screen/user_profile';

  //
  static final routes = [
    GoRoute(
      path: "user_profile",
      name: routeName,
      builder: (_, state) {
        return const UserProfilePage();
      },
      routes: [...EditProfileRoute.routes],
    )
  ];
}
