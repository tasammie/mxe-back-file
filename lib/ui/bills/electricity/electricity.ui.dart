// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
// import 'package:mxe_mobile/ui/bills/electricity/schedule-payment-type.dart';
// import 'package:mxe_mobile/ui/bills/electricity/select-provider-bottomsheet.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/input.dart';

// class BuyElectricityPage extends StatefulWidget {
//   const BuyElectricityPage({Key? key}) : super(key: key);

//   @override
//   State<BuyElectricityPage> createState() => _BuyElectricityPageState();
// }

// class _BuyElectricityPageState extends State<BuyElectricityPage> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<BuyElectricityViewModel>(
//       builder: (context, model, child) => Scaffold(
//         backgroundColor: AppColors.bgColor,
//         appBar: customAppBar(
//           "",
//           bgColor: AppColors.bgColor,
//         ),
//         body: SingleChildScrollView(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 header('Buy Electricity Units'),
//                 42.sbH,
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                       color: AppColors.white,
//                       borderRadius: BorderRadius.circular(12)),
//                   child: Column(
//                     children: [
//                       Input(
//                         controller: model.phoneNumberController,
//                         hintText: "Enter Meter Number",
//                         suffixIcon: GestureDetector(
//                           behavior: HitTestBehavior.opaque,
//                           onTap: () => {},
//                           child: SvgPicture.asset(
//                             'user'.svg,
//                             height: 12,
//                             width: 12,
//                             fit: BoxFit.scaleDown,
//                           ),
//                         ),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly
//                         ],
//                         keyboardType: TextInputType.number,
//                         onChanged: (v) => model.setMeterNo(v),
//                       ),
//                       if (model.hasMeterNo) 8.sbH,
//                       if (model.hasMeterNo)
//                         Align(
//                           alignment: Alignment.centerLeft,
//                           child: AutoSizeText(
//                             "Odafe David",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 16.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ),
//                       16.sbH,
//                       GestureDetector(
//                         onTap: () => showElectricityProviderBottomSheet(context,
//                             onTap: (v) => model.setElectricityVariation(v),
//                             old: model.selectedVariation),
//                         child: Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: AppColors.border,
//                             ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               model.selectedVariation?.title != null
//                                   ? Expanded(
//                                       child: Row(
//                                         children: [
//                                           Image.asset(
//                                             "electricity/${model.selectedVariation!.image}"
//                                                 .toString()
//                                                 .png,
//                                             width: 34,
//                                             height: 34,
//                                           ),
//                                           16.sbW,
//                                           Expanded(
//                                             child: Text(
//                                               model.selectedVariation!.title!,
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       color:
//                                                           AppColors.bgContrast,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 16.sp),
//                                             ),
//                                           ),
//                                           GestureDetector(
//                                             behavior: HitTestBehavior.opaque,
//                                             onTap: () =>
//                                                 showElectricityProviderBottomSheet(
//                                                     context,
//                                                     onTap: (v) => model
//                                                         .setElectricityVariation(
//                                                             v),
//                                                     old: model
//                                                         .selectedVariation),
//                                             child: Text(
//                                               "Change",
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       color: AppColors
//                                                           .moderateBlue,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 12.sp),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     )
//                                   : AutoSizeText(
//                                       "      Select Provider",
//                                       style: GoogleFonts.plusJakartaSans(
//                                           fontWeight: FontWeight.w400,
//                                           fontSize: 16.sp,
//                                           color: AppColors.bgContrast),
//                                     ),
//                               if (model.selectedVariation?.title == null)
//                                 const Icon(Icons.keyboard_arrow_down_outlined)
//                             ],
//                           ),
//                         ),
//                       ),

//                       16.sbH,
//                       // Input(
//                       //   hintText: "Amount",
//                       //   prefixText: nairaSign,
//                       //   inputFormatters: [
//                       //     FilteringTextInputFormatter.digitsOnly
//                       //   ],
//                       //   keyboardType: TextInputType.number,
//                       //   onChanged: (v) => model.setAmount(v),
//                       //   // errorText: model.hasSufficientBalance()
//                       // ),

