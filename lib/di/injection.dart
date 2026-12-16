import 'package:delivery_app/core/environment.dart';
import 'package:get_it/get_it.dart';

import 'modules/app_module.dart';
import 'modules/auth_module.dart';
import 'modules/data_module.dart';
import 'modules/orders_module.dart';
import 'modules/profile_module.dart';
import 'modules/services_module.dart';
import 'modules/wallet_module.dart';

/// Composition root shared by every application flavor.
void configureDependencies({
  required Env environment,
  GetIt? locator,
}) {
  final container = locator ?? GetIt.instance;

  registerDataModule(container, environment);
  registerServicesModule(container, environment);
  registerAuthModule(container);
  registerProfileModule(container);
  registerOrdersModule(container);
  registerWalletModule(container);
  registerAppModule(container);
}
