import 'dart:math';
import 'dart:ui';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/constant/palette.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/cards/card.vm.dart';
import 'package:mxe_mobile/ui/cards/widgets/more-actions-bottomsheet.dart';
import 'package:mxe_mobile/ui/cards/widgets/new-card-widget.dart';
import 'package:mxe_mobile/ui/cards/widgets/transactionDetails.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/dual-action-sheet.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class CardPage extends StatefulWidget {
  const CardPage({super.key});

  @override
  State<CardPage> createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<CardViewModel>(
      onModelReady: (model) async {
        await _initializeCardData(model);
      },
      builder: (context, model, child) {
        final hasCard = _hasCard();

        return Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: customAppBar("",
              bgColor: AppColors.bgColor, showBackButton: false),
          body: hasCard ? ManageCardPage(model: model) : const NewCardWidget(),
        );
      },
    );
  }

  bool _hasCard() {
    return (appCache.cachedCardId?.isNotEmpty ?? false) ||
        (appCache.cardModel?.value?.cardNumber?.isNotEmpty ?? false);
  }

  bool _hasVirtualAccount() {
    // Check if user has virtual account but no card
    // Note: This would need to be implemented based on your user model structure
    return false; // Placeholder - implement based on your user data structure
  }

  Future<void> _initializeCardData(CardViewModel model) async {
    final hasExistingCard = appCache.cachedCardId?.isNotEmpty ?? false;
    final hasVirtualAccount = _hasVirtualAccount();

    if (hasExistingCard) {
      await Future.wait([
        model.getUserCardDetails(null),
        model.getCardTransactionHistory(),
      ]);
    } else {
      // Try to get card details even if no cached card ID
      await model.getUserCardDetails(null);

      // If we still don't have a card after trying to fetch,
      // and user has virtual account, show create card option
      if (appCache.cardModel?.value != null) {
        await model.getCardTransactionHistory();
      } else if (hasVirtualAccount) {
        debugPrint(
            "ℹ️ User has virtual account but no virtual card. Showing create card option.");
      }
    }
  }
}

class ManageCardPage extends StatefulWidget {
  final CardViewModel model;

  const ManageCardPage({super.key, required this.model});

  @override
  State<ManageCardPage> createState() => _ManageCardPageState();
}

class _ManageCardPageState extends State<ManageCardPage> {
  final ValueNotifier<bool> _cardVisibility = ValueNotifier(false);

  @override
  void dispose() {
    _cardVisibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header("Virtual Card", usePadding: false),
              32.sbH,
              _buildCardSection(),
              16.sbH,
              _buildActionButtons(),
              16.sbH,
              _buildTransactionsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardSection() {
    return ValueListenableBuilder(
      valueListenable: appCache.cardModel ?? ValueNotifier(null),
      builder: (context, card, _) {
        return card != null
            ? _CardDisplay(
                card: card,
                visibility: _cardVisibility,
                onUnfreeze: () => _handleUnfreeze(),
              )
            : _CardSkeleton();
      },
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          title: "Topup",
          icon: 'card-topup',
          onTap: () =>
              Navigator.pushNamed(context, Routes.fundVirtualCardPageRoute),
        ),
        _ActionButton(
          title: "Withdraw",
          icon: 'card-withdraw',
          onTap: () => Navigator.pushNamed(
              context, Routes.withdrawFromVirtualCardPageRoute),
        ),
        _ActionButton(
          title: "More",
          icon: 'card-more',
          onTap: () => cardMoreBottomSheet(context, cardModel: widget.model),
        ),
      ],
    );
  }

  Widget _buildTransactionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeText(
          "Transactions",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
            color: AppColors.bgContrast,
          ),
        ),
        16.sbH,
        ValueListenableBuilder<List<Map<String, dynamic>>>(
          valueListenable: widget.model.transactions,
          builder: (context, transactions, _) {
            return transactions.isEmpty
                ? _TransactionsSkeleton()
                : _TransactionsList(transactions: transactions);
          },
        ),
      ],
    );
  }

  void _handleUnfreeze() {
    dualActionSheets(
      context,
      onTap: () => widget.model.unfreezeCard(shouldPop: false),
      title: "Unfreeze Card?",
      actionTitle: "Unfreeze",
      subTitle: "Do you want to unfreeze this card?",
    );
  }
}

// Card Display Widget
class _CardDisplay extends StatelessWidget {
  final dynamic card;
  final ValueNotifier<bool> visibility;
  final VoidCallback onUnfreeze;

  const _CardDisplay({
    required this.card,
    required this.visibility,
    required this.onUnfreeze,
  });

