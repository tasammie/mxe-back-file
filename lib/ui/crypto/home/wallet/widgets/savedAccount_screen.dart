import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';

class AccountSavedScreen extends StatelessWidget {
  final Map<String, dynamic> bankDetails;

  const AccountSavedScreen({Key? key, required this.bankDetails})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: customAppBar(
        "",
        bgColor: AppColors.bgColor,
        showBackButton: false, // Prevent going back
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success Icon
            Container(
              width: 80.w,
              height: 80.h,
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                color: Colors.green,
                size: 48.sp,
              ),
            ),

            SizedBox(height: 40.h),

            Text(
              'Withdrawal Account Saved',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.bgContrast,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 16.h),

            Text(
              'Your account has been added.', // ✅ Fix text
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textLight,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 40.h),

            // ✅ Show saved bank details
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Bank:',
                          style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textLight)),
                      Text(bankDetails['bank']?.bankName ?? '',
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Account:',
                          style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textLight)),
                      Text(bankDetails['accountNumber']?.toString() ?? '',
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Name:',
                          style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textLight)),
                      Text(bankDetails['accountName']?.toString() ?? '',
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 40.h),

            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: UiButton(
                text: "Continue",
                onPressed: () {
                  Navigator.pop(context, bankDetails); 
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