//                       // 16.sbH,
//                       DropdownButtonFormField<String>(
//                         value: model.merchantPlan,
//                         items: ['Prepaid', 'Postpaid']
//                             .map((type) => DropdownMenuItem(
//                                   value: type,
//                                   child: Text(
//                                     type,
//                                     style: GoogleFonts.plusJakartaSans(
//                                       fontSize: 16.sp,
//                                       fontWeight: FontWeight.w400,
//                                     ),
//                                   ),
//                                 ))
//                             .toList(),
//                         decoration: InputDecoration(
//                           hintText: 'Select Meter Type',
//                           contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 12),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: AppColors.border),
//                           ),
//                         ),
//                         onChanged: (value) {
//                           if (value != null) model.setMerchantPlan(value);
//                         },
//                       ),
//                       16.sbH,
//                       Input(
//                         hintText: "Amount",
//                         prefixText: nairaSign,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly
//                         ],
//                         keyboardType: TextInputType.number,
//                         onChanged: (v) => model.setAmount(v),
//                       ),

//                       16.sbH,
//                       ValueListenableBuilder(
//                         valueListenable: model.schedulePayment,
//                         builder: (context, save, _) => Visibility(
//                           visible: save,
//                           child: GestureDetector(
//                             onTap: () => showElectricityScheduleBottomSheet(
//                                 context,
//                                 onTap: (v) => model.setElectricitySchedule(v),
//                                 old: model.scheduleType.value),
//                             child: Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: AppColors.border,
//                                 ),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   model.selectedVariation?.title != null
//                                       ? Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             AutoSizeText(
//                                               "      Schedule Frequency",
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 12.sp,
//                                                       color:
//                                                           AppColors.textLight),
//                                             ),
//                                             2.sbH,
//                                             Text(
//                                               "    Every ${model.scheduleType.value!.name.toCapitalized()}",
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       color:
//                                                           AppColors.bgContrast,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 16.sp),
//                                             ),
//                                           ],
//                                         )
//                                       : AutoSizeText(
//                                           "      Schedule Frequency",
//                                           style: GoogleFonts.plusJakartaSans(
//                                               fontWeight: FontWeight.w400,
//                                               fontSize: 16.sp,
//                                               color: AppColors.bgContrast),
//                                         ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       16.sbH,
//                       ValueListenableBuilder(
//                         valueListenable: model.schedulePayment,
//                         builder: (context, save, _) => Row(
//                           children: [
//                             Checkbox(
//                               visualDensity: const VisualDensity(
//                                   horizontal: -4, vertical: -4),
//                               value: save,
//                               onChanged: (v) => {
//                                 model.schedulePayment.value = v!,
//                                 model.refresh()
//                               },
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(
//                                     4.0), // Adjust the radius as needed
//                               ),
//                             ),
//                             12.sbW,
//                             AutoSizeText(
//                               "Schedule Payment",
//                               style: GoogleFonts.plusJakartaSans(
//                                   fontWeight: FontWeight.w400,
//                                   fontSize: 16.sp,
//                                   color: AppColors.bgContrast),
//                             ),
//                           ],
//                         ),
//                       ),
//                       20.sbH,
//                       Row(
//                         children: [
//                           6.sbW,
//                           SvgPicture.asset('cancel'.svg),
//                           12.sbW,
//                           AutoSizeText(
//                             "Min: NGN 100.00",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ],
//                       ),
//                       8.sbH,
//                       Row(
//                         children: [
//                           6.sbW,
//                           SvgPicture.asset('check'.svg),
//                           12.sbW,
//                           AutoSizeText(
//                             "Max: NGN 50,000.00",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 32.sbH,
//                 UiButton(
//                   text: "Continue",
//                   onPressed: model.isValidInputs
//                       ? () => {
//                             model.save(),
//                             Navigator.pushNamed(
//                                 context, Routes.reviewElectricityPageRoute)
//                           }
//                       : null,
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/constant/constants.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
import 'package:mxe_mobile/ui/bills/electricity/schedule-payment-type.dart';
import 'package:mxe_mobile/ui/bills/electricity/select-provider-bottomsheet.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';

class BuyElectricityPage extends StatefulWidget {
  const BuyElectricityPage({Key? key}) : super(key: key);

  @override
  State<BuyElectricityPage> createState() => _BuyElectricityPageState();
}

class _BuyElectricityPageState extends State<BuyElectricityPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<BuyElectricityViewModel>(
      onModelReady: (model) => model.init(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
        ),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header('Buy Electricity Units'),
                42.sbH,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Input(
                        controller: model.phoneNumberController,
                        hintText: "Enter Meter Number",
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
                        onChanged: (v) => model.setMeterNo(v),
                      ),
                      if (model.customerName != null ||
                          model.isVerifyingMeter.value)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ValueListenableBuilder(
                            valueListenable: model.isVerifyingMeter,
                            builder: (context, isVerifying, _) {
                              if (isVerifying) {
                                return Row(
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                AppColors.moderateBlue),
                                      ),
                                    ),
                                    12.sbW,
                                    Text(
                                      "Verifying meter...",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.sp,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                  ],
                                );
                              } else if (model.customerName != null) {
                                return Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 16,
                                    ),
                                    8.sbW,
                                    Expanded(
                                      child: Text(
                                        model.customerName!,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16.sp,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      16.sbH,
                      GestureDetector(
                        onTap: () => showElectricityProviderBottomSheet(context,
                            onTap: (v) => model.setElectricityVariation(v),
                            old: model.selectedVariation),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.border,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              model.selectedVariation?.title != null
                                  ? Expanded(
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            "electricity/${model.selectedVariation!.image}"
                                                .toString()
                                                .png,
                                            width: 34,
                                            height: 34,
                                          ),
                                          16.sbW,
                                          Expanded(
                                            child: Text(
                                              model.selectedVariation!.title!,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      color:
                                                          AppColors.bgContrast,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 16.sp),
                                            ),
                                          ),
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () =>
                                                showElectricityProviderBottomSheet(
                                                    context,
                                                    onTap: (v) => model
                                                        .setElectricityVariation(
                                                            v),
                                                    old: model
                                                        .selectedVariation),
                                            child: Text(
                                              "Change",
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      color: AppColors
                                                          .moderateBlue,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 12.sp),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : AutoSizeText(
                                      "      Select Provider",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 16.sp,
                                          color: AppColors.bgContrast),
                                    ),
                              if (model.selectedVariation?.title == null)
                                const Icon(Icons.keyboard_arrow_down_outlined)
                            ],
                          ),
                        ),
                      ),
                      16.sbH,
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: model.merchantPlan,
                          items: ['Prepaid', 'Postpaid']
                              .map((type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(
                                      type,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.bgContrast,
                                      ),
                                    ),
                                  ))
                              .toList(),
                          decoration: InputDecoration(
                            hintText: 'Select Meter Type',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textLight,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                          dropdownColor: AppColors.white,
                          icon: Icon(
                            Icons.keyboard_arrow_down_outlined,
                            color: AppColors.textLight,
                          ),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.bgContrast,
                          ),
                          onChanged: (value) {
                            if (value != null) model.setMerchantPlan(value);
                          },
                        ),
                      ),
                      16.sbH,
                      Input(
                        hintText: "Amount",
                        prefixText: nairaSign,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        keyboardType: TextInputType.number,
                        onChanged: (v) => model.setAmount(v),
                      ),
                      16.sbH,
                      ValueListenableBuilder(
                        valueListenable: model.schedulePayment,
                        builder: (context, save, _) => Visibility(
                          visible: save,
                          child: GestureDetector(
                            onTap: () => showElectricityScheduleBottomSheet(
                                context,
                                onTap: (v) => model.setElectricitySchedule(v),
                                old: model.scheduleType.value),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  model.selectedVariation?.title != null
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AutoSizeText(
                                              "      Schedule Frequency",
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 12.sp,
                                                      color:
                                                          AppColors.textLight),
                                            ),
                                            2.sbH,
                                            Text(
                                              "    Every ${model.scheduleType.value!.name.toCapitalized()}",
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      color:
                                                          AppColors.bgContrast,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 16.sp),
                                            ),
                                          ],
                                        )
                                      : AutoSizeText(
                                          "      Schedule Frequency",
                                          style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 16.sp,
                                              color: AppColors.bgContrast),
                                        ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      16.sbH,
                      ValueListenableBuilder(
                        valueListenable: model.schedulePayment,
                        builder: (context, save, _) => Row(
                          children: [
                            Checkbox(
                              visualDensity: const VisualDensity(
                                  horizontal: -4, vertical: -4),
                              value: save,
                              onChanged: (v) => {
                                model.schedulePayment.value = v!,
                                model.refresh()
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    4.0), // Adjust the radius as needed
                              ),
                            ),
                            12.sbW,
                            AutoSizeText(
                              "Schedule Payment",
                              style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16.sp,
                                  color: AppColors.bgContrast),
                            ),
                          ],
                        ),
                      ),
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
                  onPressed: model.isFormValid
                      ? () => {
                            model.save(),
                            Navigator.pushNamed(
                                context, Routes.reviewElectricityPageRoute)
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

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/constant/constants.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
// import 'package:mxe_mobile/ui/bills/electricity/schedule-payment-type.dart';
// import 'package:mxe_mobile/ui/bills/electricity/select-provider-bottomsheet.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/input.dart';

// class BuyElectricityPage extends StatefulWidget {
//   const BuyElectricityPage({Key? key}) : super(key: key);

//   @override
//   State<BuyElectricityPage> createState() => _BuyElectricityPageState();
// }

// class _BuyElectricityPageState extends State<BuyElectricityPage> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<BuyElectricityViewModel>(
//       onModelReady: (model) => model.init(),
//       builder: (context, model, child) => Scaffold(
//         backgroundColor: AppColors.bgColor,
//         appBar: customAppBar(
//           "",
//           bgColor: AppColors.bgColor,
//         ),
//         body: SingleChildScrollView(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 header('Buy Electricity Units'),
//                 42.sbH,
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                       color: AppColors.white,
//                       borderRadius: BorderRadius.circular(12)),
//                   child: Column(
//                     children: [
//                       Input(
//                         controller: model.phoneNumberController,
//                         hintText: "Enter Meter Number",
//                         suffixIcon: GestureDetector(
//                           behavior: HitTestBehavior.opaque,
//                           onTap: () => {},
//                           child: SvgPicture.asset(
//                             'user'.svg,
//                             height: 12,
//                             width: 12,
//                             fit: BoxFit.scaleDown,
//                           ),
//                         ),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly
//                         ],
//                         keyboardType: TextInputType.number,
//                         onChanged: (v) => model.setMeterNo(v, useController: true),
//                       ),
//                       // Show customer name if available
//                       if (model.customerName != null) ...[
//                         8.sbH,
//                         Align(
//                           alignment: Alignment.centerLeft,
//                           child: AutoSizeText(
//                             model.customerName!,
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 16.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ),
//                       ],
//                       16.sbH,
//                       GestureDetector(
//                         onTap: () => showElectricityProviderBottomSheet(context,
//                             onTap: (v) => model.setElectricityVariation(v),
//                             old: model.selectedVariation,
//                             providers: model.electricityProviders.value,
//                             onProviderTap: (provider) => model.selectProvider(provider)),
//                         child: Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: AppColors.border,
//                             ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               _buildProviderDisplay(model),
//                               if (!model.hasElectricityProvider)
//                                 const Icon(Icons.keyboard_arrow_down_outlined)
//                             ],
//                           ),
//                         ),
//                       ),
//                       16.sbH,
//                       Input(
//                           controller: model.amountController,
//                           hintText: "Amount",
//                           prefixText: nairaSign,
//                           inputFormatters: [
//                             FilteringTextInputFormatter.digitsOnly
//                           ],
//                           keyboardType: TextInputType.number,
//                           onChanged: (v) => model.setAmount(v),
//                           errorText: model.hasSufficientBalanceSync()),
//                       16.sbH,
//                       // Verify meter button
//                       if (model.hasMeterNo && model.hasElectricityProvider && model.hasAmount) ...[
//                         ValueListenableBuilder(
//                           valueListenable: model.isVerifyingMeter,
//                           builder: (context, isVerifying, _) => UiButton(
//                             text: isVerifying ? "Verifying..." : "Verify Meter",
//                             onPressed: isVerifying ? null : () => model.verifyMeter(),
//                             // isLoading: isVerifying,
//                           ),
//                         ),
//                         16.sbH,
//                       ],
//                       ValueListenableBuilder(
//                         valueListenable: model.schedulePayment,
//                         builder: (context, save, _) => Visibility(
//                           visible: save,
//                           child: GestureDetector(
//                             onTap: () => showElectricityScheduleBottomSheet(
//                                 context,
//                                 onTap: (v) => model.setElectricitySchedule(v),
//                                 old: model.scheduleType.value),
//                             child: Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: AppColors.border,
//                                 ),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   model.scheduleType.value != null
//                                       ? Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             AutoSizeText(
//                                               "      Schedule Frequency",
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 12.sp,
//                                                       color:
//                                                           AppColors.textLight),
//                                             ),
//                                             2.sbH,
//                                             Text(
//                                               "    Every ${model.scheduleType.value!.name.toCapitalized()}",
//                                               style:
//                                                   GoogleFonts.plusJakartaSans(
//                                                       color:
//                                                           AppColors.bgContrast,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       fontSize: 16.sp),
//                                             ),
//                                           ],
//                                         )
//                                       : AutoSizeText(
//                                           "      Schedule Frequency",
//                                           style: GoogleFonts.plusJakartaSans(
//                                               fontWeight: FontWeight.w400,
//                                               fontSize: 16.sp,
//                                               color: AppColors.bgContrast),
//                                         ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       16.sbH,
//                       ValueListenableBuilder(
//                         valueListenable: model.schedulePayment,
//                         builder: (context, save, _) => Row(
//                           children: [
//                             Checkbox(
//                               visualDensity: const VisualDensity(
//                                   horizontal: -4, vertical: -4),
//                               value: save,
//                               onChanged: (v) => {
//                                 model.schedulePayment.value = v!,
//                                 model.refresh()
//                               },
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(
//                                     4.0), // Adjust the radius as needed
//                               ),
//                             ),
//                             12.sbW,
//                             AutoSizeText(
//                               "Schedule Payment",
//                               style: GoogleFonts.plusJakartaSans(
//                                   fontWeight: FontWeight.w400,
//                                   fontSize: 16.sp,
//                                   color: AppColors.bgContrast),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Show beneficiary name input if scheduling payment
//                       ValueListenableBuilder(
//                         valueListenable: model.schedulePayment,
//                         builder: (context, save, _) => Visibility(
//                           visible: save,
//                           child: Column(
//                             children: [
//                               16.sbH,
//                               Input(
//                                 hintText: "Beneficiary Name",
//                                 onChanged: (v) => model.setBeneficiaryName(v),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       20.sbH,
//                       Row(
//                         children: [
//                           6.sbW,
//                           SvgPicture.asset('cancel'.svg),
//                           12.sbW,
//                           AutoSizeText(
//                             "Min: NGN 100.00",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ],
//                       ),
//                       8.sbH,
//                       Row(
//                         children: [
//                           6.sbW,
//                           SvgPicture.asset('check'.svg),
//                           12.sbW,
//                           AutoSizeText(
//                             "Max: NGN 50,000.00",
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 color: AppColors.textLight),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 32.sbH,
//                 UiButton(
//                   text: "Continue",
//                   onPressed: model.isValidInputs
//                       ? () => {
//                             model.save(),
//                             Navigator.pushNamed(
//                                 context, Routes.reviewElectricityPageRoute)
//                           }
//                       : null,
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProviderDisplay(BuyElectricityViewModel model) {
//     // Show API provider if available, otherwise show legacy provider
//     final provider = model.selectedProvider.value;
//     final legacyProvider = model.selectedVariation;

//     if (provider != null) {
//       return Expanded(
//         child: Row(
//           children: [
//             // Try to show image from legacy enum first, then fallback
//             if (legacyProvider?.image != null)
//               Image.asset(
//                 "electricity/${legacyProvider!.image}".png,
//                 width: 34,
//                 height: 34,
//                 errorBuilder: (context, error, stackTrace) =>
//                   Container(
//                     width: 34,
//                     height: 34,
//                     decoration: BoxDecoration(
//                       color: AppColors.border,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Icon(Icons.flash_on, color: AppColors.moderateBlue),
//                   ),
//               )
//             else
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: AppColors.border,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Icon(Icons.flash_on, color: AppColors.moderateBlue),
//               ),
//             16.sbW,
//             Expanded(
//               child: Text(
//                 provider.displayName,
//                 style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.bgContrast,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 16.sp),
//               ),
//             ),
//             GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => showElectricityProviderBottomSheet(
//                   context,
//                   onTap: (v) => model.setElectricityVariation(v),
//                   old: model.selectedVariation,
//                   providers: model.electricityProviders.value,
//                   onProviderTap: (provider) => model.selectProvider(provider)),
//               child: Text(
//                 "Change",
//                 style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.moderateBlue,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 12.sp),
//               ),
//             ),
//           ],
//         ),
//       );
//     } else if (legacyProvider != null) {
//       return Expanded(
//         child: Row(
//           children: [
//             Image.asset(
//               "electricity/${legacyProvider.image}".png,
//               width: 34,
//               height: 34,
//             ),
//             16.sbW,
//             Expanded(
//               child: Text(
//                 legacyProvider.title!,
//                 style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.bgContrast,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 16.sp),
//               ),
//             ),
//             GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => showElectricityProviderBottomSheet(
//                   context,
//                   onTap: (v) => model.setElectricityVariation(v),
//                   old: model.selectedVariation,
//                   providers: model.electricityProviders.value,
//                   onProviderTap: (provider) => model.selectProvider(provider)),
//               child: Text(
//                 "Change",
//                 style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.moderateBlue,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 12.sp),
//               ),
//             ),
//           ],
//         ),
//       );
//     } else {
//       return AutoSizeText(
//         "      Select Provider",
//         style: GoogleFonts.plusJakartaSans(
//             fontWeight: FontWeight.w400,
//             fontSize: 16.sp,
//             color: AppColors.bgContrast),
//       );
//     }
//   }
// }
