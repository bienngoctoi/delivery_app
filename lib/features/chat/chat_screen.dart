import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/shared_component.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // final AudioPlayer audioPlayer = AudioPlayer();
  // @override
  // void initState() async {
  //   audioPlayer.play(AssetSource(SharedSoud.newOrder)).catchError((onError) {
  //     debugPrint(onError.toString());
  //   });
  //   super.initState();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: violet100,
        appBar: AppBar(
            centerTitle: true,
            title: Text(
              "Hội thoại",
              style: SharedTextTheme.superBold16.apply(color: colorWhite),
            ),
            backgroundColor: violet800),
        body: Center(child: SharedComponents().developingWidget()));
  }
}
