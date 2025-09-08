

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/core/model/banks-response.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/paddings.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_step_indicator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/crypto_currency_withdrawal.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/crypto_currency_withdrawal.dart'
    as crypto_widget;

class ChooseAssetScreen extends StatefulWidget {
  final SwapViewModel viewModel;

  const ChooseAssetScreen({Key? key, required this.viewModel})
      : super(key: key);

  @override
  State<ChooseAssetScreen> createState() => _ChooseAssetScreenState();
}

class _ChooseAssetScreenState extends State<ChooseAssetScreen> {
  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar(
          "",
          bgColor: AppColors.bgColor,
          showBackButton: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                12.sbH,
                // FourStepProgressIndicator(currentStep: 0),
                FourStepProgressIndicator(
                    currentStep:
                        vm.currentStep + 1), // Convert 0-based to 1-based

                24.sbH,

                Container(
                  width: 393,
                  height: 260,
                  padding: AppPaddings.lA,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Crypto row (Send)
                      _buildCurrencyRow(
                        icon: vm.cryptoImageUrl.isNotEmpty
                            ? Image.network(
                                vm.cryptoImageUrl,
                                width: 24,
                                height: 24,
                                errorBuilder: (_, __, ___) => SvgPicture.asset(
                                  'bitcoin'.svg,
                                  width: 24,
                                  height: 24,
                                ),
                              )
                            : SvgPicture.asset(
                                'bitcoin'.svg,
                                width: 24,
                                height: 24,
                              ),
                        currency: vm.fromCurrency,
                        amount: vm.fromAmount.toStringAsFixed(8),
                        showChange: true,
                        onChangeTap: () => Navigator.pop(context),
                      ),
                      24.sbH,

                      const Align(
                        alignment: Alignment.topLeft,
                        child: Icon(Icons.swap_vert,
                            size: 32, color: AppColors.black),
                      ),
                      24.sbH,

                      // Receive row (NGN)
                      _buildCurrencyRow(
                        icon: SvgPicture.asset(
                          'ngn'.svg,
                          width: 24,
                          height: 24,
                        ),
                        currency: 'NGN',
                        amount: NumberFormat("#,##0.00", "en_US")
                            .format(vm.toAmount),
                      ),
                      24.sbH,

                      // === Withdrawal Method Select Box ===
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          showSelectCryptoCurrencyBottomSheet(
                            context,
                            title: "Withdraw to",
                            old: vm.withdrawalMethod == WithdrawalMethod.wallet
                                ? crypto_widget.Currency
                                    .ngn // ← This uses the Currency from the bottom sheet file
                                : null,
                            walletBalances: {}, // ← Add real balances if needed
                            onTap: (selectedCurrency) {
                              // User picked NGN wallet
                              setState(() {
                                vm.setWithdrawalMethod(WithdrawalMethod.wallet);
                              });
                            },

                            onAddBankAccount: () {
                              Navigator.pushNamed(
                                      context, Routes.addAccountPageRoute)
                                  .then((result) {
                                if (result != null && result is Map) {
                                  setState(() {
                                    vm.setWithdrawalMethod(
                                        WithdrawalMethod.bank);
                                    // ✅ Cast to Map<String, dynamic>
                                    vm.setBankAccount(
                                        BankAccountDetails.fromAddAccountResult(
                                            Map<String, dynamic>.from(result)));
                                  });
                                }
                              });
                            },
                          );
                        },
                        child: Container(
                          height: 48,
                          padding: AppPaddings.mH,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                vm.getWithdrawalMethodLabel(),
                                style: AppTextStyle.doc14,
                              ),
                              const Icon(Icons.keyboard_arrow_down,
                                  color: AppColors.grey),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                20.sbH,

                // Refund address
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: TextField(
                    onChanged: vm.setRefundAddress,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Refund address',
                    ),
                  ),
                ),

                16.sbH,

                // Rate and Transaction Charge
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF3FB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        'Rate',
                        '1 ${vm.fromCurrency} = ${NumberFormat.currency(symbol: 'NGN').format(vm.rate)}',
                      ),
                      8.sbH,
                      _infoRow(
                        'Transaction Charge',
                        NumberFormat.currency(symbol: 'NGN').format(vm.fee),
                      ),
                    ],
                  ),
                ),

                24.sbH,

                // Continue button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: UiButton(
                    text: "Continue",
                    onPressed: vm.canContinue ? () => vm.nextStep() : null,
                  ),
                ),
                24.sbH,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyRow({
    required Widget icon,
    required String currency,
    required String amount,
    bool showChange = false,
    VoidCallback? onChangeTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            icon,
            8.sbW,
            Text(
              '$currency $amount',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (showChange && onChangeTap != null)
          GestureDetector(
            onTap: onChangeTap,
            child: const Text(
              'Change',
              style: TextStyle(
                  color: AppColors.boldSemantic,
                  fontSize: 14,
                  fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: AppColors.grey, fontSize: 14)),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
