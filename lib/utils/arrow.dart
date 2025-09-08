// Custom arrow widget
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';


enum ArrowDirection { up, down }

class TransactionItem extends StatelessWidget {
  final String title;
  final num amount;
  final String date;
  final bool isCredit;
  final bool showArrow;
  final ArrowDirection? arrowDirection;

  const TransactionItem({
    super.key,
    required this.title,
    required this.amount,
    required this.date,
    required this.isCredit,
    this.showArrow = false,
    this.arrowDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ✅ Add arrow icon on the left
          if (showArrow) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCredit ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                arrowDirection == ArrowDirection.down 
                  ? Icons.arrow_downward 
                  : Icons.arrow_upward,
                color: isCredit ? Colors.green : Colors.red,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
          ],
          
          // Transaction details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, 
                    fontSize: 16
                  )
                ),
                Text(
                  date,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: AppColors.textLight
                  )
                ),
              ],
            ),
          ),
          
          // Amount with arrow on the right
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${isCredit ? "+" : "-"}\$${amount.toStringAsFixed(2)}",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: isCredit ? Colors.green : Colors.red,
                ),
              ),
              // ✅ Arrow on the right side
              if (showArrow) ...[
                const SizedBox(width: 8),
                Icon(
                  arrowDirection == ArrowDirection.down 
                    ? Icons.south_east 
                    : Icons.north_east,
                  color: isCredit ? Colors.green : Colors.red,
                  size: 16,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}