import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/cards/card.vm.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/select-currency-bottomsheet.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-pin/bills-pin.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

class VirtualCardTopup extends StatefulWidget {
  const VirtualCardTopup({super.key});

  @override
  State<VirtualCardTopup> createState() => _VirtualCardTopupState();
}

class _VirtualCardTopupState extends State<VirtualCardTopup> {
  ValueNotifier<Currency?> selectedCurrency = ValueNotifier(null);
  // ValueNotifier<FundType> fundType = ValueNotifier(FundType.cardPayment);

  @override
  Widget build(BuildContext context) {
    // ✅ Wrap FinanceViewModel to access wallet balance
    return BaseView<FinanceViewModel>(
      onModelReady: (financeVM) => financeVM.init(),
      builder: (context, financeVM, _) {
        return BaseView<CardViewModel>(
          onModelReady: (cardVM) => cardVM.getWalletBalances(),
          builder: (context, cardVM, _) => Scaffold(
            backgroundColor: AppColors.bgColor,
            appBar: customAppBar("", bgColor: AppColors.bgColor),
            body: Column(
              children: [
                header("Fund Virtual Account"),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      32.sbH,
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Input(
                              controller: cardVM.amountController,
                              autofocus: false,
                              hintText: "Amount",
                              prefixWidget: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  16.sbW,
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: SvgPicture.asset(
                                      "ngn".svg,
                                      width: 40,
                                      height: 20,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  5.sbW,
                                  const Text("NGN"),
                                  5.sbW,
                                  const Icon(Icons.keyboard_arrow_down_rounded),
                                ],
                              ),
                              readOnly: false,
                              onChanged: (v) => cardVM.setAmount(v),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            if (cardVM.cardAmount != 0) 8.sbH,
                            if (cardVM.cardAmount != 0)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  formatPrice((cardVM.cardAmount).toString()),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16.sp,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ),
                            16.sbH,
                            ValueListenableBuilder<Currency?>(
                              valueListenable: selectedCurrency,
                              builder: (context, type, _) => GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  await cardVM.getWalletBalances();
                                  showSelectCurrencyBottomSheet(
                                    context,
                                    title: "Funding Source",
                                    old: selectedCurrency.value,
                                    walletBalances: cardVM.walletBalances.value,
                                    onTap: (selected) {
                                      selectedCurrency.value = selected;
                                      cardVM.setFundingSource(selected);
                                      cardVM.notifyListeners();
                                    },
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 14.h, horizontal: 16.w),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.moderateBlue,
                                        width: 2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            child: SvgPicture.asset(
                                              type?.icon ?? "ngn".svg,
                                              width: 40,
                                              height: 20,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          8.sbW,
                                          Text(
                                            type?.name.toUpperCase() ??
                                                "Funding Source",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16.sp,
                                              color: AppColors.bgContrast,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Icon(
                                          Icons.keyboard_arrow_down_rounded),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      56.sbH,

                      /// ✅ Fund Button with FinanceVM Balance Check

                      UiButton(
                        text: "Fund Now",
                        onPressed: (cardVM.cardAmount > 0 &&
                                selectedCurrency.value != null)
                            ? () async {
                                final availableBalance =
                                    financeVM.getAvailableBalance();

                                // ✅ Step 1: Balance Validation
                                if (cardVM.cardAmount > availableBalance) {
                                  showCustomToast(
                                    "Insufficient funds. Available: ₦${availableBalance.toStringAsFixed(2)}",
                                  );
                                  return;
                                }

                                // 🔐 Step 2: Ask for PIN
                                showNewTransferPinBottomSheet(context,
                                    onCompleted: (pin) async {
                                  final res = await cardVM.topUpCard(
                                      amount: cardVM.cardAmount, pin: pin);

                                  if (res.isSuccess) {
                                    // ✅ Step 3: Navigate to Success Screen
                                    Navigator.pushNamed(
                                      context,
                                      Routes.transactionSuccessPageRoute,
                                      arguments: SuccessData(
                                        amount: cardVM.cardAmount.toString(),
                                        title:
                                            "Your Virtual Card Top-up was Successful",
                                        transType: "Virtual Card Top-up",
                                        subTitle:
                                            "You have successfully funded your virtual card with ₦${cardVM.cardAmount}",
                                      ),
                                    );
                                  } else {
                                    // ❌ Handle error
                                    showCustomToast(
                                        res.message ?? "Top-up failed.");
                                  }
                                });
                              }
                            : null,
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
