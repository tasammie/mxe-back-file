import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';

class CryptoWalletUIHelper {
  static String calculateTransactionCharge(String amountText, double chargeRate) {
    double amount = double.tryParse(amountText) ?? 0.0;
    double charge = amount * chargeRate;
    return charge.toStringAsFixed(2);
  }

  static void updateNairaEquivalent({
    required TextEditingController sendAmountController,
    required TextEditingController receiveAmountController,
    required double currentRate,
  }) {
    if (sendAmountController.text.isNotEmpty) {
      final amount = double.tryParse(sendAmountController.text) ?? 0.0;
      final converted = amount * currentRate;
      receiveAmountController.text = converted.toStringAsFixed(2);
    } else {
      receiveAmountController.text = "0.0";
    }
  }

  static void showCurrencySelectionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Swap to", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.green),
                ),
                child: Center(child: SvgPicture.asset('ngn'.svg)),
              ),
              title: const Text("Nigerian Naira"),
              subtitle: const Text("NGN"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  static void processSwap({
    required BuildContext context,
    required CryptoWalletViewModel model,
    required TextEditingController sendAmountController,
    required TextEditingController receiveAmountController,
    required String selectedSendCryptoSymbol,
    required String selectedReceiveCurrency,
    required String transactionCharge,
    required VoidCallback onConfirmed,
  }) {
    if (sendAmountController.text.isEmpty || double.parse(sendAmountController.text) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount to swap")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Swap"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Send: ${sendAmountController.text} ${selectedSendCryptoSymbol.toUpperCase()}"),
            const SizedBox(height: 8),
            Text("Receive: ${receiveAmountController.text} $selectedReceiveCurrency"),
            const SizedBox(height: 8),
            Text("Transaction Charge: NGN $transactionCharge"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirmed();
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  // static Future<void> executeSwap({
  //   required BuildContext context,
  //   required CryptoWalletViewModel model,
  //   required double amount,
  //   required String symbol,
  //   required VoidCallback onSuccess,
  // }) async {
  //   try {
  //     await model.swapCrypto(
  //       amount: amount,
  //       currency: symbol.toLowerCase(),
  //       userId: model.userService.userCredentials.value.quidaxUserId ?? "",
  //       accountName: "User Name",
  //       bankName: "User Bank",
  //       accountNumber: "1234567890",
  //       beneficiaryBankCode: "123456",
  //       refundAddress: "",
  //     );

  //     onSuccess();
  //   } catch (e) {
  //     ScaffoldMessenger.of(context)
  //         .showSnackBar(SnackBar(content: Text("Error processing swap: $e")));
  //   }
  // }

  static Widget buildMarketWatchlist(BuildContext context, CryptoMarketViewModel model) {
    return Column(
      children: model.marketPrices.take(5).map((crypto) {
        return GestureDetector(
          onTap: () => Navigator.pushNamed(
            context, Routes.currencyViewPageRoute, arguments: crypto),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.network(crypto["image"],
                        width: 40,
                        height: 40,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(crypto["name"], style: AppTextStyle.labelMdBold),
                        const SizedBox(height: 8),
                        Text(crypto["symbol"].toUpperCase(),
                            style: AppTextStyle.labelXsRegular),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("\$${crypto["currentPrice"].toStringAsFixed(2)}",
                        style: AppTextStyle.labelMdBold),
                    Text(
                      "${crypto["percentageChange24h"].toStringAsFixed(2)}%",
                      style: TextStyle(
                        color: crypto["percentageChange24h"] >= 0
                            ? Colors.green
                            : Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  static Widget buildInfoCards() {
    List<String> infos = [
      'Investing 101: Investing Strategies',
      'Decentralized Applications (DApps) - How it works',
    ];

    return Row(
      children: infos
          .map((e) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.subtleAccent,
                  ),
                  child: Column(
                    children: [
                      Text(e, style: AppTextStyle.labelXsBold),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.moderateBlue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_forward, color: AppColors.white),
                        ),
                      )
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}
