import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/enum/banks.dart';
import 'package:mxe_mobile/core/model/banks-response.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/bottomsheet-widgets.dart';

class SelectBankListBottomSheet extends StatefulWidget {
  final List<BankModel> list;
  final Function(BankModel)? onTap;
  final BankModel? old;
  final String? title;

  const SelectBankListBottomSheet({
    Key? key,
    this.onTap,
    this.old,
    this.title,
    required this.list,
  }) : super(key: key);

  @override
  State<SelectBankListBottomSheet> createState() =>
      _SelectBankListBottomSheetState();
}

class _SelectBankListBottomSheetState extends State<SelectBankListBottomSheet> {
  ValueNotifier<BankModel?> selectedBank = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    if (widget.old != null) {
      selectedBank.value = widget.old!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      child: Container(
        height: height(context) - 100,
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              12.sbH,
              const SheetHandle(),
              12.sbH,
              Align(
                alignment: Alignment.centerLeft,
                child: AutoSizeText(
                  widget.title ?? "Select Banks",
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.bgContrast,
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp),
                ),
              ),
              24.sbH,
              Expanded(
                child: ListView.builder(
                  itemCount: widget.list.length,
                  itemBuilder: (context, index) {
                    final bank = widget.list[index];
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        selectedBank.value = bank;
                        widget.onTap?.call(bank);
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // ClipRRect(
                                  //   borderRadius: BorderRadius.circular(18),
                                  //   child: SvgPicture.asset("bank-avatar".svg),
                                  // ),
                                  16.sbW,
                                  Flexible(
                                    child: AutoSizeText(
                                      bank.bankName ?? "Unknown Bank",
                                      style: GoogleFonts.plusJakartaSans(
                                          color: AppColors.bgContrast,
                                          fontWeight: FontWeight.w400,
                                          fontSize: 16.sp),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: selectedBank,
                              builder: (context, selected, _) =>
                                  selected == bank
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

void selectBankBottomSheet(
  BuildContext context, {
  required ValueNotifier<List<BankModel>> banksList,
  BankModel? old,
  Function(BankModel)? onTap,
}) {
  TextEditingController searchController = TextEditingController();
  List<BankModel> filteredBanks = banksList.value;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setModalState) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: SheetHandle()),
            const SizedBox(height: 15),
            Text(
              "Select Bank",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.bgContrast,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      'search'.svg,
                      width: 20,
                      height: 20,
                    ),
                  ),
                  hintText: 'Search banks...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (value) {
                  setModalState(() {
                    filteredBanks = banksList.value.where((bank) {
                      return (bank.bankName ?? '')
                          .toLowerCase()
                          .contains(value.toLowerCase());
                    }).toList();
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: filteredBanks.length,
                itemBuilder: (context, index) {
                  final bank = filteredBanks[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      onTap?.call(bank);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: SvgPicture.asset("bank-avatar".svg),
                                ),
                                const SizedBox(width: 16),
                                Flexible(
                                  child: Text(
                                    bank.bankName ?? "Unknown Bank",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.bgContrast,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SvgPicture.asset(
                            (old != null && old.bankCode == bank.bankCode)
                                ? 'radio-a'.svg
                                : 'radio'.svg,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// void selectBankBottomSheet(
//   BuildContext context, {
//   Function(BankModel)? onTap,
//   BankModel? old,
//   required ValueNotifier<List<BankModel>> banksList,
// }) {
//   // print("this is the number of banks:::: ${BankList.values.toList().length}");
//   // print("this is the list of banks:::::::::${banksList.value}");

//   showModalBottomSheet(
//     enableDrag: true,
//     isDismissible: true,
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (context) {
//       return ValueListenableBuilder<List<BankModel>>(
//         valueListenable: banksList,
//         builder: (context, list, _) {
//           debugPrint("Rendering Banks: ${list.length}");
//           return SelectBankListBottomSheet(
//             onTap: onTap,
//             old: old,
//             list: list,
//           );
//         },
//       );
//     },
//   );
// }
