import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/pusher_service.dart';
import 'package:delivery_app/data/models/balance_wallet_model_response.dart';
import 'package:delivery_app/data/models/driver_transaction_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverWalletCubit extends BaseCubit<DriverWalletState> {
  DriverWalletCubit(this.repository) : super(const DriverWalletState());

  final Repository repository;
  final PusherService pusherService = GetIt.instance.get<PusherService>();
  int currentPage = 1;
  int totalPage = 1;

  List<dynamic> _transactions = [];
  List<dynamic> get transactions => _transactions;

  void resetState() {
    emit(const DriverWalletState());
    currentPage = 1;
    totalPage = 1;
    _transactions = [];
  }

  Future<void> initializePusher() async {
    try {
      // await pusherService.initialize();
      // await pusherService.connect();

      // pusherService.setTransactionUpdateCallback(_handleTransactionUpdate);

      await _subscribeToTransactionUpdates();
    } catch (e) {
      print('Error initializing Pusher: $e');
    }
  }

  Future<void> _subscribeToTransactionUpdates() async {
    try {
      const String transactionId = "general";
      await pusherService.subscribeToTransaction(transactionId);
    } catch (e) {
      print('Error subscribing to transaction updates: $e');
    }
  }

  void _handleTransactionUpdate(Map<String, dynamic> transactionData) {
    getBalanceWallet();
    initTransaction();
  }

  Future<void> getBalanceWallet() async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.getBalanceWallet(token: "$bearer $token");
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            model: response,
            success: true));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: false));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }

  Future<void> initTransaction() async {
    currentPage = 1;
    await fetchTransaction(page: currentPage, isInitialLoad: true);
  }

  Future<void> loadMoreTransaction() async {
    if (currentPage < totalPage) {
      currentPage++;
      await fetchTransaction(page: currentPage, isInitialLoad: false);
    }
  }

  Future<void> fetchTransaction(
      {required int page, required bool isInitialLoad}) async {
    try {
      emit(state.copyWith(transactionLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      final response = await repository
          .getDriverTransactions(token: "$bearer $token", body: {
        "page": page,
        "per_page": 15,
      });
      if (response.code == 200) {
        totalPage = response.data?.transactions?.lastPage ?? 1;
        final newTransactions = response.data?.transactions?.data ?? [];
        if (isInitialLoad) {
          _transactions = newTransactions;
        } else {
          _transactions = [..._transactions, ...newTransactions];
        }

        emit(state.copyWith(
            transactionLoading: false,
            code: response.code,
            transactionModel: response,
            transactionSuccess: true));
        return;
      }

      emit(state.copyWith(
          transactionLoading: false,
          code: response.code,
          msg: response.message,
          transactionSuccess: false));
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(),
          transactionLoading: false,
          transactionSuccess: false));
    }
  }

  @override
  Future<void> close() async {
    await pusherService.unsubscribeFromTransaction();
    await pusherService.disconnect();
    return super.close();
  }
}

class DriverWalletState extends BaseState {
  const DriverWalletState(
      {bool isLoading = false,
      String? msg,
      int? code,
      bool? success,
      this.model,
      this.transactionLoading = false,
      this.transactionSuccess,
      this.transactionModel})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  final BalanceWalletModelResponse? model;
  final bool transactionLoading;
  final bool? transactionSuccess;
  final DriverTransactionModelResponse? transactionModel;

  @override
  DriverWalletState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      BalanceWalletModelResponse? model,
      bool? transactionLoading,
      bool? transactionSuccess,
      DriverTransactionModelResponse? transactionModel}) {
    return DriverWalletState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
      model: model ?? this.model,
      transactionLoading: transactionLoading ?? this.transactionLoading,
      transactionSuccess: transactionSuccess ?? this.transactionSuccess,
      transactionModel: transactionModel ?? this.transactionModel,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        msg,
        code,
        success,
        model,
        transactionLoading,
        transactionSuccess,
        transactionModel
      ];
}
