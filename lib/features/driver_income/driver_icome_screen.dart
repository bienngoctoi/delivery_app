import 'package:delivery_app/features/driver_income/tabs/income_day_tab.dart';
import 'package:delivery_app/features/driver_income/tabs/income_week_tab.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/consts.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:flutter/material.dart';

class DriverIncomeScreen extends StatefulWidget {
  const DriverIncomeScreen({super.key});

  @override
  State<DriverIncomeScreen> createState() => _DriverIncomeScreenState();
}

class _DriverIncomeScreenState extends State<DriverIncomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: colorWhite,
        appBar: PrimaryAppBar(
          title: "Doanh thu",
          backgroundColor: indigo900,
          bottom: TabBar(
            tabAlignment: TabAlignment.fill,
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: yellow500,
            labelColor: violet900,
            indicator: BoxDecoration(
              color: yellow300,
              borderRadius: BorderRadius.circular(8),
            ),
            unselectedLabelColor: colorWhite,
            labelStyle: SharedTextTheme.bold12,
            tabs: const [
              Tab(text: "Theo ngày"),
              Tab(text: "Theo tuần"),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          controller: _tabController,
          children: const [
            IncomeDayTab(),
            IncomeWeekTab(),
          ],
        ));
  }
}
