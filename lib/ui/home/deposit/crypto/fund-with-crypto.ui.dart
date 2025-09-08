

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/home/deposit/crypto/progressBar.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/walletModel.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';

class FundWithCryptoPage extends StatefulWidget {
  final double ngnAmount;
  const FundWithCryptoPage({Key? key, required this.ngnAmount})
      : super(key: key);

  @override
  State<FundWithCryptoPage> createState() => _FundWithCryptoPageState();
}

class _FundWithCryptoPageState extends State<FundWithCryptoPage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<DepositViewModel>(
      onModelReady: (model) {
        // Set the NGN amount from previous page
        model.setAmount(widget.ngnAmount.toString());
        // Set default crypto selection
        model.setSelectedCrypto(
          cryptoName: "Bitcoin",
          cryptoSymbol: "BTC",
          imageUrl: "",
        );
      },
      builder: (context, model, child) => RepaintBoundary(
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: customAppBar("", bgColor: AppColors.bgColor, actions: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.subtleAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "Edit Amount",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.boldSemantic,
                    ),
                  ),
                ),
              ),
            )
          ]),
          body: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                // Header
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: AutoSizeText(
                      "Fund Account",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        color: AppColors.bgContrast,
                      ),
                    ),
                  ),
                ),
                24.sbH,
                ProgressStepIndicator(currentStep: 1),

                32.sbH,

                // Main Content
                Container(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            // Crypto Selection Dropdown
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  _showCryptoSelectionDialog(context, model),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 16.h, horizontal: 16.w),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: AppColors.moderateBlue, width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        // Crypto Icon
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                          ),
                                          child: ValueListenableBuilder(
                                            valueListenable:
                                                model.cryptoImageUrl,
                                            builder: (context, imageUrl, _) =>
                                                imageUrl.isNotEmpty
                                                    ? ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        child: Image.network(
                                                          imageUrl,
                                                          width: 32,
                                                          height: 32,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              Container(
                                                            width: 32,
                                                            height: 32,
                                                            decoration:
                                                                BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              color: AppColors
                                                                  .moderateBlue
                                                                  .withOpacity(
                                                                      0.1),
                                                            ),
                                                            child: Icon(
                                                              Icons
                                                                  .currency_bitcoin,
                                                              color: AppColors
                                                                  .moderateBlue,
                                                              size: 20,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                    : Container(
                                                        width: 32,
                                                        height: 32,
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: AppColors
                                                              .moderateBlue
                                                              .withOpacity(0.1),
                                                        ),
                                                        child: Icon(
                                                          Icons
                                                              .currency_bitcoin,
                                                          color: AppColors
                                                              .moderateBlue,
                                                          size: 20,
                                                        ),
                                                      ),
                                          ),
                                        ),
                                        12.sbW,
                                        ValueListenableBuilder(
                                          valueListenable: model.selectedCrypto,
                                          builder: (context, crypto, _) =>
                                              Text(crypto),
                                        ),
                                      ],
                                    ),
                                    Icon(Icons.keyboard_arrow_down_rounded),
                                  ],
                                ),
                              ),
                            ),
                            24.sbH,

                            // Amount Display with Loading/Error States
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.only(
                                  left: 16.w, right: 8.w, top: 16, bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Amount you will pay",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  8.sbH,

                                  // Crypto Amount with Loading State
                                  ValueListenableBuilder(
                                    valueListenable: model.isLoadingRate,
                                    builder: (context, isLoading, _) =>
                                        isLoading
                                            ? Row(
                                                children: [
                                                  SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors
                                                          .moderateBlue,
                                                    ),
                                                  ),
                                                  8.sbW,
                                                  Text(
                                                    "Calculating...",
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.textLight,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : ValueListenableBuilder(
                                                valueListenable:
                                                    model.cryptoAmount,
                                                builder: (context, amount, _) =>
                                                    Text(
                                                  model.formattedCryptoAmount,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.bgContrast,
                                                  ),
                                                ),
                                              ),
                                  ),
                                  4.sbH,

                                  // NGN Amount
                                  Text(
                                    "NGN ${widget.ngnAmount.toStringAsFixed(2)}",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textLight,
                                    ),
                                  ),

                                  // Exchange Rate Display
                                  8.sbH,
                                  ValueListenableBuilder(
                                    valueListenable: model.exchangeRate,
                                    builder: (context, rate, _) => rate > 0
                                        ? Text(
                                            model.formattedExchangeRate,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: AppColors.textLight,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),

                                  // Error Display
                                  ValueListenableBuilder(
                                    valueListenable: model.rateError,
                                    builder: (context, error, _) => error
                                            .isNotEmpty
                                        ? Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: Text(
                                              error,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.red,
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            16.sbH,

                            // Continue Button
                            ValueListenableBuilder(
                              valueListenable: model.isLoadingRate,
                              builder: (context, isLoading, _) => UiButton(
                                text: isLoading ? "Loading..." : "Continue",
                                onPressed: model.canProceedToCrypto &&
                                        !isLoading
                                    ? () => Navigator.pushNamed(
                                            context, Routes.cryptoSendPageRoute,
                                            arguments: {
                                              'cryptoName':
                                                  model.selectedCrypto.value,
                                              'cryptoSymbol': model
                                                  .selectedCryptoSymbol.value,
                                              'cryptoImageUrl':
                                                  model.cryptoImageUrl.value,
                                              'amount': model.numAmount,
                                              'exchangeRate':
                                                  model.exchangeRate.value,
                                            })
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  void _showCryptoSelectionDialog(
      BuildContext context, DepositViewModel model) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => BaseView<CryptoWalletViewModel>(
        onModelReady: (walletModel) => walletModel.init(),
        builder: (context, walletModel, child) => StatefulBuilder(
          builder: (context, setModalState) {
            TextEditingController searchController = TextEditingController();
            List<Wallet> filteredWallets = walletModel.wallets;

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        icon: SvgPicture.asset('search'.svg),
                        hintText: 'Search for currency',
                        hintStyle: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onChanged: (value) {
                        setModalState(() {
                          filteredWallets = walletModel.wallets.where((wallet) {
                            return wallet.name
                                    .toLowerCase()
                                    .contains(value.toLowerCase()) ||
                                wallet.currency
                                    .toLowerCase()
                                    .contains(value.toLowerCase());
                          }).toList();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Wallet List
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredWallets.length,
                      itemBuilder: (context, index) {
                        final wallet = filteredWallets[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[200],
                            child: wallet.isCrypto &&
                                    (wallet.imageUrl?.isNotEmpty ?? false)
                                ? Image.network(
                                    wallet.imageUrl!,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            SvgPicture.asset(
                                                '${wallet.currency}.svg'),
                                  )
                                : const Icon(Icons.currency_exchange),
                          ),
                          title: Text(wallet.name),
                          subtitle: Text(wallet.currency.toUpperCase()),
                          onTap: () {
                            Navigator.pop(context);
                            // Update the DepositViewModel with selected crypto
                            model.setSelectedCrypto(
                              cryptoName: wallet.name,
                              cryptoSymbol: wallet.currency.toUpperCase(),
                              imageUrl: wallet.imageUrl,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
