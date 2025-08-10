// import 'package:delivery_app/core/cubit/cubit.dart';
// import 'package:delivery_app/core/network/utils/string.dart';
// import 'package:delivery_app/data/models/common_success_model.dart';
// import 'package:delivery_app/data/repositories/repository.dart';
// import 'package:flutter/foundation.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// mixin UpdateBatchOrderStatusMixin<T extends BaseState> {
//   Repository get repository;
//   BaseCubit<T> get cubit;

//   @protected
//   // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
//   emit(T state) => cubit.emit(state);

//   @protected
//   T get state => cubit.state;

//   Future<bool> updateCallback(
//     Future<CommonSuccessModel?> Function(String token) updateFunc,
//   ) async {
//     try {
//       emit(state.copyWith(isLoading: true) as T);
//       final SharedPreferences prefs = await SharedPreferences.getInstance();
//       final String? token = prefs.getString(accessToken);
//       if (token == null) throw Exception("Token is missing");

//       var response = await updateFunc(token);
//       if (response?.code == 200) return true;
//       emit(
//         state.copyWith(
//           isLoading: false,
//           msg: response?.message,
//           code: response?.code,
//           success: false,
//         ) as T,
//       );
//     } catch (e) {
//       emit(
//         state.copyWith(
//           msg: e.toString(),
//           isLoading: false,
//           success: false,
//         ) as T,
//       );
//     }
//     return false;
//   }

//   Future<bool> headingToPickupBatch(dynamic batchId) async {
//     return updateCallback(
//       (token) => repository.headingToPickupBatch(
//         token: "$bearer $token",
//         id: batchId,
//         body: {},
//       ),
//     );
//   }

//   Future<bool> pickupBatchOrder(dynamic batchId) async {
//     return updateCallback(
//       (token) => repository.pickupBatchOrder(
//         token: "$bearer $token",
//         id: batchId,
//         body: {},
//       ),
//     );
//   }

//   Future<bool> cancelBatchOrder(dynamic batchId) async {
//     return updateCallback(
//       (token) => repository.cancelBatchOrder(
//         token: "$bearer $token",
//         id: batchId,
//         body: {},
//       ),
//     );
//   }

//   Future<bool> completeBatchOrder(dynamic batchId) async {
//     return updateCallback(
//       (token) => repository.completeBatchOrder(
//         token: "$bearer $token",
//         id: batchId,
//         body: {},
//       ),
//     );
//   }

//   Future<bool> startDelivery(int orderId) async {
//     return updateCallback(
//       (token) => repository.startDelivery(
//         token: "$bearer $token",
//         id: orderId,
//         body: {"note": "Driver starts delivering order $orderId"},
//       ),
//     );
//   }

//   Future<bool> completeOrder(int orderId) async {
//     return updateCallback(
//       (token) => repository.completeOrder(
//         token: "$bearer $token",
//         id: orderId,
//         body: {"note": "Order with id: $orderId completed"},
//       ),
//     );
//   }

//   Future<bool> failDelivery(int orderId, {String? note}) async {
//     return updateCallback(
//       (token) => repository.failDelivery(
//         token: "$bearer $token",
//         id: orderId,
//         body: {"note": note ?? 'Failed'},
//       ),
//     );
//   }

//   Future<bool> acceptBatchOrder(dynamic batchId) {
//     return updateCallback(
//       (token) => repository.acceptBatchOrder(
//         token: '$bearer $token',
//         body: {
//           'batch_id': batchId,
//         },
//       ),
//     );
//   }
// }
