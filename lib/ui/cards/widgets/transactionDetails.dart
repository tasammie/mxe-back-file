import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class TransactionDetailsBottomSheet extends StatelessWidget {
  final Map<String, dynamic> transaction;

  const TransactionDetailsBottomSheet({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = (transaction['transactionType'] ?? '')
        .toString()
        .toLowerCase()
        .contains('funding');

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
      child: Container(
        color: AppColors.bgColor,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              24.sbH,

              // Success icon and status
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCredit ? Colors.green : Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCredit ? Icons.check : Icons.arrow_upward,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              16.sbH,

              // Date and time
              Text(
                _formatDateTime(transaction['transactionTime'] ?? ''),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.sp,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w400,
                ),
              ),
              24.sbH,

              // Transaction details
              _buildDetailRow(
                "Transaction source",
                transaction['merchantName'] ?? 'Unknown',
              ),
              16.sbH,
              _buildDetailRow(
                "Amount",
                "${isCredit ? '+' : '-'}\$${(transaction['transactionAmount'] ?? 0).toStringAsFixed(2)}",
                amountColor: isCredit ? Colors.green : Colors.red,
              ),
              16.sbH,
              _buildDetailRow(
                "Transaction ID",
                transaction['id']?.toString() ?? 'N/A',
                showCopy: true,
              ),
              32.sbH,

              // Report problem button
              Container(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle report problem
                    Navigator.pop(context);
                    showCustomToast("Report submitted successfully");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Report a problem",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? amountColor,
    bool showCopy = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.sp,
            color: AppColors.textLight,
            fontWeight: FontWeight.w400,
          ),
        ),
        8.sbW,
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.sp,
                    color: amountColor ?? AppColors.bgContrast,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              if (showCopy) ...[
                8.sbW,
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: value));
                    showCustomToast("Transaction ID copied");
                  },
                  child: Icon(
                    Icons.copy,
                    size: 16,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatDateTime(String dateString) {
    try {
      DateTime dateTime = DateTime.parse(dateString);
      // Format: "16 November, 2023 - 9:18 PM"
      const months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];

      String month = months[dateTime.month - 1];
      String hour = dateTime.hour > 12
          ? (dateTime.hour - 12).toString()
          : dateTime.hour.toString();
      String amPm = dateTime.hour >= 12 ? 'PM' : 'AM';
      if (dateTime.hour == 0) hour = '12';

      return "${dateTime.day} $month, ${dateTime.year} - $hour:${dateTime.minute.toString().padLeft(2, '0')} $amPm";
    } catch (e) {
      return dateString;
    }
  }
}

// Function to show the bottom sheet
void showTransactionDetails(
    BuildContext context, Map<String, dynamic> transaction) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        TransactionDetailsBottomSheet(transaction: transaction),
  );
}