  @override
  Widget build(BuildContext context) {
    final isFrozen = _isCardFrozen();

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        children: [
          _buildCardBackground(),
          _buildCardContent(isFrozen),
          if (isFrozen) _buildUnfreezeOverlay(),
        ],
      ),
    );
  }

  Widget _buildCardBackground() {
    return SvgPicture.asset(
      'test-card'.svg,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.fill,
      color: _getCardColor(),
    );
  }

  Widget _buildCardContent(bool isFrozen) {
    return Stack(
      children: [
        // Map background
        Blur(
          blur: isFrozen,
          child: Center(
            child:
                SvgPicture.asset('cardmap'.svg, color: white.withOpacity(0.3)),
          ),
        ),
        // MasterCard logo
        Positioned(
          right: 20,
          bottom: 20,
          child: Blur(
            blur: isFrozen,
            child: SvgPicture.asset('mastercard-logo'.svg),
          ),
        ),
        // Card details
        _buildCardDetails(isFrozen),
        // Visibility toggle
        _buildVisibilityToggle(isFrozen),
      ],
    );
  }

  Widget _buildCardDetails(bool isFrozen) {
    return Positioned(
      left: 24,
      top: 30,
      right: 24,
      bottom: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Balance
              Blur(
                blur: isFrozen,
                child: AutoSizeText(
                  "\$${card.availableBalance?.toStringAsFixed(2) ?? "0.00"}",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 32.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
              20.sbH,
              // Card Number
              ValueListenableBuilder(
                valueListenable: visibility,
                builder: (context, show, _) => Blur(
                  blur: isFrozen,
                  child: AutoSizeText(
                    show ? _getFormattedCardNumber() : _getMaskedCardNumber(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              16.sbH,
              // Expiry
              Blur(
                blur: isFrozen,
                child: AutoSizeText(
                  "Exp ${card.expiration ?? "MM/YY"}",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          // Cardholder name
          Blur(
            blur: isFrozen,
            child: AutoSizeText(
              card.nameOncard ?? "CARDHOLDER",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500,
                fontSize: 18.sp,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisibilityToggle(bool isFrozen) {
    return Positioned(
      right: 24,
      top: 60,
      child: ValueListenableBuilder(
        valueListenable: visibility,
        builder: (context, show, _) => GestureDetector(
          onTap: () => visibility.value = !visibility.value,
          child: Blur(
            blur: isFrozen,
            child: SvgPicture.asset(
              (show ? 'visible-icon' : 'invisible-icon').svg,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnfreezeOverlay() {
    return Positioned.fill(
      child: Container(
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: onUnfreeze,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.subtleAccent,
            ),
            child: Text(
              'Unfreeze',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
                color: AppColors.moderateBlue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isCardFrozen() {
    return card.status?.toLowerCase().contains('suspended') ?? false;
  }

  Color _getCardColor() {
    try {
      return Color(int.parse(
        card.cardColor?.replaceFirst("#", "").padLeft(8, 'ff') ?? "ff000000",
        radix: 16,
      ));
    } catch (e) {
      return const Color(0xff000000);
    }
  }

  String _getFormattedCardNumber() {
    final cardNumber = card.cardNumber ?? "1234567890123456";
    if (cardNumber.length >= 16) {
      return "${cardNumber.substring(0, 4)} ${cardNumber.substring(4, 8)} ${cardNumber.substring(8, 12)} ${cardNumber.substring(12, 16)}";
    }
    return cardNumber;
  }
  // String _getFormattedCardNumber() {
  //   final cardNumber = card.cardNumber ?? "";
  //   return cardNumber
  //       .replaceAllMapped(RegExp(r".{1,4}"), (match) => "${match.group(0)} ")
  //       .trim();
  // }

  String _getMaskedCardNumber() {
    final cardNumber = card.cardNumber;
    if (cardNumber == null || cardNumber.length < 4)
      return "•••• •••• •••• ••••";
    return "•••• •••• •••• ${cardNumber.substring(cardNumber.length - 4)}";
  }
}

// Card Skeleton
class _CardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.grey[300]!, Colors.grey[100]!, Colors.grey[300]!],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

// Action Button
class _ActionButton extends StatelessWidget {
  final String title;
  final String icon;
  final VoidCallback onTap;

  const _ActionButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.subtleAccent,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(icon.svg),
            8.sbW,
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Transactions Skeleton
class _TransactionsSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (index) => _TransactionSkeletonItem()),
    );
  }
}

class _TransactionSkeletonItem extends StatelessWidget {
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
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          12.sbW,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                6.sbH,
                Container(
                  width: 80,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

// Transactions List
class _TransactionsList extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;

  const _TransactionsList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        return _TransactionItem(transaction: transaction);
      },
    );
  }
}

// Transaction Item
class _TransactionItem extends StatelessWidget {
  final Map<String, dynamic> transaction;

  const _TransactionItem({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = _isCredit();
    final amount = transaction['transactionAmount'] ?? 0;
    final title = transaction['merchantName'] ?? 'Unknown';
    final date = _formatDate(transaction['transactionTime'] ?? '');

    return GestureDetector(
      onTap: () => showTransactionDetails(context, transaction),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              isCredit ? Icons.south_west : Icons.north_east,
              color: isCredit ? Colors.green : Colors.red,
              size: 18,
            ),
            12.sbW,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  4.sbH,
                  Text(
                    date,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "${isCredit ? "+" : "-"}\$${amount.toStringAsFixed(2)}",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: isCredit ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isCredit() {
    return (transaction['transactionType'] ?? '')
        .toString()
        .toLowerCase()
        .contains('funding');
  }

  String _formatDate(String dateString) {
    try {
      DateTime dateTime = DateTime.parse(dateString);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } catch (e) {
      return dateString;
    }
  }
}

// Blur Effect (Unchanged)
class Blur extends StatelessWidget {
  final Widget child;
  final bool blur;

  const Blur({super.key, required this.child, this.blur = false});

  @override
  Widget build(BuildContext context) {
    return blur
        ? Stack(
            children: [
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: child,
              ),
              Positioned.fill(
                child: CustomPaint(painter: DotsPainter()),
              ),
            ],
          )
        : child;
  }
}

class DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final random = Random(42);

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 2 + 0.5;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
