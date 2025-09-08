import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';

class SelectDataVariationBottomSheet extends StatefulWidget {
  final List<DataPlan> plans;
  final Function(String)? onTap;
  final String? old;

  const SelectDataVariationBottomSheet({
    Key? key,
    required this.plans,
    this.onTap,
    this.old,
  }) : super(key: key);

  @override
  State<SelectDataVariationBottomSheet> createState() =>
      _SelectDataVariationBottomSheetState();
}

class _SelectDataVariationBottomSheetState
    extends State<SelectDataVariationBottomSheet> {
  late ValueNotifier<String?> selectedPlanId;

  @override
  void initState() {
    super.initState();
    selectedPlanId = ValueNotifier(widget.old);
  }

  // Helper method to extract validity period
  String _getValidityPeriod(DataPlan plan) {
    if (plan.validityPeriod == null || plan.validityPeriod!.isEmpty) {
      return "N/A";
    }
    return plan.validityPeriod!;
  }

  // Helper method to format price with NGN
  String _formatPrice(DataPlan plan) {
    if (plan.servicePrice == null) return "NGN 0";
    return "NGN ${plan.servicePrice}";
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              8.sbH,
              Align(
                alignment: Alignment.centerLeft,
                child: AutoSizeText(
                  "Select Data Plan",
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.bgContrast,
                    fontWeight: FontWeight.w700,
                    fontSize: 24.sp,
                  ),
                ),
              ),
              24.sbH,

              // List of plans
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.plans.length,
                  itemBuilder: (context, index) {
                    final plan = widget.plans[index];
                    final id = plan.serviceId.toString();

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        selectedPlanId.value = id;
                        widget.onTap?.call(id);
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.dataValue ??
                                        plan.serviceName ??
                                        "Unknown Plan",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.bgContrast,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                  4.sbH,
                                  Text(
                                    "${_getValidityPeriod(plan)} - ${_formatPrice(plan)}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.textLight,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: selectedPlanId,
                              builder: (context, selectedId, _) =>
                                  selectedId == id
                                      ? SvgPicture.asset('radio-a'.svg)
                                      : SvgPicture.asset('radio'.svg),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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

void showSelectDataBottomSheet(
  BuildContext context, {
  required List<DataPlan> plans,
  Function(String)? onTap,
  String? old,
}) {
  showModalBottomSheet(
    enableDrag: true,
    isDismissible: true,
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return SelectDataVariationBottomSheet(
        plans: plans,
        onTap: onTap,
        old: old,
      );
    },
  );
}

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';

// class SelectDataVariationBottomSheet extends StatefulWidget {
//   final List<DataPlan> plans;
//   final Function(String)? onTap;
//   final String? old;

//   const SelectDataVariationBottomSheet({
//     Key? key,
//     required this.plans,
//     this.onTap,
//     this.old,
//   }) : super(key: key);

//   @override
//   State<SelectDataVariationBottomSheet> createState() =>
//       _SelectDataVariationBottomSheetState();
// }

// class _SelectDataVariationBottomSheetState
//     extends State<SelectDataVariationBottomSheet> {
//   late ValueNotifier<String?> selectedPlanId;

//   @override
//   void initState() {
//     super.initState();
//     selectedPlanId = ValueNotifier(widget.old);
//   }

//   // Helper method to get validity period
//   String _getValidityPeriod(DataPlan plan) {
//     // Return the validity period if it exists, otherwise show "Not specified"
//     if (plan.validityPeriod != null && plan.validityPeriod!.isNotEmpty) {
//       return plan.validityPeriod!;
//     }
//     return "Not specified";
//   }

//   // Helper method to format price with NGN
//   String _formatPrice(DataPlan plan) {
//     return "NGN ${plan.servicePrice}";
//   }

//   // Helper method to get display name for the plan
//   String _getPlanDisplayName(DataPlan plan) {
//     if (plan.dataValue != null && plan.dataValue!.isNotEmpty) {
//       return plan.dataValue!;
//     }
//     if (plan.serviceName != null && plan.serviceName!.isNotEmpty) {
//       return plan.serviceName!;
//     }
//     return "Unknown Plan";
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//         topLeft: Radius.circular(20),
//         topRight: Radius.circular(20),
//       ),
//       child: Container(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//         ),
//         color: Colors.white,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               8.sbH,
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: AutoSizeText(
//                   "Select Data Plan",
//                   style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.bgContrast,
//                     fontWeight: FontWeight.w700,
//                     fontSize: 24.sp,
//                   ),
//                 ),
//               ),
//               24.sbH,

//               // List of plans
//               ConstrainedBox(
//                 constraints: BoxConstraints(
//                   maxHeight: MediaQuery.of(context).size.height * 0.6,
//                 ),
//                 child: ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: widget.plans.length,
//                   itemBuilder: (context, index) {
//                     final plan = widget.plans[index];
//                     final id = plan.serviceId.toString();

//                     return GestureDetector(
//                       behavior: HitTestBehavior.opaque,
//                       onTap: () {
//                         selectedPlanId.value = id;
//                         widget.onTap?.call(id);
//                         Navigator.pop(context);
//                       },
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(vertical: 12.h),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     _getPlanDisplayName(plan),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: GoogleFonts.plusJakartaSans(
//                                       color: AppColors.bgContrast,
//                                       fontWeight: FontWeight.w600,
//                                       fontSize: 16.sp,
//                                     ),
//                                   ),
//                                   4.sbH,
//                                   Text(
//                                     "${_getValidityPeriod(plan)} • ${_formatPrice(plan)}",
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: GoogleFonts.plusJakartaSans(
//                                       color: AppColors.textLight,
//                                       fontWeight: FontWeight.w400,
//                                       fontSize: 14.sp,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             ValueListenableBuilder(
//                               valueListenable: selectedPlanId,
//                               builder: (context, selectedId, _) =>
//                                   selectedId == id
//                                       ? SvgPicture.asset('radio-a'.svg)
//                                       : SvgPicture.asset('radio'.svg),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),

//               32.sbH,
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// void showSelectDataBottomSheet(
//   BuildContext context, {
//   required List<DataPlan> plans,
//   Function(String)? onTap,
//   String? old,
// }) {
//   showModalBottomSheet(
//     enableDrag: true,
//     isDismissible: true,
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (context) {
//       return SelectDataVariationBottomSheet(
//         plans: plans,
//         onTap: onTap,
//         old: old,
//       );
//     },
//   );
// }
