// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';

// class SelectElectricityProviderBottomSheet extends StatefulWidget {
//   Function(ElectricityProviderEnum)? onTap;
//   ElectricityProviderEnum? old;
//   SelectElectricityProviderBottomSheet({Key? key, this.onTap, this.old})
//       : super(key: key);

//   @override
//   State<SelectElectricityProviderBottomSheet> createState() =>
//       _SelectElectricityProviderBottomSheetState();
// }

// class _SelectElectricityProviderBottomSheetState
//     extends State<SelectElectricityProviderBottomSheet> {
//   ValueNotifier<ElectricityProviderEnum?> currency = ValueNotifier(null);
//   @override
//   void initState() {
//     super.initState();
//     if (widget.old != null) {
//       currency = ValueNotifier(widget.old!);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20), topRight: Radius.circular(20)),
//       child: Container(
//         padding: EdgeInsets.only(
//             // right: 20,
//             // left: 20,
//             bottom: MediaQuery.of(context).viewInsets.bottom),
//         color: Colors.white,
//         // height: 500,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               8.0.sbH,
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: AutoSizeText(
//                   "Select Provider",
//                   style: GoogleFonts.plusJakartaSans(
//                       color: AppColors.bgContrast,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 24.sp),
//                 ),
//               ),
//               24.0.sbH,
//               ...ElectricityProviderEnum.values
//                   .map((e) => GestureDetector(
//                         behavior: HitTestBehavior.opaque,
//                         onTap: () {
//                           currency.value = e;
//                           widget.onTap!(currency.value!);
//                           Navigator.pop(context);
//                         },
//                         child: Padding(
//                           padding: EdgeInsets.symmetric(vertical: 12.h),
//                           child: Row(
//                             children: [
//                               Image.asset(
//                                 "electricity/${e.image}".png,
//                                 width: 53,
//                                 height: 53,
//                               ),
//                               16.sbW,
//                               Text(
//                                 e.title ?? "",
//                                 style: GoogleFonts.plusJakartaSans(
//                                     color: AppColors.bgContrast,
//                                     fontWeight: FontWeight.w400,
//                                     fontSize: 16.sp),
//                               ),
//                               Spacer(),
//                               ValueListenableBuilder(
//                                   valueListenable: currency,
//                                   builder: (context, currency_, _) =>
//                                       currency_ == e
//                                           ? SvgPicture.asset('radio-a'.svg)
//                                           : SvgPicture.asset('radio'.svg))
//                             ],
//                           ),
//                         ),
//                       ))
//                   .toList(),
//               32.sbH,
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// showElectricityProviderBottomSheet(BuildContext context,
//     {Function(ElectricityProviderEnum)? onTap, ElectricityProviderEnum? old}) {
//   showModalBottomSheet(
//       enableDrag: true,
//       isDismissible: true,
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return SelectElectricityProviderBottomSheet(
//           onTap: onTap,
//           old: old,
//         );
//       });
// }

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';

// class SelectElectricityProviderBottomSheet extends StatefulWidget {
//   final Function(ElectricityProviderEnum)? onTap;
//   final Function(BillService)? onProviderTap;
//   final ElectricityProviderEnum? old;
//   final List<BillService> providers;

//   const SelectElectricityProviderBottomSheet({
//     Key? key,
//     this.onTap,
//     this.onProviderTap,
//     this.old,
//     this.providers = const [],
//   }) : super(key: key);

//   @override
//   State<SelectElectricityProviderBottomSheet> createState() =>
//       _SelectElectricityProviderBottomSheetState();
// }

// class _SelectElectricityProviderBottomSheetState
//     extends State<SelectElectricityProviderBottomSheet> {
//   ValueNotifier<ElectricityProviderEnum?> selectedLegacy = ValueNotifier(null);
//   ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);

//   @override
//   void initState() {
//     super.initState();
//     if (widget.old != null) {
//       selectedLegacy.value = widget.old!;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20), topRight: Radius.circular(20)),
//       child: Container(
//         padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom),
//         color: Colors.white,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               8.0.sbH,
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: AutoSizeText(
//                   "Select Provider",
//                   style: GoogleFonts.plusJakartaSans(
//                       color: AppColors.bgContrast,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 24.sp),
//                 ),
//               ),
//               24.0.sbH,

//               // Show API providers if available
//               if (widget.providers.isNotEmpty) ...[
//                 ...widget.providers.map((provider) => _buildProviderTile(
//                   provider: provider,
//                   isSelected: selectedProvider.value?.id == provider.id,
//                   onTap: () {
//                     selectedProvider.value = provider;
//                     widget.onProviderTap?.call(provider);
//                     Navigator.pop(context);
//                   },
//                 )).toList(),
//               ] else ...[
//                 // Fallback to legacy providers if API providers not loaded
//                 ...ElectricityProviderEnum.values
//                     .map((e) => _buildLegacyProviderTile(
//                   provider: e,
//                   isSelected: selectedLegacy.value == e,
//                   onTap: () {
//                     selectedLegacy.value = e;
//                     widget.onTap?.call(e);
//                     Navigator.pop(context);
//                   },
//                 )).toList(),
//               ],

//               32.sbH,
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProviderTile({
//     required BillService provider,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: onTap,
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12.h),
//         child: Row(
//           children: [
//             // Try to find matching legacy provider for image
//             _buildProviderIcon(provider),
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
//             ValueListenableBuilder(
//               valueListenable: selectedProvider,
//               builder: (context, selected, _) => selected?.id == provider.id
//                   ? SvgPicture.asset('radio-a'.svg)
//                   : SvgPicture.asset('radio'.svg),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLegacyProviderTile({
//     required ElectricityProviderEnum provider,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: onTap,
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12.h),
//         child: Row(
//           children: [
//             Image.asset(
//               "electricity/${provider.image}".png,
//               width: 53,
//               height: 53,
//               errorBuilder: (context, error, stackTrace) =>
//                 Container(
//                   width: 53,
//                   height: 53,
//                   decoration: BoxDecoration(
//                     color: AppColors.border,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(Icons.flash_on, color: AppColors.moderateBlue),
//                 ),
//             ),
//             16.sbW,
//             Expanded(
//               child: Text(
//                 provider.title ?? "",
//                 style: GoogleFonts.plusJakartaSans(
//                     color: AppColors.bgContrast,
//                     fontWeight: FontWeight.w400,
//                     fontSize: 16.sp),
//               ),
//             ),
//             ValueListenableBuilder(
//               valueListenable: selectedLegacy,
//               builder: (context, selected, _) => selected == provider
//                   ? SvgPicture.asset('radio-a'.svg)
//                   : SvgPicture.asset('radio'.svg),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildProviderIcon(BillService provider) {
//     // Try to find matching legacy provider for image
//     try {
//       final matchingEnum = ElectricityProviderEnum.values.firstWhere(
//         (e) => e.title?.toLowerCase().contains(
//           provider.displayName.toLowerCase().split(' ').first
//         ) == true,
//       );

//       return Image.asset(
//         "electricity/${matchingEnum.image}".png,
//         width: 53,
//         height: 53,
//         errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
//       );
//     } catch (e) {
//       return _buildFallbackIcon();
//     }
//   }

//   Widget _buildFallbackIcon() {
//     return Container(
//       width: 53,
//       height: 53,
//       decoration: BoxDecoration(
//         color: AppColors.moderateBlue.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Icon(
//         Icons.flash_on,
//         color: AppColors.moderateBlue,
//         size: 24,
//       ),
//     );
//   }
// }

// showElectricityProviderBottomSheet(
//   BuildContext context, {
//   Function(ElectricityProviderEnum)? onTap,
//   Function(BillService)? onProviderTap,
//   ElectricityProviderEnum? old,
//   List<BillService> providers = const [],
// }) {
//   showModalBottomSheet(
//     enableDrag: true,
//     isDismissible: true,
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (context) {
//       return SelectElectricityProviderBottomSheet(
//         onTap: onTap,
//         onProviderTap: onProviderTap,
//         old: old,
//         providers: providers,
//       );
//     },
//   );
// }

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/enum/bills-enum.dart';
// import 'package:mxe_mobile/core/model/request/bills-request.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';

// class SelectElectricityProviderBottomSheet extends StatefulWidget {
//   final Function(ElectricityProviderEnum)? onTap;
//   final Function(BillService)? onProviderTap;
//   final ElectricityProviderEnum? old;
//   final List<BillService> providers;

//   const SelectElectricityProviderBottomSheet({
//     Key? key,
//     this.onTap,
//     this.onProviderTap,
//     this.old,
//     this.providers = const [],
//   }) : super(key: key);

//   @override
//   State<SelectElectricityProviderBottomSheet> createState() =>
//       _SelectElectricityProviderBottomSheetState();
// }

// class _SelectElectricityProviderBottomSheetState
//     extends State<SelectElectricityProviderBottomSheet> {
//   ValueNotifier<ElectricityProviderEnum?> selectedLegacy = ValueNotifier(null);
//   ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);

//   @override
//   void initState() {
//     super.initState();
//     if (widget.old != null) {
//       selectedLegacy.value = widget.old!;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//         topLeft: Radius.circular(20),
//         topRight: Radius.circular(20),
//       ),
//       child: Container(
//         color: Colors.white,
//         padding:
//             EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//         child: SafeArea(
//           child: Padding(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: AutoSizeText(
//                       "Select Provider",
//                       style: GoogleFonts.plusJakartaSans(
//                         color: AppColors.bgContrast,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 24.sp,
//                       ),
//                     ),
//                   ),
//                   24.sbH,
//                   ..._buildProviderList(),
//                   32.sbH,
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   List<Widget> _buildProviderList() {
//     if (widget.providers.isNotEmpty) {
//       return widget.providers.map((provider) {
//         return _buildProviderTile(
//           provider: provider,
//           isSelected: selectedProvider.value?.id == provider.id,
//           onTap: () {
//             selectedProvider.value = provider;
//             widget.onProviderTap?.call(provider);
//             Navigator.pop(context);
//           },
//         );
//       }).toList();
//     } else {
//       return ElectricityProviderEnum.values.map((e) {
//         return _buildLegacyProviderTile(
//           provider: e,
//           isSelected: selectedLegacy.value == e,
//           onTap: () {
//             selectedLegacy.value = e;
//             widget.onTap?.call(e);
//             Navigator.pop(context);
//           },
//         );
//       }).toList();
//     }
//   }

//   Widget _buildProviderTile({
//     required BillService provider,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: onTap,
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12.h),
//         child: Row(
//           children: [
//             _buildProviderIcon(provider),
//             16.sbW,
//             Expanded(
//               child: Text(
//                 provider.displayName,
//                 style: GoogleFonts.plusJakartaSans(
//                   color: AppColors.bgContrast,
//                   fontWeight: FontWeight.w400,
//                   fontSize: 16.sp,
//                 ),
//               ),
//             ),
//             ValueListenableBuilder(
//               valueListenable: selectedProvider,
//               builder: (context, selected, _) => selected?.id == provider.id
//                   ? SvgPicture.asset('radio-a'.svg)
//                   : SvgPicture.asset('radio'.svg),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLegacyProviderTile({
//     required ElectricityProviderEnum provider,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: onTap,
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12.h),
//         child: Row(
//           children: [
//             Image.asset(
//               "electricity/${provider.image}".png,
//               width: 53,
//               height: 53,
//               errorBuilder: (context, error, stackTrace) =>
//                   _buildFallbackIcon(),
//             ),
//             16.sbW,
//             Expanded(
//               child: Text(
//                 provider.title ?? "",
//                 style: GoogleFonts.plusJakartaSans(
//                   color: AppColors.bgContrast,
//                   fontWeight: FontWeight.w400,
//                   fontSize: 16.sp,
//                 ),
//               ),
//             ),
//             ValueListenableBuilder(
//               valueListenable: selectedLegacy,
//               builder: (context, selected, _) => selected == provider
//                   ? SvgPicture.asset('radio-a'.svg)
//                   : SvgPicture.asset('radio'.svg),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildProviderIcon(BillService provider) {
//     try {
//       final match = ElectricityProviderEnum.values.firstWhere(
//         (e) =>
//             e.title?.toLowerCase().contains(
//                   provider.displayName.toLowerCase().split(' ').first,
//                 ) ==
//             true,
//       );
//       return Image.asset(
//         "electricity/${match.image}".png,
//         width: 53,
//         height: 53,
//         errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
//       );
//     } catch (e) {
//       return _buildFallbackIcon();
//     }
//   }

//   Widget _buildFallbackIcon() {
//     return Container(
//       width: 53,
//       height: 53,
//       decoration: BoxDecoration(
//         color: AppColors.moderateBlue.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Icon(
//         Icons.flash_on,
//         color: AppColors.moderateBlue,
//         size: 24,
//       ),
//     );
//   }
// }

// void showElectricityProviderBottomSheet(
//   BuildContext context, {
//   Function(ElectricityProviderEnum)? onTap,
//   Function(BillService)? onProviderTap,
//   ElectricityProviderEnum? old,
//   List<BillService> providers = const [],
// }) {
//   showModalBottomSheet(
//     enableDrag: true,
//     isDismissible: true,
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (context) {
//       return SelectElectricityProviderBottomSheet(
//         onTap: onTap,
//         onProviderTap: onProviderTap,
//         old: old,
//         providers: providers,
//       );
//     },
//   );
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';

class SelectElectricityProviderBottomSheet extends StatefulWidget {
  final Function(ElectricityProviderEnum)? onTap;
  final Function(BillService)? onProviderTap;
  final ElectricityProviderEnum? old;
  final List<BillService> providers;

  const SelectElectricityProviderBottomSheet({
    Key? key,
    this.onTap,
    this.onProviderTap,
    this.old,
    this.providers = const [],
  }) : super(key: key);

  @override
  State<SelectElectricityProviderBottomSheet> createState() =>
      _SelectElectricityProviderBottomSheetState();
}

class _SelectElectricityProviderBottomSheetState
    extends State<SelectElectricityProviderBottomSheet> {
  ValueNotifier<ElectricityProviderEnum?> selectedLegacy = ValueNotifier(null);
  ValueNotifier<BillService?> selectedProvider = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    if (widget.old != null) {
      selectedLegacy.value = widget.old!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
      child: Container(
        color: Colors.white,
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AutoSizeText(
                      "Select Provider",
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.bgContrast,
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                      ),
                    ),
                  ),
                  24.sbH,
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ..._buildProviderList(),
                          32.sbH,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildProviderList() {
    if (widget.providers.isNotEmpty) {
      return widget.providers.map((provider) {
        return _buildProviderTile(
          provider: provider,
          isSelected: selectedProvider.value?.id == provider.id,
          onTap: () {
            selectedProvider.value = provider;
            widget.onProviderTap?.call(provider);
            Navigator.pop(context);
          },
        );
      }).toList();
    } else {
      return ElectricityProviderEnum.values.map((e) {
        return _buildLegacyProviderTile(
          provider: e,
          isSelected: selectedLegacy.value == e,
          onTap: () {
            selectedLegacy.value = e;
            widget.onTap?.call(e);
            Navigator.pop(context);
          },
        );
      }).toList();
    }
  }

  Widget _buildProviderTile({
    required BillService provider,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            _buildProviderIcon(provider),
            16.sbW,
            Expanded(
              child: Text(
                provider.displayName,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.bgContrast,
                  fontWeight: FontWeight.w400,
                  fontSize: 16.sp,
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: selectedProvider,
              builder: (context, selected, _) => selected?.id == provider.id
                  ? SvgPicture.asset('radio-a'.svg)
                  : SvgPicture.asset('radio'.svg),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegacyProviderTile({
    required ElectricityProviderEnum provider,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Image.asset(
              "electricity/${provider.image}".png,
              width: 53,
              height: 53,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallbackIcon(),
            ),
            16.sbW,
            Expanded(
              child: Text(
                provider.title ?? "",
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.bgContrast,
                  fontWeight: FontWeight.w400,
                  fontSize: 16.sp,
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: selectedLegacy,
              builder: (context, selected, _) => selected == provider
                  ? SvgPicture.asset('radio-a'.svg)
                  : SvgPicture.asset('radio'.svg),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderIcon(BillService provider) {
    try {
      final match = ElectricityProviderEnum.values.firstWhere(
        (e) =>
            e.title?.toLowerCase().contains(
                  provider.displayName.toLowerCase().split(' ').first,
                ) ==
            true,
      );
      return Image.asset(
        "electricity/${match.image}".png,
        width: 53,
        height: 53,
        errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
      );
    } catch (e) {
      return _buildFallbackIcon();
    }
  }

  Widget _buildFallbackIcon() {
    return Container(
      width: 53,
      height: 53,
      decoration: BoxDecoration(
        color: AppColors.moderateBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.flash_on,
        color: AppColors.moderateBlue,
        size: 24,
      ),
    );
  }
}

void showElectricityProviderBottomSheet(
  BuildContext context, {
  Function(ElectricityProviderEnum)? onTap,
  Function(BillService)? onProviderTap,
  ElectricityProviderEnum? old,
  List<BillService> providers = const [],
}) {
  showModalBottomSheet(
    enableDrag: true,
    isDismissible: true,
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return SelectElectricityProviderBottomSheet(
        onTap: onTap,
        onProviderTap: onProviderTap,
        old: old,
        providers: providers,
      );
    },
  );
}
