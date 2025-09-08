
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/enum/status-enum.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/savedAccount_screen.dart';
import 'package:mxe_mobile/ui/home/send/select-bank-sheet.dart';
import 'package:mxe_mobile/ui/home/send/send.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';

class AddAccountPage extends StatefulWidget {
  const AddAccountPage({Key? key}) : super(key: key);

  @override
  State<AddAccountPage> createState() => _AddAccountPageState();
}

class _AddAccountPageState extends State<AddAccountPage> {
  ValueNotifier<InsightsTimeLineEnum> timeline =
      ValueNotifier(InsightsTimeLineEnum.sevenDays);

  final tag = TextEditingController();

  final sortCode = TextEditingController();
  final swiftCode = TextEditingController();
  final receiverName = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BaseView<SendFundsViewModel>(
      onModelReady: (m) => m.get1(),
      builder: (context, model, child) => Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
        ),
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: SingleChildScrollView(
            child: Column(
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header("Add Withdrawal Account", usePadding: false),
                32.sbH,
                const Text(
                  "Add a bank account you want to use to withdraw to. ",
                  style: AppTextStyle.paragraphMd,
                ),
                32.sbH,
                Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            16.sbH,
                            ValueListenableBuilder(
                              valueListenable: model.selectedBank,
                              builder: (context, bank, _) => GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => selectBankBottomSheet(context,
                                    old: model.selectedBank.value,
                                    onTap: (v) => model.setBank(v),
                                    banksList: model.banksList),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16.h, horizontal: 16.w),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: bank != null
                                              ? AppColors.moderateBlue
                                              : AppColors.border,
                                          width: 2),
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      bank != null
                                          ? Text(bank.bankName
                                                  ?.capitalizeWords() ??
                                              "")
                                          : Text(
                                              "Select Bank",
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                color: AppColors.textLight,
                                              ),
                                            ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: bank != null
                                            ? null
                                            : AppColors.border,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            16.sbH,
                            Input(
                              controller: model.accountNo,
                              autofocus: false,
                              hintText: "Account number/IBAN",
                              readOnly: false,
                              onChanged: (v) => model.getAccNo(v),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
// ✅ ADD THIS - Copy from working example
                            ValueListenableBuilder(
                                valueListenable: model.localBeneficiaryName,
                                builder: (context, name, _) => Visibility(
                                    visible: name.isNotNullNorEmpty,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            name ?? "",
                                            style: AppTextStyle.labelXsRegular
                                                .copyWith(
                                              // color: AppColors.moderateBlue,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )),
                                    ))),

                            if (model.transferRepo.sendCurrency !=
                                TransferCurrency.ngn)
                              16.sbH,

                            if (model.transferRepo.sendCurrency !=
                                TransferCurrency.ngn)
                              16.sbH,

                            16.sbH,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                24.sbH,
               
                UiButton(
                  text: "Continue",
                  onPressed: (model.selectedBank.value !=
                              null && // ✅ Bank selected
                          model.accountNo.text.length >=
                              10 && // ✅ Account number entered
                          model.localBeneficiaryName.value?.isNotEmpty ==
                              true) // ✅ Name resolved
                      ? () {
                          final bankDetails = {
                            'bank': model.selectedBank.value,
                            'accountNumber': model
                                .accountNo.text, // ✅ Use accountNo.text instead
                            'accountName': model.localBeneficiaryName.value,
                          };

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AccountSavedScreen(bankDetails: bankDetails),
                            ),
                          ).then((result) {
                            if (result != null) {
                              Navigator.pop(context, result);
                            }
                          });
                        }
                      : null,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
