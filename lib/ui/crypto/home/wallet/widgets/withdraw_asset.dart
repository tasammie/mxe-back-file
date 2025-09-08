import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_step_indicator.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/crypto_currency_withdrawal.dart'
    as crypto_widget;

class WithdrawalScreen extends StatefulWidget {
  final SwapViewModel viewModel;

  const WithdrawalScreen({Key? key, required this.viewModel}) : super(key: key);

  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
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
                  // SwapStepIndicator(currentStep: vm.currentStep),
                  FourStepProgressIndicator(currentStep: 1),
                  24.sbH,

                  // Main Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        // "Amount you will pay" section
                        Text(
                          'Amount you will pay',
                          style: AppTextStyle.doc14.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        12.sbH,

                        // Amount display with copy icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${vm.fromAmount.toStringAsFixed(8)} ${vm.fromCurrency}', // ✅ Dynamic currency
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black,
                              ),
                            ),
                            8.sbW,
                            GestureDetector(
                              onTap: () {
                                // ✅ Working clipboard functionality
                                copyToClipBoard(
                                    '${vm.fromAmount.toStringAsFixed(8)} ${vm.fromCurrency}');
                              },
                              child: const Icon(
                                Icons.copy,
                                size: 16,
                                color: AppColors.black,
                              ),
                            ),
                          ],
                        ),

                        8.sbH,

                        // NGN equivalent
                        Text(
                          NumberFormat.currency(
                            symbol: 'NGN ',
                            decimalDigits: 2,
                          ).format(vm.toAmount),
                          style: AppTextStyle.doc14
                              .copyWith(color: AppColors.grey, fontSize: 14),
                        ),

                        24.sbH,
                      ],
                    ),
                  ),

                  20.sbH,

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            // Show bottom sheet to change withdrawal method
                            crypto_widget.showSelectCryptoCurrencyBottomSheet(
                              context,
                              title: "Withdraw to",
                              old:
                                  vm.withdrawalMethod == WithdrawalMethod.wallet
                                      ? crypto_widget.Currency.ngn
                                      : null,
                              walletBalances: {},
                              onTap: (selectedCurrency) {
                                setState(() {
                                  vm.setWithdrawalMethod(
                                      WithdrawalMethod.wallet);
                                });
                              },
                              onAddBankAccount: () {
                                vm.previousStep();
                              },
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vm.getWithdrawalMethodLabel(),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.black,
                                        ),
                                      ),
                                      if (vm.withdrawalMethod ==
                                              WithdrawalMethod.bank &&
                                          vm.selectedBankAccount != null) ...[
                                        4.sbH,
                                        Text(
                                          vm.selectedBankAccount!.accountName,
                                          style: AppTextStyle.doc14.copyWith(
                                            color: AppColors.grey,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Text(
                                  'Change',
                                  style: AppTextStyle.doc14.copyWith(
                                    color: AppColors.boldSemantic,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  28.sbH,

                  // Transaction Details Section
                  Text(
                    'Transaction Details',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  16.sbH,

                  _buildDetailRow('Estimated Transaction Time',
                      vm.estimatedTime ?? '30 minutes'),
                  12.sbH,
                  _buildDetailRow(
                    'Rate',
                    '1 ${vm.fromCurrency} = ${NumberFormat("#,##0.00", "en_US").format(vm.rate)} ${vm.toCurrency}', // ✅ Dynamic currencies
                  ),
                  12.sbH,
                  _buildDetailRow(
                    'Transaction Fee',
                    '${vm.toCurrency} ${NumberFormat("#,##0.00", "en_US").format(vm.fee)}',
                    secondaryValue:
                        '${(vm.fee / vm.rate).toStringAsFixed(8)} ${vm.fromCurrency}',
                  ),
                  12.sbH,

                  40.sbH,

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: UiButton(
                      text: "Continue",
                      onPressed: vm.withdrawalMethod != null
                          ? () async {
                              final result = await vm.initiateSwap();
                              if (result) {
                                vm.nextStep();
                              }
                            }
                          : null,
                    ),
                  ),

                  24.sbH,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isSubText = false, String? secondaryValue}) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isSubText ? 12 : 14,
              color: AppColors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: isSubText ? 12 : 14,
                  color: isSubText ? AppColors.grey : AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (secondaryValue != null) ...[
                6.sbH,
                Text(
                  secondaryValue,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
