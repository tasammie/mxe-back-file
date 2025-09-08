// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/ui/home/deposit/add-card/share-bottomsheet.dart';
// import 'package:mxe_mobile/ui/home/deposit/add-card/transactionModel.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';

// class TransactionDetails extends StatelessWidget {
//   final TransactionModel transaction;

//   const TransactionDetails({super.key, required this.transaction});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgColor,
//       appBar: customAppBar("", bgColor: AppColors.bgColor),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             32.sbH,
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16),
//               child: Material(
//                 borderRadius: BorderRadius.circular(12),
//                 elevation: 2,
//                 child: Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                       color: AppColors.white,
//                       borderRadius: BorderRadius.circular(12)),
//                   child: Column(
//                     children: [
//                       32.sbH,
//                       SvgPicture.asset('mxe'.svg),
//                       24.sbH,
//                       AutoSizeText(
//                         "Transaction Amount",
//                         style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 18,
//                           color: AppColors.textLight,
//                         ),
//                       ),
//                       10.sbH,
//                       AutoSizeText(
//                         "NGN ${formatPrice(transaction.amount).substring(1)}",
//                         style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 24,
//                         ),
//                       ),
//                       24.sbH,
//                       AutoSizeText(
//                         transaction.dateTime,
//                         style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w400,
//                           fontSize: 14,
//                           color: AppColors.textLight,
//                         ),
//                       ),
//                       24.sbH,
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 16, vertical: 8),
//                         decoration: BoxDecoration(
//                           color: AppColors.successBg,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: AutoSizeText(
//                           transaction.status,
//                           style: GoogleFonts.plusJakartaSans(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 12,
//                             color: AppColors.success,
//                           ),
//                         ),
//                       ),
//                       24.sbH,
//                       Container(
//                           height: 2,
//                           width: double.infinity,
//                           color: AppColors.border),
//                       24.sbH,
//                       Row(
//                         children: [
//                           TransactionItem(
//                               title: "Transaction Type",
//                               value: transaction.transactionType),
//                           16.sbW,
//                           TransactionItem(
//                               title: "Ref Number",
//                               value: transaction.referenceNumber),
//                         ],
//                       ),
//                       16.sbH,
//                       Row(
//                         children: [
//                           TransactionItem(
//                               title: "Source", value: transaction.source),
//                           16.sbW,
//                           TransactionItem(
//                               title: "Details", value: transaction.details),
//                         ],
//                       ),
//                       32.sbH,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             32.sbH,
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   behavior: HitTestBehavior.opaque,
//                   onTap: () => shareBottomSheet(context),
//                   child: Column(
//                     children: [
//                       SvgPicture.asset('share'.svg),
//                       4.sbH,
//                       AutoSizeText(
//                         "Share Receipt",
//                         style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w400,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 24.sbW,
//                 GestureDetector(
//                   behavior: HitTestBehavior.opaque,
//                   onTap: () => shareBottomSheet(context),
//                   child: Column(
//                     children: [
//                       SvgPicture.asset('report'.svg),
//                       4.sbH,
//                       AutoSizeText(
//                         "Report an Issue",
//                         style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w400,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               ],
//             ),
//             32.sbH, // Add bottom padding
//           ],
//         ),
//       ),
//     );
//   }
// }

// class TransactionItem extends StatelessWidget {
//   final String title;
//   final String value;
//   const TransactionItem({super.key, required this.title, required this.value});

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           border: Border.all(color: AppColors.border, width: 2),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             AutoSizeText(
//               title,
//               style: GoogleFonts.plusJakartaSans(
//                 fontWeight: FontWeight.w400,
//                 fontSize: 12,
//                 color: AppColors.textLight,
//               ),
//             ),
//             8.sbH,
//             AutoSizeText(
//               value,
//               style: GoogleFonts.plusJakartaSans(
//                 fontWeight: FontWeight.w400,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/add-card/share-bottomsheet.dart';
import 'package:mxe_mobile/ui/home/deposit/add-card/transactionModel.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';

class TransactionDetails extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetails({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: customAppBar("", bgColor: AppColors.bgColor),
      body: SingleChildScrollView(
        child: Column(
          children: [
            32.sbH,
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Material(
                borderRadius: BorderRadius.circular(12),
                elevation: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      32.sbH,
                      SvgPicture.asset('mxe'.svg),
                      24.sbH,
                      AutoSizeText(
                        "Transaction Amount",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppColors.textLight,
                        ),
                      ),
                      10.sbH,
                      AutoSizeText(
                        "NGN ${formatPrice(transaction.amount).substring(1)}",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                        ),
                      ),
                      24.sbH,
                      AutoSizeText(
                        transaction.dateTime,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                      24.sbH,
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AutoSizeText(
                          transaction.status,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      24.sbH,
                      Container(
                          height: 2,
                          width: double.infinity,
                          color: AppColors.border),
                      24.sbH,
                      Row(
                        children: [
                          TransactionItem(
                              title: "Transaction Type",
                              value: transaction.transactionType),
                          16.sbW,
                          TransactionItem(
                              title: "Ref Number",
                              value: transaction.referenceNumber),
                        ],
                      ),
                      16.sbH,
                      Row(
                        children: [
                          TransactionItem(
                              title: "Source", value: transaction.source),
                          16.sbW,
                          TransactionItem(
                              title: "Details", value: transaction.details),
                        ],
                      ),
                      32.sbH,
                    ],
                  ),
                ),
              ),
            ),
            32.sbH,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // GestureDetector(
                //   behavior: HitTestBehavior.opaque,
                //   onTap: () => shareBottomSheet(context),
                //   child: Column(
                //     children: [
                //       SvgPicture.asset('share'.svg),
                //       4.sbH,
                //       AutoSizeText(
                //         "Share Receipt",
                //         style: GoogleFonts.plusJakartaSans(
                //           fontWeight: FontWeight.w400,
                //           fontSize: 16,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => shareBottomSheet(
                      context, transaction), // Pass transaction
                  child: Column(
                    children: [
                      SvgPicture.asset('share'.svg),
                      4.sbH,
                      AutoSizeText(
                        "Share Receipt",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                24.sbW,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pushNamed(context,
                      Routes.helpAndSupportPageRoute), 
                  child: Column(
                    children: [
                      SvgPicture.asset('report'.svg),
                      4.sbH,
                      AutoSizeText(
                        "Report an Issue",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
                // GestureDetector(
                //   behavior: HitTestBehavior.opaque,
                //   onTap: () => shareBottomSheet(context),
                //   child: Column(
                //     children: [
                //       SvgPicture.asset('report'.svg),
                //       4.sbH,
                //       AutoSizeText(
                //         "Report an Issue",
                //         style: GoogleFonts.plusJakartaSans(
                //           fontWeight: FontWeight.w400,
                //           fontSize: 16,
                //         ),
                //       ),
                //     ],
                //   ),
                // )
              ],
            ),
            32.sbH, // Add bottom padding
          ],
        ),
      ),
    );
  }
}

class TransactionItem extends StatelessWidget {
  final String title;
  final String value;
  const TransactionItem({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AutoSizeText(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w400,
                fontSize: 12,
                color: AppColors.textLight,
              ),
            ),
            8.sbH,
            AutoSizeText(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
