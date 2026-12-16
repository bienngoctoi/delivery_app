import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_route.dart';
import 'package:delivery_app/features/driver_order/driver_order_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/mixin/load_more_mixin.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'widget/driver_batch_order_item.dart';

class DriverOrderScreen extends StatefulWidget {
  const DriverOrderScreen({super.key});

  @override
  State<DriverOrderScreen> createState() => _DriverOrderScreenState();
}

class _DriverOrderScreenState extends State<DriverOrderScreen>
    with
        LoadMoreMixin<DetailBatchModel, DriverOrderScreen>,
        SingleTickerProviderStateMixin {
  final DriverOrderCubit cubit = GetIt.instance.get<DriverOrderCubit>();
  final _socket = GetIt.I<SocketService>();
  late final TabController _tabController;
  static const tabStatuses = ['proces', 'success', 'cancel'];
  String selectedStatus = tabStatuses.first;

  @override
  void initState() {
    cubit.resetState();
    super.initState();
    _socket.connectionState.addListener(_refreshAfterReconnect);
    _tabController = TabController(length: tabStatuses.length, vsync: this);
    _tabController.addListener(() {
      final status = tabStatuses[_tabController.index];
      if (status == selectedStatus) return;
      selectedStatus = status;
      resetPagination();
    });
  }

  @override
  void dispose() {
    _socket.connectionState.removeListener(_refreshAfterReconnect);
    _tabController.dispose();
    super.dispose();
  }

  void _refreshAfterReconnect() {
    if (mounted && _socket.isConnected) refreshCurrentData();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UpdateBatchOrderCubit, UpdateBatchOrderState>(
          listener: (context, state) {
            if ((state is UpdateBatchState || state is UpdateOrderState) &&
                state.isSuccess) {
              refreshCurrentData();
            }
          },
        ),
        BlocListener<DriverOrderCubit, DriverOrderState>(
          bloc: cubit,
          listener: (context, state) {
            if (!state.isLoading && state.code == 401) {
              showSessionExpiredDialog(context);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: violet100,
        appBar: PrimaryAppBar(
          leadingColor: black,
          backgroundColor: violet100,
          title: "Đơn hàng của tôi",
          titleStyle: SharedTextTheme.superBold16.apply(color: black),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Material(
              color: violet100,
              child: TabBar(
                tabAlignment: TabAlignment.center,
                controller: _tabController,
                isScrollable: true,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorColor: yellow500,
                labelColor: yellow500,
                unselectedLabelColor: black,
                labelStyle: SharedTextTheme.bold14,
                tabs: const [
                  Tab(text: "Đang thực hiện"),
                  Tab(text: "Thành công"),
                  Tab(text: "Đã hủy"),
                ],
              ),
            ),
          ),
        ),
        body: buildRefreshListView(
          builder: (context, data) {
            return ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16,
              ),
              itemCount: data.length,
              itemBuilder: (context, index) {
                return DriverBatchOrderItem(
                  index: index,
                  order: data[index],
                  onTap: (order) {
                    context.pushNamed(
                      DetailBatchRoute.routeName,
                      extra: order,
                    );
                    // context.goNamed(
                    //   DetailBatchRoute.routeName,
                    //   extra: order,
                    // );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Future<PagingResponseData<DetailBatchModel>?> fetchData(
    int page,
    int perPage,
  ) {
    return cubit.getDriverOrder(
      page: page,
      perPage: perPage,
      status: selectedStatus,
    );
  }
}
