import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/models/income_driver_model.dart';
import 'package:delivery_app/features/driver_income/driver_income_cubit.dart';
import 'package:delivery_app/features/driver_income/widgets/driver_income_item.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:skeletonizer/skeletonizer.dart';

class IncomeDayTab extends StatefulWidget {
  const IncomeDayTab({super.key});

  @override
  State<IncomeDayTab> createState() => _IncomeDayTabState();
}

class _IncomeDayTabState extends State<IncomeDayTab> {
  final cubit = GetIt.instance.get<DriverIncomeCubit>();
  final ScrollController scrollController = ScrollController();
  final RefreshController refreshController = RefreshController();
  String? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    cubit.resetState();
    cubit.getDriverIncome(simplePaidAt: selectedDate);
  }

  @override
  void dispose() {
    scrollController.dispose();
    refreshController.dispose();
    super.dispose();
  }

  String _getNextOrPreviousDate(int offsetDays) {
    final current = DateFormat('yyyy-MM-dd').parse(selectedDate!);
    final updated = current.add(Duration(days: offsetDays));
    return DateFormat('yyyy-MM-dd').format(updated);
  }

  bool get isToday =>
      selectedDate == DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final currentDate = DateFormat('yyyy-MM-dd').parse(selectedDate!);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2024),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateFormat('yyyy-MM-dd').format(picked);
        cubit.getDriverIncome(simplePaidAt: selectedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverIncomeCubit, DriverIncomeState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
        },
        builder: (context, state) {
          var data = state.model?.data ?? [];
          return TopLayout.loading(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          size: 38,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedDate = _getNextOrPreviousDate(-1);
                            cubit.getDriverIncome(simplePaidAt: selectedDate);
                          });
                        },
                      ),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("Doanh thu ngày: $selectedDate",
                              style: SharedTextTheme.bold16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, size: 38),
                        onPressed: isToday
                            ? null
                            : () {
                                setState(() {
                                  selectedDate = _getNextOrPreviousDate(1);
                                  cubit.getDriverIncome(
                                      simplePaidAt: selectedDate);
                                });
                              },
                        color: isToday ? Colors.grey : null,
                      ),
                    ],
                  ),
                ),
                Expanded(
                    child: SmartRefresher(
                  controller: refreshController,
                  scrollController: scrollController,
                  enablePullUp: false,
                  onRefresh: () {
                    cubit.getDriverIncome(simplePaidAt: selectedDate);
                    refreshController.refreshCompleted();
                  },
                  header: const MaterialClassicHeader(
                      backgroundColor: violet500, color: yellow500),
                  child: Skeletonizer(
                    enabled: state.isLoading,
                    enableSwitchAnimation: true,
                    child: ListView.builder(
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: state.isLoading ? 5 : data.length,
                        itemBuilder: (context, index) {
                          final listIncom = state.isLoading
                              ? const IncomeDriverData()
                              : data[index];
                          return DriverIncomeItem(
                            data: listIncom,
                            index: index,
                          );
                        }),
                  ),
                ))
              ],
            ),
          );
        });
  }
}
