import 'package:delivery_app/features/chat/chat_screen.dart';
import 'package:go_router/go_router.dart';

class ChatRoutes {
  ChatRoutes._();
  //
  static const routeName = '/main-screen/chat_routes';

  //
  static final routes = [
    GoRoute(
      path: "chat_routes",
      name: routeName,
      builder: (_, state) {
        return const ChatScreen();
      },
      routes: const [],
    )
  ];
}
