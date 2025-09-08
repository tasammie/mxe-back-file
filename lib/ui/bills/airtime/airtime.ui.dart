import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/model/airtime-and-data-beneficiary-response.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/airtime/airtime.vm.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';

class BuyAirtimePage extends StatefulWidget {
  const BuyAirtimePage({Key? key}) : super(key: key);

  @override
  State<BuyAirtimePage> createState() => _BuyAirtimePageState();
}

class _BuyAirtimePageState extends State<BuyAirtimePage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<BuyAirtimeViewModel>(
      onModelReady: (model) => model.init(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor, actions: [
       
          // In your BuyAirtimePage, update the beneficiary selection:
          actionWidget("Beneficiaries", () async {
            AirtimeDataBeneficiaryResponse? contact = await Navigator.pushNamed(
                    context, Routes.billsBeneficiaryPageRoute)
                as AirtimeDataBeneficiaryResponse?;
            if (contact != null) {
              model.setPhone(
                contact.phoneNumber.toString(),
                useController: true,
                providerCode:
                    contact.provider, 
              );
            }
          })
        ]),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header('Buy Airtime'),
                32.sbH,
                // Replace this section in BuyAirtimePage:
                ValueListenableBuilder(
                  valueListenable:
                      model.airtimeProviders, // Listen to the ValueNotifier
                  builder: (context, providers, _) => ValueListenableBuilder(
                    valueListenable: model.network,
                    builder: (context, selectedProvider, _) =>
                        SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: providers.map((provider) {
                          // Use providers from builder
                          final isSelected =
                              model.network.value?.code == provider.code;

                          final meta = networkMetas.firstWhere(
                            (e) =>
                                e.key.toUpperCase() ==
                                provider.displayName?.toUpperCase().trim(),
                            orElse: () => NetworkMeta(
                              key: "UNKNOWN",
                              image: "unknown",
                              color: Colors.grey,
                            ),
                          );

                          return GestureDetector(
                            onTap: () {
                              model.network.value = NetworkProvider(
                                name: provider.name ?? "",
                                code: provider.code ?? "",
                                displayName: provider.displayName ?? "",
                                image: meta.image,
                              );
                              // Remove model.refresh() - notifyListeners is automatic with ValueNotifier
                            },
                            child: Opacity(
                              opacity: isSelected ? 1.0 : 0.3,
                              child: Container(
                                margin: EdgeInsets.only(right: 10),
                                decoration: isSelected
                                    ? BoxDecoration(
                                        color: meta.color,
                                        border: Border.all(
                                            color: AppColors.moderateBlue,
                                            width: 3),
                                        borderRadius: BorderRadius.circular(28),
                                      )
                                    : null,
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                child: SvgPicture.asset(
                                  'assets/images/${meta.image}.svg',
                                  width: 80.w,
                                  height: 80.h,
                                  fit: BoxFit.fill,
                                  placeholderBuilder: (_) => const Icon(
                                      Icons.signal_cellular_off,
                                      size: 38),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                32.sbH,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Input(
                        controller: model.phoneNumberController,
                        hintText: "Enter Phone Number",
                        suffixIcon: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => {},
                          child: SvgPicture.asset(
                            'user'.svg,
                            height: 12,
                            width: 12,
                            fit: BoxFit.scaleDown,
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.number,
                        onChanged: (v) => model.setPhone(v),
                        autofocus: true,
                      ),
                      16.sbH,
                      Input(
                        controller: model.amountController,
                        hintText: "Amount",
                        suffixIcon: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => {},
                          child: SvgPicture.asset(
                            'naira'.svg,
                            height: 12,
                            width: 12,
                            fit: BoxFit.scaleDown,
                          ),
                        ),
                        prefixText: nairaSign,
                        autofocus: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.number,
                        onChanged: (v) => model.setAmount(v),
                        errorText: model.amount > 0
                            ? model.validateBalance()
                            : null, // This should work now
                      ),
                    

                      16.sbH,
                      ValueListenableBuilder(
                        valueListenable: model.saveBeneficiary,
                        builder: (context, save, _) => Visibility(
                          visible: save,
                          child: Input(
                            controller: model.beneficiaryNameController,
                            hintText: "Beneficiary Name",
                            onChanged: (v) => model.setBeneficiaryName(v),
                          ),
                        ),
                      ),
                      16.sbH,
                      ValueListenableBuilder(
                        valueListenable: model.saveBeneficiary,
                        builder: (context, save, _) => Row(
                          children: [
                            Checkbox(
                              visualDensity: const VisualDensity(
                                  horizontal: -4, vertical: -4),
                              value: save,
                              onChanged: (v) => {
                                model.saveBeneficiary.value = v!,
                                // Remove model.refresh() - ValueNotifier handles this automatically
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.0),
                              ),
                            ),
                            12.sbW,
                            AutoSizeText(
                              "Save as Beneficiary",
                              style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16.sp,
                                  color: AppColors.bgContrast),
                            ),
                          ],
                        ),
                      ),
                      // ValueListenableBuilder(
                      //   valueListenable: model.saveBeneficiary,
                      //   builder: (context, save, _) => Row(
                      //     children: [
                      //       Checkbox(
                      //         visualDensity: const VisualDensity(
                      //             horizontal: -4, vertical: -4),
                      //         value: save,
                      //         onChanged: (v) => {
                      //           model.saveBeneficiary.value = v!,
                      //           model.refresh()
                      //         },
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(
                      //               4.0), // Adjust the radius as needed
                      //         ),
                      //       ),
                      //       12.sbW,
                      //       AutoSizeText(
                      //         "Save as Beneficiary",
                      //         style: GoogleFonts.plusJakartaSans(
                      //             fontWeight: FontWeight.w400,
                      //             fontSize: 16.sp,
                      //             color: AppColors.bgContrast),
                      //       ),
                      //     ],
                      //   ),
                      // ),

                      20.sbH,
                      Row(
                        children: [
                          6.sbW,
                          SvgPicture.asset('cancel'.svg),
                          12.sbW,
                          AutoSizeText(
                            "Min: NGN 100.00",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: AppColors.textLight),
                          ),
                        ],
                      ),
                      8.sbH,
                      Row(
                        children: [
                          6.sbW,
                          SvgPicture.asset('check'.svg),
                          12.sbW,
                          AutoSizeText(
                            "Max: NGN 50,000.00",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: AppColors.textLight),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                32.sbH,
                UiButton(
                  text: "Continue",
                  onPressed: model.isValidInputs && !model.isLoading
                      ? () => {
                            model.save(),
                            Navigator.pushNamed(
                                context, Routes.reviewAirtimePageRoute)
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
