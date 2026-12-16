import 'dart:async';

import 'package:delivery_app/bootstrap.dart';
import 'package:delivery_app/core/environment.dart';

void main() {
  runZonedGuarded(
    () async => bootstrap(Env.development),
    (error, stackTrace) {},
  );
}
