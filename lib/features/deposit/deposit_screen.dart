import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/features/deposit/deposit_cubit.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final cubit = GetIt.instance.get<DepositCubit>();
  final formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  final List<int> suggestedAmounts = [
    50000,
    100000,
    200000,
    500000,
    1000000,
    2000000
  ];
  int? selectedAmount;

  @override
  void initState() {
    super.initState();
    cubit.resetState();
    amountController.addListener(() {
      final input = int.tryParse(amountController.text.replaceAll(',', ''));
      if (input != selectedAmount) {
        setState(() {
          selectedAmount = null;
        });
      }
    });
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DepositCubit, DepositState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
        }
        if (state.code == 200 && state.success == true) {
          context.goNamed(DepositQrcodeRoute.routeName,
              extra: state.qrModel?.data);
        }
        if (state.success == false && state.code != 200) {
          AwesomeDialog(
                  context: context,
                  dialogType: DialogType.error,
                  animType: AnimType.rightSlide,
                  title: state.msg ?? "Có lỗi xảy ra! Vui lòng thử lại",
                  btnCancelOnPress: () {},
                  btnCancelText: "Thoát")
              .show();
          cubit.resetState();
          return;
        }
      },
      child: Scaffold(
        backgroundColor: violet100,
        appBar: const PrimaryAppBar(
          title: "Nạp tiền vào ví",
          backgroundColor: indigo900,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextFormField(
                  enableToggleClearButton: true,
                  isRequiredField: true,
                  labelText: "Số tiền",
                  controller: amountController,
                  textInputAction: TextInputAction.done,
                  suffixIcon: Text(
                    "đ",
                    style: SharedTextTheme.bold14.copyWith(color: black),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Vui lòng nhập số tiền";
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      selectedAmount =
                          value.isEmpty ? null : int.tryParse(value);
                    });
                  },
                ),
                SizedBox(height: 12.h),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: suggestedAmounts.length,
                  itemBuilder: (context, index) {
                    final amount = suggestedAmounts[index];
                    final isSelected = selectedAmount == amount;
                    return GestureDetector(
                      onTap: () {
                        amountController.text = amount.toString();
                        setState(() {
                          selectedAmount = amount;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? yellow500 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: grey400),
                        ),
                        child: Text(
                          amount.toCurrencyFormat(suffix: '', error: ''),
                          style: SharedTextTheme.bold14.copyWith(
                            color: isSelected ? colorWhite : black1,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20.h),
                Text(
                  "Ghi chú",
                  style: SharedTextTheme.bold14.copyWith(color: black1),
                ),
                SizedBox(height: 2.h),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextFormField(
                    controller: noteController,
                    minLines: 5,
                    maxLength: 500,
                    maxLines: null,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Vui lòng nhập nội dung nạp tiền";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: "Nhập nội dung ghi chú nạp tiền",
                      hintStyle:
                          SharedTextTheme.regular12.copyWith(color: black2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: const BorderSide(color: red500),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          color: colorWhite,
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 26),
          child: AppButton.primaryButton(
            "Tạo mã nạp tiền",
            buttonSize: const Size(double.infinity, 48),
            borderRadius: 16,
            backgroundColor: yellow500,
            onPressed: () {
              if (formKey.currentState!.validate()) {
                log("amount: ${amountController.text}");
                cubit.generateQr(
                    amount: int.parse(amountController.text),
                    description: noteController.text);
              }
            },
          ),
        ),
      ),
    );
  }
}
