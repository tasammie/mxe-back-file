import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/model/banks-response.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/send/select-transfer-currency.dart';
import 'package:mxe_mobile/ui/home/send/send-bottomsheet.dart';
import 'package:mxe_mobile/ui/home/send/send.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/input.dart';

class SendFundsPage extends StatefulWidget {
   final bool isVerified;
  const SendFundsPage({Key? key, required this.isVerified}) : super(key: key);

  @override
  State<SendFundsPage> createState() => _SendFundsPageState();
}

class _SendFundsPageState extends State<SendFundsPage> {
  ValueNotifier<InsightsTimeLineEnum> timeline =
      ValueNotifier(InsightsTimeLineEnum.sevenDays);

  ValueNotifier<SendFundType> fundType = ValueNotifier(SendFundType.mxeTag);
  ValueNotifier<List<BankModel>> banksList = ValueNotifier([]);

  bool newUser = true;
  bool verified = true;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      verified = widget.isVerified;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<SendFundsViewModel>(
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: AutoSizeText(
                    "Send Money",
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
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  showSelectTransferCurrencyBottomSheet(context,
                                      onTap: (v) => model.currency.value = v,
                                      old: model.currency.value),
                              child: ValueListenableBuilder(
                                valueListenable: model.currency,
                                builder: (context, c, _) => Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    16.sbW,
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: SvgPicture.asset(
                                          c.icon.toString().svg,
                                          width: 16,
                                          height: 20,
                                          fit: BoxFit.fitWidth,
                                        )),
                                    5.sbW,
                                    Text(c.name.toUpperCase()),
                                    5.sbW,
                                    const Icon(
                                        Icons.keyboard_arrow_down_rounded),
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

                          // In your SendFundsPage

                          16.sbH,
                          ValueListenableBuilder(
                            valueListenable: fundType,
                            builder: (context, type, _) => GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => showSendFundsTypeBottomSheet(context,
                                  old: type, onTap: (v) => fundType.value = v),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 16.h, horizontal: 16.w),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.moderateBlue,
                                        width: 2),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(type.title!),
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
                    24.sbH,
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12)),
                      child: ValueListenableBuilder(
                        valueListenable: fundType,
                        builder: (context, type, _) {
                          return ValueListenableBuilder(
                            valueListenable: model.withdrawalFee,
                            builder: (context, fee, _) {
                              num transactionFee = fee;
                              num totalAmountToPay =
                                  model.numAmount + transactionFee;
                              num amountToReceive = model.numAmount;

                              return Column(
                                children: [
                                  _transactionDetailRow(
                                      "Transaction Fee",
                                      fee > 0
                                          ? formatPrice(fee.toString())
                                          : "Not Available"),
                                  _transactionDetailRow(
                                      "Amount You Will Pay", totalAmountToPay),
                                  _transactionDetailRow(
                                      "Amount You Will Receive",
                                      amountToReceive),
                                  _transactionDetailRow("Payment Method",
                                      type.title ?? "Not Selected"),
                                ],
                              );
                            },
                          );
                        },
                      ),

                      // ValueListenableBuilder(
                      //   valueListenable: fundType,
                      //   builder: (context, type, _) {
                      //     num transactionFee = model.numAmount * 0.02;
                      //     num totalAmountToPay =
                      //         model.numAmount + transactionFee;
                      //     num amountToReceive = model.numAmount;

                      //     return Column(
                      //       children: [
                      //         _transactionDetailRow(
                      //             "Transaction Fees (2%)", transactionFee),
                      //         _transactionDetailRow(
                      //             "Amount you will Pay", totalAmountToPay),
                      //         _transactionDetailRow(
                      //             "Amount you will Receive", amountToReceive),
                      //         _transactionDetailRow("Payment Method",
                      //             type.title ?? "Not Selected"),
                      //       ],
                      //     );
                      //   },
                      // ),
                    ),
                    36.sbH,
                    UiButton(
                      text: "Send Now",
                      onPressed: model.hasAmount
                          ? verified
                              ? () {
                                  model.save1();
                                  switch (fundType.value) {
                                    case SendFundType.mxeTag:
                                      Navigator.pushNamed(context,
                                          Routes.sendFundsDetailsPageRoute);
                                      break;
                                    case SendFundType.bankTransfer:
                                      Navigator.pushNamed(context,
                                          Routes.transferDetailsPageRoute);
                                      break;
                                    default:
                                      print(" No fund type selected.");
                                  }
                                }
                              : () => Navigator.pushNamed(
                                  context, Routes.accountVerificationPageRoute)
                          : null,
                    )
                  ],
                ),
              )
            ],
          ),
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


    
                      



  //  onTap: () {
  //                               FocusManager.instance.primaryFocus?.unfocus();
  //                               // This prevents the tap from causing issues with the text field
  //                               _amountFocusNode.unfocus();
  //                               // Then show your bottom sheet
  //                               showSelectTransferCurrencyBottomSheet(context,
  //                                   onTap: (v) => model.currency.value = v,
  //                                   old: model.currency.value);
  //                             },


    // InputField(
                          //   controller: model.amountController,
                          //   hintText: "Amount",
                          //   prefixWidget: GestureDetector(
                          //     behavior: HitTestBehavior.opaque,
                          //     onTap: () {
                          //       FocusManager.instance.primaryFocus?.unfocus();
                          //       showSelectTransferCurrencyBottomSheet(
                          //         context,
                          //         onTap: (v) => model.currency.value = v,
                          //         old: model.currency.value,
                          //       );
                          //     },
                          //     child: ValueListenableBuilder(
                          //       valueListenable: model.currency,
                          //       builder: (context, c, _) => Padding(
                          //         padding:
                          //             const EdgeInsets.only(left: 16, right: 5),
                          //         child: Row(
                          //           mainAxisSize: MainAxisSize.min,
                          //           children: [
                          //             ClipRRect(
                          //               borderRadius: BorderRadius.circular(8),
                          //               child: SvgPicture.asset(
                          //                 c.icon.toString().svg,
                          //                 width: 16,
                          //                 height: 20,
                          //                 fit: BoxFit.fitWidth,
                          //               ),
                          //             ),
                          //             const SizedBox(width: 5),
                          //             Text(c.name.toUpperCase()),
                          //             const SizedBox(width: 5),
                          //             const Icon(
                          //                 Icons.keyboard_arrow_down_rounded),
                          //           ],
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          //   keyboardType: TextInputType.number,
                          //   inputFormatters: [
                          //     FilteringTextInputFormatter.digitsOnly
                          //   ],
                          //   onChanged: (v) => model.setAmount(v),
                          // ),

