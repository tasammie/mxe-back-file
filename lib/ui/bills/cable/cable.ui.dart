

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/cable/cable.vm.dart';
import 'package:mxe_mobile/ui/bills/electricity/schedule-payment-type.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';

class PayCablePage extends StatefulWidget {
  const PayCablePage({Key? key}) : super(key: key);

  @override
  State<PayCablePage> createState() => _PayCablePageState();
}

class _PayCablePageState extends State<PayCablePage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<PayCableViewModel>(
      onModelReady: (model) => model.init(),
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header('Pay Cable Subscription'),
              32.sbH,
              ValueListenableBuilder(
                valueListenable: model.cableProviders,
                builder: (context, providers, _) => ValueListenableBuilder(
                  valueListenable: model.selectedProvider,
                  builder: (context, selectedProvider, _) {
                    if (providers.isEmpty) {
                      return SizedBox(
                        height: 85.h,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    return SizedBox(
                      // width: 361.w, // Matches the Figma layout width
                      height: 110.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: providers.map((provider) {
                          final isSelected =
                              selectedProvider?.code == provider.code;

                          final meta = cableMetas.firstWhere(
                            (e) =>
                                e.key.toUpperCase() ==
                                provider.displayName?.toUpperCase().trim(),
                            orElse: () => CableMeta(
                              key: "UNKNOWN",
                              image: "cable",
                              color: Colors.grey,
                            ),
                          );

                          return GestureDetector(
                            onTap: () => model.selectProvider(provider),
                            child: Opacity(
                              opacity: isSelected ? 1.0 : 0.3,
                              child: Column(
                                children: [
                                  Container(
                                    width: 85.w,
                                    height: 85.h,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: isSelected
                                          ? Border.all(
                                              color: AppColors.moderateBlue,
                                              width: 3,
                                            )
                                          : null,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        'assets/images/${meta.image}.png',
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey.shade200,
                                            child: Center(
                                              child: Text(
                                                provider.displayName
                                                        ?.substring(0, 3)
                                                        .toUpperCase() ??
                                                    'N/A',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16.sp,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  6.sbH,
                                  SizedBox(
                                    width: 85.w,
                                    child: Text(
                                      provider.displayName ?? 'Unknown',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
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
                      controller: model.phoneNumberController,
                      hintText: "Smart card/decoder number",
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      keyboardType: TextInputType.number,
                      onChanged: (v) => model.setSmartCardNo(v),
                    ),
                    if (model.hasSmartCardNo) 8.sbH,
                    if (model.hasSmartCardNo)
                      Align(
                        alignment: Alignment.centerLeft,
                        // child: AutoSizeText(
                        //   "Odafe David", // Static name for display
                        //   style: GoogleFonts.plusJakartaSans(
                        //     fontWeight: FontWeight.w400,
                        //     fontSize: 16.sp,
                        //     color: AppColors.textLight,
                        //   ),
                        // ),
                      ),
                    16.sbH,
                    ValueListenableBuilder(
                      valueListenable: model.selectedPlan,
                      builder: (context, selectedPlan, _) =>
                          ValueListenableBuilder(
                        valueListenable: model.isLoadingPlans,
                        builder: (context, isLoading, _) => GestureDetector(
                          onTap: model.selectedProvider.value != null
                              ? () => _showCablePlansBottomSheet(context, model)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: isLoading
                                      ? Row(
                                          children: [
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            ),
                                            8.sbW,
                                            Text("Loading plans..."),
                                          ],
                                        )
                                      : AutoSizeText(
                                          selectedPlan?.serviceName ??
                                              "Select Plan",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 16.sp,
                                            color: AppColors.bgContrast,
                                          ),
                                        ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_outlined)
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: model.selectedPlan,
                      builder: (context, selectedPlan, _) {
                        if (selectedPlan == null) return SizedBox.shrink();
                        return Column(
                          children: [
                            8.sbH,
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AutoSizeText(
                                formatPrice(
                                    selectedPlan.servicePrice.toString()),
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16.sp,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    16.sbH,
                    ValueListenableBuilder(
                      valueListenable: model.schedulePayment,
                      builder: (context, save, _) => Visibility(
                        visible: save,
                        child: GestureDetector(
                          onTap: () => showCableScheduleBottomSheet(
                            context,
                            onTap: (v) => model.setSchedule(v as EScheduleType),
                            old: model.scheduleType.value,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                model.scheduleType.value != null
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AutoSizeText(
                                            "Schedule Frequency",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.sp,
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                          2.sbH,
                                          Text(
                                            "Every ${model.scheduleType.value!.name.toCapitalized()}",
                                            style: GoogleFonts.plusJakartaSans(
                                              color: AppColors.bgContrast,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 16.sp,
                                            ),
                                          ),
                                        ],
                                      )
                                    : AutoSizeText(
                                        "Schedule Frequency",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 16.sp,
                                          color: AppColors.bgContrast,
                                        ),
                                      ),
                                const Icon(Icons.keyboard_arrow_down_outlined)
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
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                          ),
                          12.sbW,
                          AutoSizeText(
                            "Schedule Payment",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 16.sp,
                              color: AppColors.bgContrast,
                            ),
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
                            color: AppColors.textLight,
                          ),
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
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              32.sbH,
              UiButton(
                text: "Continue",
                onPressed: model.isValidInputs
                    ? () => {
                          model.save(),
                          Navigator.pushNamed(
                              context, Routes.reviewCablePageRoute)
                        }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCablePlansBottomSheet(
      BuildContext context, PayCableViewModel model) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Select Cable Plan",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            16.sbH,
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: model.cablePlans,
                builder: (context, plans, _) {
                  if (plans.isEmpty) {
                    return Center(
                      child: Text("No plans available for this provider"),
                    );
                  }

                  return ListView.builder(
                    itemCount: plans.length,
                    itemBuilder: (context, index) {
                      final plan = plans[index];
                      return ListTile(
                        title: Text(
                          plan.serviceName,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          "₦${plan.servicePrice}",
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textLight,
                          ),
                        ),
                        onTap: () {
                          model.selectPlan(plan);
                          Navigator.pop(context);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
