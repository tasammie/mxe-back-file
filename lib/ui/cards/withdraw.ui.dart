import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/cards/card.vm.dart';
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

class VirtualCardWithdrawal extends StatefulWidget {
  const VirtualCardWithdrawal({Key? key}) : super(key: key);

  @override
  State<VirtualCardWithdrawal> createState() => _VirtualCardWithdrawalState();
}

class _VirtualCardWithdrawalState extends State<VirtualCardWithdrawal> {
  ValueNotifier<InsightsTimeLineEnum> timeline =
      ValueNotifier(InsightsTimeLineEnum.sevenDays);
  ValueNotifier<Currency?> currency = ValueNotifier(null);
  // ValueNotifier<FundType> fundType = ValueNotifier(FundType.cardPayment);

  @override
  void initState() {
    super.initState();
    getIt<CardViewModel>().getWalletBalances();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<CardViewModel>(
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: Column(
          children: [
            header("Withdraw from Virtual Account"),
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
                          controller: model.amountController,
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
                          onChanged: (v) => model.setAmount(v),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                        ),
                        if (model.cardAmount != 0) 8.sbH,
                        if (model.cardAmount != 0)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AutoSizeText(
                              formatPrice((model.cardAmount).toString()),
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w400,
                                fontSize: 16.sp,
                                color: AppColors.textLight,
                              ),
                            ),
                          ),
                        16.sbH,
                        ValueListenableBuilder(
                          valueListenable: currency,
                          builder: (context, type, _) => GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showSelectCurrencyBottomSheet(
                              context,
                              title: "Funding Source",
                              old: type,
                              walletBalances: model.walletBalances.value,
                              onTap: (selectedCurrency) {
                                currency.value = selectedCurrency;
                                model.setFundingSource(selectedCurrency);
                              },
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 14.h, horizontal: 16.w),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.moderateBlue,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    type?.name.toUpperCase() ??
                                        "Withdraw to NGN Wallet",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16.sp,
                                      color: AppColors.bgContrast,
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                      
                      ],
                    ),
                  ),
                  56.sbH,

                  // Debounced and animated button
                  ValueListenableBuilder<bool>(
                    valueListenable: model.isTransactionLoading,
                    builder: (context, loading, _) {
                      return UiButton(
                        text: loading ? "Processing..." : "Withdraw Now",
                        // isLoading: loading,
                        onPressed: (model.cardAmount > 0 && !loading)
                            ? () async {
                                final cardBalance = appCache
                                        .cardModel?.value.availableBalance ??
                                    0;
                                // debugPrint(
                                //     "✅ Available card balance: ₦$cardBalance");

                                if (model.cardAmount > cardBalance) {
                                  showCustomToast(
                                      "Insufficient card balance. Available: ₦${cardBalance.toStringAsFixed(2)}");
                                  return;
                                }

                                showNewTransferPinBottomSheet(context,
                                    onCompleted: (pin) async {
                                  debugPrint("🔐 User entered PIN: $pin");
                                  final res = await model.withdrawFromCard(
                                    amount: model.cardAmount,
                                    pin: pin,
                                    reason: "Withdrawal to wallet",
                                  );

                                  if (res.isSuccess) {
                                    final withdrawnAmount = model.cardAmount;
                                    model.amountController.clear();
                                    model.setAmount("0");

                                    Navigator.pushNamed(
                                      context,
                                      Routes.transactionSuccessPageRoute,
                                      arguments: SuccessData(
                                        amount: withdrawnAmount.toString(),
                                        title: "Withdrawal Successful",
                                        transType: "Card to Wallet",
                                        subTitle:
                                            "₦$withdrawnAmount has been moved to your wallet",
                                      ),
                                    );
                                  } else {
                                    showCustomToast(
                                        res.message ?? "Withdrawal failed.");
                                  }
                                });
                              }
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
