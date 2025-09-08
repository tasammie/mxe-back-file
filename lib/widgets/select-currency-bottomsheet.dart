import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class SelectCurrencyBottomSheet extends StatefulWidget {
  final Function(Currency)? onTap;
  final Currency? old;
  final String? title;
  final Map<Currency, double> walletBalances;

  const SelectCurrencyBottomSheet({
    Key? key,
    this.onTap,
    this.old,
    this.title,
    required this.walletBalances,
  }) : super(key: key);

  @override
  State<SelectCurrencyBottomSheet> createState() =>
      _SelectCurrencyBottomSheetState();
}

class _SelectCurrencyBottomSheetState extends State<SelectCurrencyBottomSheet> {
  late ValueNotifier<Currency> currencyNotifier;
  final financeVM = getIt<FinanceViewModel>();

  @override
  void initState() {
    super.initState();
    currencyNotifier = ValueNotifier(widget.old ?? Currency.ngn);
    financeVM.getWalletBalance(); // ✅ Ensure balance is fetched
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      child: Container(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              8.0.sbH,
              Align(
                alignment: Alignment.centerLeft,
                child: AutoSizeText(
                  widget.title ?? "Funding Source",
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.bgContrast,
                    fontWeight: FontWeight.w700,
                    fontSize: 24.sp,
                  ),
                ),
              ),
              24.0.sbH,

              /// ✅ NGN Wallet Option - Pull balance from financeVM
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  currencyNotifier.value = Currency.ngn;
                  widget.onTap?.call(Currency.ngn);
                  Navigator.pop(context);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset('ngn'.svg),
                        16.sbW,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "NGN Wallet",
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.bgContrast,
                                fontWeight: FontWeight.w400,
                                fontSize: 16.sp,
                              ),
                            ),
                            4.sbH,
                            ValueListenableBuilder<double>(
                              valueListenable: financeVM.walletBalanceNGN,
                              builder: (context, balance, _) => Text(
                                "Available Balance - ₦${balance.toStringAsFixed(2)}",
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppColors.textLight,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ValueListenableBuilder(
                      valueListenable: currencyNotifier,
                      builder: (context, currency_, _) =>
                          currency_ == Currency.ngn
                              ? SvgPicture.asset('radio-a'.svg)
                              : SvgPicture.asset('radio'.svg),
                    ),
                  ],
                ),
              ),
              32.sbH,
            ],
          ),
        ),
      ),
    );
  }
}

/// **Show Bottom Sheet with Dynamic Balances**
showSelectCurrencyBottomSheet(
  BuildContext context, {
  required Function(Currency) onTap,
  required Map<Currency, double> walletBalances,
  Currency? old,
  String? title,
}) {
  showModalBottomSheet(
    enableDrag: true,
    isDismissible: true,
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return SelectCurrencyBottomSheet(
        onTap: onTap,
        old: old,
        title: title,
        walletBalances: walletBalances,
      );
    },
  );
}

extension CurrencyExtension on Currency {
  String get name {
    switch (this) {
      case Currency.ngn:
        return "NGN";
      case Currency.usd:
        return "USD";
    }
  }

  String get icon {
    switch (this) {
      case Currency.ngn:
        return 'ngn'.svg;
      case Currency.usd:
        return 'usd'.svg;
    }
  }
}

enum Currency { usd, ngn }
