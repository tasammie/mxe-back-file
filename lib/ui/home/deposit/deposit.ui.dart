import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit-bottomsheet.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/select-currency-bottomsheet.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/ui/home/deposit/account-sheet.ui.dart';

class FundAccountPage extends StatefulWidget {
  final bool isVerified;
  const FundAccountPage({Key? key, required this.isVerified}) : super(key: key);

  @override
  State<FundAccountPage> createState() => _FundAccountPageState();
}

class _FundAccountPageState extends State<FundAccountPage> {
  ValueNotifier<Currency> currency = ValueNotifier(Currency.ngn);
  ValueNotifier<FundType> fundType = ValueNotifier(FundType.bankTransfer);
  // ValueNotifier<FundType> fundType = ValueNotifier(FundType.cardPayment);

  bool newUser = true;
  bool verified = true;

  // Cache variables
  String? cachedAccountNumber;
  String? cachedAccountName;
  String? cachedBankName;
  bool isLoadingAccountDetails = false;

  @override
  void initState() {
    super.initState();
    setState(() {
      verified = widget.isVerified;
    });

    // Pre-fetch account details when page loads
    _preloadAccountDetails();
  }

  void _preloadAccountDetails() async {
    if (!verified) return; // Only preload if user is verified

    try {
      ResModel res = await getIt<UserApiService>().getUserDetails();
      if (res.success == true && res.data != null) {
        setState(() {
          cachedAccountNumber = res.data["virtualAccountNumber"];
          cachedAccountName = res.data["virtualAccountName"];
          cachedBankName = res.data["bankName"];
        });
      }
    } catch (e) {
      print("Failed to preload account details: $e");
    }
  }

  void _fetchAndShowAccountDetails(BuildContext context) async {
    // If we have cached data, use it immediately
    if (cachedAccountNumber != null &&
        cachedAccountName != null &&
        cachedBankName != null) {
      showAccountDetailBottomSheet(
        context,
        cachedAccountNumber!,
        cachedAccountName!,
        cachedBankName!,
        "Savings",
      );
      return;
    }

    // Otherwise, show loading and fetch
    setState(() {
      isLoadingAccountDetails = true;
    });

    try {
      ResModel res = await getIt<UserApiService>().getUserDetails();

      setState(() {
        isLoadingAccountDetails = false;
      });

      if (res.success == true && res.data != null) {
        String? accountNumber = res.data["virtualAccountNumber"];
        String? accountName = res.data["virtualAccountName"];
        String? bankName = res.data["bankName"];

        if (accountNumber != null && accountName != null && bankName != null) {
          // Cache for future use
          setState(() {
            cachedAccountNumber = accountNumber;
            cachedAccountName = accountName;
            cachedBankName = bankName;
          });

          showAccountDetailBottomSheet(
            context,
            accountNumber,
            accountName,
            bankName,
            "Savings",
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Some account details are missing")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  "Failed to fetch user details: ${res.message ?? 'Unknown error'}")),
        );
      }
    } catch (e) {
      setState(() {
        isLoadingAccountDetails = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching user details: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<DepositViewModel>(
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: AutoSizeText(
                  "Fund Account",
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp,
                      color: AppColors.bgContrast),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  32.sbH,
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        Input(
                          controller: model.amountController,
                          autofocus: false,
                          hintText: "Amount",
                          prefixWidget: GestureDetector(
                            // onTap: () => showSelectCurrencyBottomSheet(
                            //     context,
                            //     onTap: (v) => currency.value = v,
                            //     old: currency.value),
                            child: ValueListenableBuilder(
                              valueListenable: currency,
                              builder: (context, c, _) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  16.sbW,
                                  ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SvgPicture.asset(
                                        "ngn".svg,
                                        width: 16,
                                        height: 20,
                                        fit: BoxFit.fitWidth,
                                      )),
                                  5.sbW,
                                  Text(c.name.toUpperCase()),
                                  5.sbW,
                                  const Icon(Icons.keyboard_arrow_down_rounded),
                                ],
                              ),
                            ),
                          ),
                          readOnly: false,
                          onChanged: (v) => model.setAmount(v),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                        ),
                        16.sbH,
                        ValueListenableBuilder(
                          valueListenable: fundType,
                          builder: (context, type, _) => GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showFundTypeBottomSheet(context,
                                old: type, onTap: (v) => fundType.value = v),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 16.w),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: AppColors.moderateBlue, width: 2),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(type.title!),
                                  const Icon(Icons.keyboard_arrow_down_rounded),
                                ],
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  24.sbH,
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12)),
                    child: ValueListenableBuilder(
                      valueListenable: fundType,
                      builder: (context, type, _) {
                        num transactionFee = model.numAmount * 0.02;
                        num totalAmountToPay = model.numAmount + transactionFee;
                        num amountToReceive = model.numAmount;

                        return Column(
                          children: [
                            _transactionDetailRow(
                                "Transaction Fees (2%)", transactionFee),
                            _transactionDetailRow(
                                "Amount you will Pay", totalAmountToPay),
                            _transactionDetailRow(
                                "Amount you will Receive", amountToReceive),
                            _transactionDetailRow(
                                "Payment Method", type.title ?? "Not Selected"),
                          ],
                        );
                      },
                    ),
                  ),
                  36.sbH,
                  UiButton(
                    text: isLoadingAccountDetails ? "Loading..." : "Fund Now",
                    onPressed: isLoadingAccountDetails
                        ? null
                        : (model.hasAmount
                            ? verified
                                ? () {
                                    switch (fundType.value) {
                                      case FundType.deFi:
                                        newUser
                                            ? Navigator.pushNamed(
                                                context,
                                                Routes.fundWithCryptoPageRoute,
                                                arguments:
                                                    model.numAmount.toDouble(),
                                              )
                                            : null;
                                        break;
                                      case FundType.bankTransfer:
                                        // Directly fetch and show account details instead of showing modal
                                        _fetchAndShowAccountDetails(context);
                                        break;
                                      default:
                                        print("⚠️ No funding method selected.");
                                    }
                                  }
                                : () => Navigator.pushNamed(context,
                                    Routes.accountVerificationPageRoute)
                            : null),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _transactionDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: AppColors.textLight),
          ),
          Text(
            value is num ? formatPrice(value.toString()) : value.toString(),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
