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

class IncomeWeekTab extends StatefulWidget {
  const IncomeWeekTab({super.key});

  @override
  State<IncomeWeekTab> createState() => _IncomeWeekTabState();
}

class _IncomeWeekTabState extends State<IncomeWeekTab> {
  final cubit = GetIt.instance.get<DriverIncomeCubit>();
  final ScrollController scrollController = ScrollController();
  final RefreshController refreshController = RefreshController();
  late DateTimeRange selectedWeek;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    selectedWeek = _getWeekRange(now);
    _fetchWeekData();
  }

  @override
  void dispose() {
    scrollController.dispose();
    refreshController.dispose();
    super.dispose();
  }

  void _fetchWeekData() {
    final from = DateFormat('yyyy-MM-dd').format(selectedWeek.start);
    final to = DateFormat('yyyy-MM-dd').format(selectedWeek.end);
    cubit.resetState();
    cubit.getDriverIncome(paidAtBetween: "$from,$to");
  }

  DateTimeRange _getWeekRange(DateTime date) {
    final weekday = date.weekday;
    final monday = date.subtract(Duration(days: weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return DateTimeRange(start: monday, end: sunday);
  }

  void _changeWeek(int offset) {
    final newStart = selectedWeek.start.add(Duration(days: 7 * offset));
    setState(() {
      selectedWeek = _getWeekRange(newStart);
      _fetchWeekData();
    });
  }

  // ignore: unused_element
  Future<void> _pickWeek() async {
    final now = DateTime.now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: now,
      initialDateRange: selectedWeek,
    );

    if (picked != null) {
      setState(() {
        selectedWeek = _getWeekRange(picked.start);
        _fetchWeekData();
      });
    }
  }

  bool get isCurrentWeek {
    final now = DateTime.now();
    final currentWeek = _getWeekRange(now);
    return selectedWeek.start == currentWeek.start &&
        selectedWeek.end == currentWeek.end;
  }

  String get formattedRange {
    final formatter = DateFormat('dd/MM/yyyy');
    return 'Từ ${formatter.format(selectedWeek.start)} đến ${formatter.format(selectedWeek.end)}';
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
                      icon: const Icon(Icons.chevron_left, size: 38),
                      onPressed: () => _changeWeek(-1),
                    ),
                    GestureDetector(
                      // onTap: _pickWeek,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text("Doanh thu tuần\n$formattedRange",
                            textAlign: TextAlign.center,
                            style: SharedTextTheme.bold14),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 38),
                      onPressed: isCurrentWeek ? null : () => _changeWeek(1),
                      color: isCurrentWeek ? Colors.grey : null,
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
                    _fetchWeekData();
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
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
