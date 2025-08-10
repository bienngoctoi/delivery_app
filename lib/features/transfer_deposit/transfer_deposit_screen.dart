import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class TransferDepositScreen extends StatefulWidget {
  const TransferDepositScreen(
      {super.key, required this.depositWallet, required this.earningWallet});
  final int depositWallet;
  final int earningWallet;

  @override
  State<TransferDepositScreen> createState() => _TransferDepositScreenState();
}

class _TransferDepositScreenState extends State<TransferDepositScreen> {
  final formKey = GlobalKey<FormState>();
  final cubit = GetIt.instance.get<TransferDepositCubit>();
  final TextEditingController amountController = TextEditingController();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransferDepositCubit, TransferDepositState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) {
          showLoadingDialog(context, null, null);
        }
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
          if (state.code == 200 && state.success == true) {
            AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.rightSlide,
                    title: state.msg ?? "Thành công",
                    btnOkOnPress: () {
                      context.pop();
                    },
                    btnOkText: "Quay lại")
                .show();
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
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: violet100,
          appBar: const PrimaryAppBar(
            title: "Ký quỹ tài xế",
            backgroundColor: indigo900,
          ),
          body: SingleChildScrollView(
            child: Form(
                key: formKey,
                child: Column(
                  children: [
                    Container(
                      color: indigo900,
                      child: Container(
                        padding: EdgeInsets.all(16.w),
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.w),
                        decoration: BoxDecoration(
                            color: violet50,
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(children: [
                          Row(
                            children: [
                              Text("Ví tài xế: ",
                                  style: SharedTextTheme.semibold14
                                      .copyWith(color: grey700)),
                              Expanded(
                                child: Text(
                                  widget.earningWallet.toCurrencyFormat(),
                                  style: SharedTextTheme.bold14
                                      .copyWith(color: black),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Text("Tài khoản ký quỹ: ",
                                  style: SharedTextTheme.semibold14
                                      .copyWith(color: grey700)),
                              Expanded(
                                child: Text(
                                  widget.depositWallet.toCurrencyFormat(),
                                  style: SharedTextTheme.bold14
                                      .copyWith(color: black),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          )
                        ]),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          AppTextFormField(
                            enableToggleClearButton: true,
                            isRequiredField: true,
                            labelText: "Số tiền",
                            controller: amountController,
                            textInputAction: TextInputAction.done,
                            suffixIcon: Text(
                              "đ",
                              style:
                                  SharedTextTheme.bold14.copyWith(color: black),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Vui lòng nhập số tiền";
                              }

                              final enteredAmount =
                                  int.tryParse(value.replaceAll(',', ''));

                              if (enteredAmount == null || enteredAmount <= 0) {
                                return "Số tiền không hợp lệ";
                              }

                              if (enteredAmount >
                                  (widget.earningWallet - 50000)) {
                                return "Số dư ví phải giữ lại tối thiểu 50,000đ";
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
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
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
                                    color:
                                        isSelected ? yellow500 : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: grey400),
                                  ),
                                  child: Text(
                                    amount.toCurrencyFormat(),
                                    style: SharedTextTheme.bold14.copyWith(
                                      color: isSelected ? colorWhite : black1,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    )
                  ],
                )),
          ),
          bottomNavigationBar: Container(
            color: colorWhite,
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 26),
            child: AppButton.primaryButton(
              "Xác nhận",
              buttonSize: const Size(double.infinity, 48),
              borderRadius: 16,
              backgroundColor: yellow500,
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  log("amount: ${amountController.text}");
                  cubit.transferToDeposit(
                      amount: int.parse(amountController.text));
                }
              },
            ),
          ),
        );
      },
    );
  }
}
