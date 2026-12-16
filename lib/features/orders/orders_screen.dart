import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_route.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/features/driver_order/widget/driver_batch_order_item.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/shared_component.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:delivery_app/shared/mixin/load_more_mixin.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.onChangeTab});
  final ValueChanged<int> onChangeTab;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with LoadMoreMixin<DetailBatchModel, OrdersScreen> {
  final OrdersCubit cubit = GetIt.instance.get<OrdersCubit>();
  final _socket = GetIt.I<SocketService>();

  @override
  void initState() {
    cubit.resetState();
    super.initState();
    _socket.connectionState.addListener(_refreshAfterReconnect);
  }

  void _refreshAfterReconnect() {
    if (mounted && _socket.isConnected) refreshCurrentData();
  }

  @override
  void dispose() {
    _socket.connectionState.removeListener(_refreshAfterReconnect);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateBatchOrderCubit, UpdateBatchOrderState>(
      listener: (context, state) {
        if (state is UpdateBatchState && state.isSuccess) {
          refreshCurrentData();
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.rightSlide,
            title: 'Cập nhật đơn thành công',
            btnOkOnPress: () {
              if (!context.mounted) return;
              widget.onChangeTab(2);
              context.goNamed(DriverOrderRoute.routeName);
            },
          ).show();
        }
      },
      child: TopLayout.loading(
        child: Scaffold(
          backgroundColor: violet100,
          appBar: AppBar(
            backgroundColor: violet100,
            title:
                Text("Danh sách đơn hàng", style: SharedTextTheme.superBold16),
            centerTitle: true,
          ),
          body: buildRefreshListView(
            builder: (context, listOrder) {
              if (listOrder.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SharedComponents().emptyOrder(),
                );
              }
              return ListView.builder(
                  hitTestBehavior: HitTestBehavior.translucent,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16,
                  ),
                  itemCount: listOrder.length,
                  itemBuilder: (context, index) {
                    return DriverBatchOrderItem(
                      index: index,
                      order: listOrder[index],
                      onTap: (order) {
                        context.pushNamed(
                          DetailBatchRoute.routeName,
                          extra: order,
                        );
                      },
                    );
                  });
            },
          ),
        ),
      ),
    );
  }

  @override
  Future<PagingResponseData<DetailBatchModel>?> fetchData(
      int page, int perPage) {
    return cubit.getOrders(
      page: page,
      perPage: perPage,
    );
  }
}
