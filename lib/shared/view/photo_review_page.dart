import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:delivery_app/core/core.dart';

class PhotoReviewPage extends StatelessWidget {
  final File imgFile;

  const PhotoReviewPage({super.key, required this.imgFile});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => context.pop(),
        child: Image.file(
          imgFile,
          fit: BoxFit.contain,
        ));
  }
}
