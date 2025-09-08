import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/model/airtime-and-data-beneficiary-response.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/bills/bills-beneficiaries/bills-beneficiaries.ui.dart';
import 'package:mxe_mobile/ui/bills/data/data.vm.dart';
import 'package:mxe_mobile/ui/bills/data/select-denomination-bottomsheet.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class BuyDataPage extends StatefulWidget {
  const BuyDataPage({Key? key}) : super(key: key);

  @override
  State<BuyDataPage> createState() => _BuyDataPageState();
}

class _BuyDataPageState extends State<BuyDataPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<BuyDataViewModel>(
      onModelReady: (model) {
        model.init();
      },
      builder: (context, model, child) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor, actions: [
          actionWidget("Beneficiaries", () async {
          
            // In BuyDataPage beneficiary selection:
            AirtimeDataBeneficiaryResponse? contact = await Navigator.pushNamed(
              context,
              Routes.billsBeneficiaryPageRoute,
            ) as AirtimeDataBeneficiaryResponse?;

            if (contact != null) {
              // Pass both phone number AND provider code
              model.setPhone(
                contact.phoneNumber.toString(),
                useController: true,
                providerCode:
                    contact.provider, // 🎯 This will auto-select the network
              );
            }
          }),
        ]),
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header('Buy Data'),
                32.sbH,

                ValueListenableBuilder(
                  valueListenable: model.dataProviders,
                  builder: (context, providers, _) {
                    final fallbackProviders = networkMetas.map((meta) {
                      return BillService(
                        id: meta.key,
                        name: meta.key,
                        displayName: meta.key,
                        code: meta.key,
                      );
                    }).toList();

                    final displayProviders =
                        providers.isEmpty ? fallbackProviders : providers;

                    return SizedBox(
                      height: 100.h,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: displayProviders.map((provider) {
                            final isSelected =
                                model.selectedProvider.value?.code ==
                                    provider.code;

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
                                model.selectProvider(provider);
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
                                          borderRadius:
                                              BorderRadius.circular(28),
                                        )
                                      : null,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 4.w),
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
                    );
                  },
                ),

                24.sbH,

                /// Phone Number Input
                Input(
                  controller: model.phoneNumberController,
                  hintText: "Enter Phone Number",
                  // keyboardType: TextInputType.phone,
                  onChanged: (v) => model.setPhone(v),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                  ],
                ),

                16.sbH,

                /// Select Data Plan
                GestureDetector(
                  onTap: () {
                    if (model.dataPlans.value.isEmpty) {
                      showCustomToast("Select a provider to load plans");
                      return;
                    }

                    showSelectDataBottomSheet(
                      context,
                      plans: model.dataPlans.value,
                      onTap: (planId) {
                        final plan = model.dataPlans.value.firstWhere(
                          (e) => e.serviceId.toString() == planId,
                        );
                        model.selectPlan(plan);
                      },
                      old: model.selectedPlan.value?.serviceId.toString(),
                    );
                  },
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
                          // ✅ Add this to constrain text width
                          child: Text(
                            model.selectedPlan.value?.serviceName ??
                                "      Select Plan",
                            maxLines: 1, // ✅ Add this to prevent multiple lines
                            overflow: TextOverflow
                                .ellipsis, // ✅ Add this to handle overflow
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.bgContrast,
                            ),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_outlined),
                      ],
                    ),
                  ),
                ),

                if (model.selectedPlan.value != null) ...[
                  8.sbH,
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatPrice(
                        model.selectedPlan.value!.servicePrice.toString(),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w400,
                        fontSize: 16.sp,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                ],

                16.sbH,

                /// Save Beneficiary Name Input
                ValueListenableBuilder(
                  valueListenable: model.saveBeneficiary,
                  builder: (context, save, _) => Visibility(
                    visible: save,
                    child: Input(
                      hintText: "Beneficiary Name",
                      onChanged: model.setBeneficiaryName,
                    ),
                  ),
                ),

                16.sbH,

                Row(
                  children: [
                    Checkbox(
                      value: model.saveBeneficiary.value,
                      onChanged: (v) =>
                          model.saveBeneficiary.value = v ?? false,
                    ),
                    8.sbW,
                    const Text("Save as Beneficiary"),
                  ],
                ),

                32.sbH,

                UiButton(
                  text: "Continue",
                  onPressed: model.isValidInputs
                      ? () {
                          model.save();
                          Navigator.pushNamed(
                            context,
                            Routes.reviewDataPageRoute,
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

