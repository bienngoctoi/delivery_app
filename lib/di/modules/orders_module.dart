import 'package:delivery_app/features/action_route/action_route_cubit.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_cubit.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_cubit.dart';
import 'package:delivery_app/features/driver_order/driver_order_cubit.dart';
import 'package:delivery_app/features/image_package/image_package_cubit.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:get_it/get_it.dart';

void registerOrdersModule(GetIt locator) {
  locator
    ..registerLazySingleton(() => OrdersCubit(locator()))
    ..registerLazySingleton(() => DriverOrderCubit(locator()))
    ..registerLazySingleton(() => UpdateBatchOrderCubit(
          repository: locator(),
        ))
    ..registerLazySingleton(() => DriverDetailOrderCubit(locator()))
    ..registerLazySingleton(() => ActionRouteCubit(locator()))
    ..registerLazySingleton(() => DetailBatchCubit(locator()))
    ..registerLazySingleton(() => ImagePackageCubit(locator()));
}
