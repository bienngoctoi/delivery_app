import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/formatter.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/balance_wallet_model_response.dart';
import 'package:delivery_app/data/models/driver_transaction_model_response.dart';
import 'package:delivery_app/features/deposit/deposit_route.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_cubit.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/shared_component.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class DriverWalletScreen extends StatefulWidget {
  const DriverWalletScreen({super.key});

  @override
  State<DriverWalletScreen> createState() => _DriverWalletScreenState();
}

class _DriverWalletScreenState extends State<DriverWalletScreen> {
  final walletCubit = GetIt.instance.get<DriverWalletCubit>();
  final RefreshController refreshController = RefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    walletCubit.resetState();
    walletCubit.getBalanceWallet();
    walletCubit.initTransaction();
    walletCubit.initializePusher();
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverWalletCubit, DriverWalletState>(
      bloc: walletCubit,
      listener: (context, state) {
        if (state.code == 401 || state.code == 500) {
          showSessionExpiredDialog(context);
        }
      },
      builder: (context, state) {
        var balanceWallet = state.model?.data ?? [];
        var transactions =
            state.transactionModel?.data?.transactions?.data ?? [];

        var depositWallet = balanceWallet
            .where((item) => item.type == "deposit")
            .firstOrNull; //quý tài xế
        var earningWallet = balanceWallet
            .where((item) => item.type == "earning")
            .firstOrNull; //ký quỹ

        return TopLayout.loading(
          showLoading: state.isLoading || state.transactionLoading,
          child: Scaffold(
            backgroundColor: violet100,
            appBar: AppBar(
              backgroundColor: indigo900,
            ),
            body: Column(
              children: [
                balanceWidget(depositWallet, earningWallet),
                optionWidget(depositWallet, earningWallet),
                SizedBox(height: 16.h),
                Expanded(child: transactionWidget(transactions)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget balanceWidget(
      BalanceWalletModel? depositWallet, BalanceWalletModel? earningWallet) {
    return Container(
      padding: EdgeInsets.zero,
      width: double.infinity,
      decoration: const BoxDecoration(
          color: indigo900, borderRadius: BorderRadius.zero),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Ví tài xế",
            style: SharedTextTheme.bold16.copyWith(color: colorWhite),
          ),
          Text(
            (earningWallet?.balance ?? 0).toCurrencyFormat(),
            style: SharedTextTheme.superBold20.copyWith(color: colorWhite),
          ),
          Text(
            "Tài khoản ký quỹ: ${(depositWallet?.balance ?? 0).toCurrencyFormat()}",
            style: SharedTextTheme.bold14.copyWith(color: colorWhite),
          ),
          SizedBox(height: 4.h)
        ],
      ),
    );
  }

  Widget optionWidget(
      BalanceWalletModel? depositWallet, BalanceWalletModel? earningWallet) {
    return Container(
      color: indigo900,
      padding: EdgeInsets.all(8.sp),
      child: Container(
        padding: EdgeInsets.all(8.sp),
        margin: EdgeInsets.symmetric(horizontal: 8.sp),
        decoration: BoxDecoration(
            color: colorWhite, borderRadius: BorderRadius.circular(4)),
        child: Row(
          children: [
            Expanded(
              child: actionWidget(
                title: "Nạp tiền",
                onTap: () {
                  context.goNamed(DepositRoute.routeName);
                },
                icon: SharedIcons.iconDeposit,
              ),
            ),
            Expanded(
              child: actionWidget(
                title: "Rút tiền",
                onTap: () {},
                icon: SharedIcons.iconWithdraw,
              ),
            ),
            Expanded(
              child: actionWidget(
                title: "Ký quỹ",
                onTap: () async {
                  await context.pushNamed(
                    TransferDepositRoute.routeName,
                    extra: {
                      'depositWallet': depositWallet?.balance ?? 0,
                      'earningWallet': earningWallet?.balance ?? 0,
                    },
                  );
                  walletCubit.getBalanceWallet();
                  walletCubit.initTransaction();
                },
                icon: SharedIcons.iconWallet,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionWidget(
      {required String title,
      required Function() onTap,
      required String icon}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Column(
        children: [
          SvgPicture.asset(icon, width: 24.w, height: 24.h),
          Text(title, style: SharedTextTheme.bold12.copyWith(color: black)),
        ],
      ),
    );
  }

  Widget transactionWidget(List<TransactionData> transactionsData) {
    return SmartRefresher(
      controller: refreshController,
      scrollController: scrollController,
      header: const MaterialClassicHeader(
          backgroundColor: violet500, color: yellow500),
      footer: SharedComponents().footerCustom(),
      onRefresh: () {
        walletCubit.getBalanceWallet();
        walletCubit.initTransaction();
        refreshController.refreshCompleted();
      },
      onLoading: () async {
        if (walletCubit.currentPage < walletCubit.totalPage) {
          await walletCubit.loadMoreTransaction();
        }
        if (walletCubit.currentPage >= walletCubit.totalPage) {
          refreshController.loadNoData();
        } else {
          refreshController.loadComplete();
        }
      },
      child: ListView.builder(
          shrinkWrap: true,
          hitTestBehavior: HitTestBehavior.translucent,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: transactionsData.length,
          itemBuilder: (context, index) {
            return TransactionListView(
              transactionData: transactionsData[index],
              index: index,
            );
          }),
    );
  }
}

class TransactionListView extends StatelessWidget {
  const TransactionListView(
      {super.key, required this.transactionData, required this.index});
  final TransactionData transactionData;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
          color: colorWhite,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ]),
      child: Row(
        children: [
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mapTransactionType(transactionData.type),
                style: SharedTextTheme.bold14.copyWith(color: black),
              ),
              SizedBox(height: 2.h),
              Text(
                (transactionData.createdAt ?? "-").toDeviceDateTimeFormat(),
                style: SharedTextTheme.medium12.copyWith(color: grey500),
              )
            ],
          )),
          SizedBox(width: 8.w),
          Text(
            (transactionData.amount ?? 0).toCurrencyFormat(),
            style: SharedTextTheme.bold14.copyWith(color: black),
          ),
        ],
      ),
    );
  }

  String mapTransactionType(String? type) {
    switch (type) {
      case 'receive_order_income':
        return 'Nhận thu nhập đơn hàng';
      case 'withdraw':
        return 'Rút tiền';
      case 'topup':
        return 'Nạp tiền';
      case 'transfer_to_deposit':
        return 'Ký quỹ';
      default:
        return '-';
    }
  }
}
