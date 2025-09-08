import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/walletModel.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_progress.ui.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CryptoWalletPage extends StatefulWidget {
  const CryptoWalletPage({super.key});

  @override
  State<CryptoWalletPage> createState() => _CryptoWalletPageState();
}

class _CryptoWalletPageState extends State<CryptoWalletPage> {
  bool showBackup = true;
  TextEditingController sendAmountController = TextEditingController();
  TextEditingController receiveAmountController = TextEditingController();

  String selectedSendCrypto = "Bitcoin";
  String selectedSendCryptoSymbol = "BTC";
  String selectedReceiveCurrency = "NGN";

  String cryptoImageUrl = '';

  // Store current exchange rate
  double currentRate = 0.0;
  double transactionCharge = 0.017; // 1.7%

  @override
  Widget build(BuildContext context) {
    return BaseView<CryptoWalletViewModel>(
        onModelReady: (model) {
          model.init();
          _initializeSwapData(model);
        },
        builder: (context, model, child) => SafeArea(
              child: SingleChildScrollView(
                child: Container(
                  decoration: const BoxDecoration(color: AppColors.bgColor),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      12.sbH,

                      // SWAP UI WITH Swap Arrow Positioned in the middle
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            children: [
                              // Send Section
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('You send',
                                        style:
                                            TextStyle(color: AppColors.grey)),
                                    8.sbH,
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                          onTap: () =>
                                              _showCryptoSelectionDialog(model),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  // Optional: Add background color if needed
                                                  // color: AppColors.moderateBlue,
                                                ),
                                                child: cryptoImageUrl.isNotEmpty
                                                    ? ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        child: Image.network(
                                                          cryptoImageUrl,
                                                          width: 50,
                                                          height: 50,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              Center(
                                                            child: SvgPicture
                                                                .asset(
                                                              'bitcoin'.svg,
                                                              width: 50,
                                                              height: 50,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                    : Center(
                                                        child: SvgPicture.asset(
                                                          'bitcoin'.svg,
                                                          width: 50,
                                                          height: 50,
                                                        ),
                                                      ),
                                              ),
                                              8.sbW,
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    selectedSendCrypto,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              8.sbW,
                                              const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Colors.grey,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: TextField(
                                            controller: sendAmountController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                                decimal: true),
                                            textAlign: TextAlign.right,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                  RegExp(r'^\d*\.?\d{0,8}')),
                                            ],
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                            decoration: const InputDecoration(
                                              hintText: "0.0",
                                              border: InputBorder.none,
                                            ),
                                            onChanged: (value) {
                                              _updateConversion();
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 10),

                              // Receive Section

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('You receive',
                                        style: TextStyle(color: Colors.grey)),
                                    8.sbH,
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                          onTap: () =>
                                              _showCurrencySelectionDialog(),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white,
                                                ),
                                                child: Center(
                                                  child: SvgPicture.asset(
                                                    'ngn'.svg,
                                                    width: 32,
                                                    height: 32,
                                                  ),
                                                ),
                                              ),
                                              8.sbW,
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    selectedReceiveCurrency,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 18,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              8.sbW,
                                              const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: AppColors.black,
                                                size: 28,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100, // Reduced width
                                          child: TextField(
                                            controller: receiveAmountController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                                decimal: true),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            decoration: const InputDecoration(
                                              hintText: "0.0",
                                              border: InputBorder.none,
                                            ),
                                            readOnly: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Swap Arrow Positioned in the middle of Send & Receive
                          Positioned(
                            top: 80,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.bgColor,
                                ),
                                padding: const EdgeInsets.all(8),
                                child: const Icon(Icons.swap_vert, size: 30),
                              ),
                            ),
                          ),
                        ],
                      ),

                      14.sbH,

                      if (sendAmountController.text.isNotEmpty &&
                          currentRate > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.subtleAccent.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              // Show error if rate fetch failed
                              ValueListenableBuilder<String>(
                                valueListenable: model.rateError,
                                builder: (context, error, child) {
                                  if (error.isNotEmpty) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: Text(
                                        error,
                                        style: const TextStyle(
                                            color: Colors.red, fontSize: 12),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Rate',
                                      style: TextStyle(
                                          color: AppColors.grey, fontSize: 14)),
                                  ValueListenableBuilder<double>(
                                    valueListenable: model.currentExchangeRate,
                                    builder: (context, rate, child) {
                                      return Text(
                                        rate > 0
                                            ? '1 ${selectedSendCryptoSymbol} = ${NumberFormat.currency(symbol: '').format(rate)} $selectedReceiveCurrency'
                                            : 'Rate loading...',
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              8.sbH,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Transaction Charge (1.7%)',
                                      style: TextStyle(
                                          color: AppColors.grey, fontSize: 14)),
                                  Text(
                                    '${NumberFormat.currency(symbol: selectedReceiveCurrency).format(_calculateTransactionCharge())}',
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              8.sbH,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('You\'ll Receive',
                                      style: TextStyle(
                                          color: AppColors.grey, fontSize: 14)),
                                  Text(
                                    '${NumberFormat.currency(symbol: selectedReceiveCurrency).format(_calculateFinalAmount())}',
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),

                      20.sbH,

                      //  SWAP BUTTON

                      UiButton(
                        text: "Swap",
                        onPressed: sendAmountController.text.isNotEmpty
                            ? () => _navigateToSwap(model)
                            : null,
                      ),

                      24.sbH,
                      Text("Watchlist", style: AppTextStyle.headingHeading4),
                      12.sbH,
                      _buildMarketWatchlist(model),
                      10.sbH,
                      // buildAcademyBanner(),
                      24.sbH,
                      _buildInfoCards(),
                      12.sbH,
                    ],
                  ),
                ),
              ),
            ));
  }

  void _initializeSwapData(CryptoWalletViewModel model) async {
    try {
      // Use the new currency selection system
      await model.setSelectedCurrency(selectedSendCryptoSymbol.toLowerCase());

      // Listen to rate updates
      model.currentExchangeRate.addListener(() {
        if (mounted && model.currentExchangeRate.value > 0) {
          setState(() {
            currentRate = model.currentExchangeRate.value;
          });
          _updateConversion();
        }
      });
    } catch (e) {
      debugPrint("Error initializing swap data: $e");
      if (mounted) {
        showCustomToast("Couldn't load currency data. Try again later.");
      }
    }
  }

  void _updateConversion() {
    if (sendAmountController.text.isNotEmpty) {
      final amount = double.tryParse(sendAmountController.text) ?? 0.0;
      if (amount > 0 && currentRate > 0) {
        final converted = amount * currentRate;
        setState(() {
          receiveAmountController.text = converted.toStringAsFixed(2);
        });
      } else {
        setState(() {
          receiveAmountController.text = "0.0";
        });
      }
    } else {
      setState(() {
        receiveAmountController.text = "0.0";
      });
    }
  }

  double _calculateTransactionCharge() {
    if (sendAmountController.text.isEmpty) return 0.0;
    final amount = double.tryParse(sendAmountController.text) ?? 0.0;
    return (amount * currentRate) * transactionCharge;
  }

  double _calculateFinalAmount() {
    if (sendAmountController.text.isEmpty) return 0.0;
    final amount = double.tryParse(sendAmountController.text) ?? 0.0;
    final grossAmount = amount * currentRate;
    return grossAmount - _calculateTransactionCharge();
  }

  void _onCryptoSelected(
    Map<String, dynamic> crypto,
    CryptoWalletViewModel model,
  ) async {
    if (!mounted) return;

    Navigator.pop(context);
    final symbol = crypto["symbol"]?.toLowerCase() ?? "btc";

    // Use the new currency selection system
    await model.setSelectedCurrency(symbol);

    if (mounted) {
      setState(() {
        selectedSendCrypto = crypto["name"] ?? "Crypto";
        selectedSendCryptoSymbol = (crypto["symbol"] ?? "CRY").toUpperCase();
        cryptoImageUrl = crypto["image"] ?? "";
        // Rate will be updated via listener
      });
    }
  }

  // Add this method to your _CryptoWalletPageState class
  void _navigateToSwap(CryptoWalletViewModel model) {
    if (sendAmountController.text.isEmpty ||
        double.tryParse(sendAmountController.text) == null ||
        double.parse(sendAmountController.text) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter a valid amount to swap")));
      return;
    }

    final amount = double.parse(sendAmountController.text);
    final receiveAmount = _calculateFinalAmount();

    // Initialize SwapViewModel with the necessary data
    final swapViewModel = getIt<SwapViewModel>();
    swapViewModel.fromCurrency = selectedSendCryptoSymbol;
    swapViewModel.toCurrency = selectedReceiveCurrency;
    swapViewModel.fromAmount = amount;
    swapViewModel.toAmount = receiveAmount;
    swapViewModel.rate = currentRate;
    swapViewModel.fee = _calculateTransactionCharge();
    swapViewModel.cryptoImageUrl = cryptoImageUrl;
    swapViewModel.currentStep = 0; // Reset to first step

    // Navigate to the swap progress screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SwapProgressScreen(viewModel: swapViewModel),
      ),
    );
  }

  void _updateNairaEquivalent() {
    if (sendAmountController.text.isNotEmpty) {
      final amount = double.tryParse(sendAmountController.text) ?? 0.0;
      final converted = amount * currentRate;
      receiveAmountController.text = converted.toStringAsFixed(2);
    } else {
      receiveAmountController.text = "0.0";
    }
  }

  void _showCryptoSelectionDialog(CryptoWalletViewModel model) {
    TextEditingController searchController = TextEditingController();
    List<Wallet> filteredWallets = model.wallets;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    // Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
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
                      filteredWallets = model.wallets.where((wallet) {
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
              // Wallet list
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
                                errorBuilder: (context, error, stackTrace) =>
                                    SvgPicture.asset('${wallet.currency}.svg'),
                              )
                            : const Icon(Icons.currency_exchange),
                      ),
                      title: Text(wallet.name),
                      subtitle: Text(wallet.currency.toUpperCase()),
                      onTap: () async {
                        Navigator.pop(context);

                        // Use the new currency selection system
                        await model
                            .setSelectedCurrency(wallet.currency.toLowerCase());

                        setState(() {
                          selectedSendCrypto = wallet.name;
                          selectedSendCryptoSymbol =
                              wallet.currency.toUpperCase();
                          cryptoImageUrl = wallet.imageUrl ?? '';
                          // Rate will be updated via listener
                        });
                      },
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

  // Show currency selection dialog
  void _showCurrencySelectionDialog() {
    // only support NGN for now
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
            const Text(
              "Swap to",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
                child: Center(
                  child: SvgPicture.asset('ngn'.svg),
                ),
              ),
              title: const Text("Nigerian Naira"),
              subtitle: const Text("NGN"),
              onTap: () {
                Navigator.pop(context);
                // NGN is already the default
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketWatchlist(CryptoWalletViewModel model) {
    return Column(
      children: model.marketPrices.take(5).map((crypto) {
        return GestureDetector(
          onTap: () => Navigator.pushNamed(
              context, Routes.currencyViewPageRoute,
              arguments: crypto),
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
                    12.sbW,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(crypto["name"], style: AppTextStyle.labelMdBold),
                        8.sbH,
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

  Widget _buildInfoCards() {
    List<String> infos = [
      'Investing 101: Investing Strategies',
      'Decentralized Applications (DApps) - How it works',
    ];

    return Row(
      children: infos
          .map((e) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.subtleAccent,
                  ),
                  child: Column(
                    children: [
                      Text(e, style: AppTextStyle.labelXsBold),
                      24.sbH,
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.moderateBlue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_forward,
                              color: AppColors.white),
                        ),
                      )
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }

  @override
  void dispose() {
    sendAmountController.dispose();
    receiveAmountController.dispose();
    super.dispose();
  }
}


// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:intl/intl.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/walletModel.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_progress.ui.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class CryptoWalletPage extends StatefulWidget {
//   const CryptoWalletPage({super.key});

//   @override
//   State<CryptoWalletPage> createState() => _CryptoWalletPageState();
// }

// class _CryptoWalletPageState extends State<CryptoWalletPage> with AutomaticKeepAliveClientMixin {
//   @override
//   bool get wantKeepAlive => true;

//   bool showBackup = true;
//   TextEditingController sendAmountController = TextEditingController();
//   TextEditingController receiveAmountController = TextEditingController();

//   String selectedSendCrypto = "Bitcoin";
//   String selectedSendCryptoSymbol = "BTC";
//   String selectedReceiveCurrency = "NGN";

//   String cryptoImageUrl = '';

//   // Store current exchange rate
//   double currentRate = 0.0;
//   double transactionCharge = 0.017; // 1.7%

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
    
//     return BaseView<CryptoWalletViewModel>(
//         onModelReady: (model) {
//           model.init();
//           _initializeSwapData(model);
//         },
//         builder: (context, model, child) => SafeArea(
//               child: SingleChildScrollView(
//                 child: Container(
//                   decoration: const BoxDecoration(color: AppColors.bgColor),
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       12.sbH,

//                       // SWAP UI WITH Swap Arrow Positioned in the middle
//                       Stack(
//                         alignment: Alignment.center,
//                         children: [
//                           Column(
//                             children: [
//                               // Send Section
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     vertical: 10, horizontal: 12),
//                                 decoration: BoxDecoration(
//                                   color: AppColors.white,
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Text('You send',
//                                         style:
//                                             TextStyle(color: AppColors.grey)),
//                                     8.sbH,
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         InkWell(
//                                           onTap: () =>
//                                               _showCryptoSelectionDialog(model),
//                                           child: Row(
//                                             children: [
//                                               Container(
//                                                 width: 32,
//                                                 height: 32,
//                                                 decoration: const BoxDecoration(
//                                                   shape: BoxShape.circle,
//                                                 ),
//                                                 child: cryptoImageUrl.isNotEmpty
//                                                     ? ClipRRect(
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(16),
//                                                         child: Image.network(
//                                                           cryptoImageUrl,
//                                                           width: 50,
//                                                           height: 50,
//                                                           errorBuilder: (context,
//                                                                   error,
//                                                                   stackTrace) =>
//                                                               Center(
//                                                             child: SvgPicture
//                                                                 .asset(
//                                                               'bitcoin'.svg,
//                                                               width: 50,
//                                                               height: 50,
//                                                             ),
//                                                           ),
//                                                         ),
//                                                       )
//                                                     : Center(
//                                                         child: SvgPicture.asset(
//                                                           'bitcoin'.svg,
//                                                           width: 50,
//                                                           height: 50,
//                                                         ),
//                                                       ),
//                                               ),
//                                               8.sbW,
//                                               Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Text(
//                                                     selectedSendCrypto,
//                                                     style: const TextStyle(
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                       fontSize: 16,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               8.sbW,
//                                               const Icon(
//                                                 Icons.keyboard_arrow_down,
//                                                 color: Colors.grey,
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         SizedBox(
//                                           width: 100,
//                                           child: TextField(
//                                             controller: sendAmountController,
//                                             keyboardType: const TextInputType
//                                                 .numberWithOptions(
//                                                 decimal: true),
//                                             textAlign: TextAlign.right,
//                                             inputFormatters: [
//                                               FilteringTextInputFormatter.allow(
//                                                   RegExp(r'^\d*\.?\d{0,8}')),
//                                             ],
//                                             style: const TextStyle(
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold),
//                                             decoration: const InputDecoration(
//                                               hintText: "0.0",
//                                               border: InputBorder.none,
//                                             ),
//                                             onChanged: (value) {
//                                               _updateConversion();
//                                             },
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),

//                               SizedBox(height: 10),

//                               // Receive Section
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     vertical: 10, horizontal: 12),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Text('You receive',
//                                         style: TextStyle(color: Colors.grey)),
//                                     8.sbH,
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         InkWell(
//                                           onTap: () =>
//                                               _showCurrencySelectionDialog(),
//                                           child: Row(
//                                             children: [
//                                               Container(
//                                                 width: 32,
//                                                 height: 32,
//                                                 decoration: const BoxDecoration(
//                                                   shape: BoxShape.circle,
//                                                   color: Colors.white,
//                                                 ),
//                                                 child: Center(
//                                                   child: SvgPicture.asset(
//                                                     'ngn'.svg,
//                                                     width: 32,
//                                                     height: 32,
//                                                   ),
//                                                 ),
//                                               ),
//                                               8.sbW,
//                                               Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Text(
//                                                     selectedReceiveCurrency,
//                                                     style: const TextStyle(
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                       fontSize: 18,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               8.sbW,
//                                               const Icon(
//                                                 Icons.keyboard_arrow_down,
//                                                 color: AppColors.black,
//                                                 size: 28,
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         SizedBox(
//                                           width: 100,
//                                           child: TextField(
//                                             controller: receiveAmountController,
//                                             keyboardType: const TextInputType
//                                                 .numberWithOptions(
//                                                 decimal: true),
//                                             textAlign: TextAlign.right,
//                                             style: const TextStyle(
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                             decoration: const InputDecoration(
//                                               hintText: "0.0",
//                                               border: InputBorder.none,
//                                             ),
//                                             readOnly: true,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),

//                           // Swap Arrow Positioned in the middle of Send & Receive
//                           Positioned(
//                             top: 80,
//                             left: 0,
//                             right: 0,
//                             child: Center(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: AppColors.bgColor,
//                                 ),
//                                 padding: const EdgeInsets.all(8),
//                                 child: const Icon(Icons.swap_vert, size: 30),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       14.sbH,

//                       if (sendAmountController.text.isNotEmpty &&
//                           currentRate > 0)
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                               vertical: 12, horizontal: 16),
//                           decoration: BoxDecoration(
//                             color: AppColors.subtleAccent.withOpacity(0.5),
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           child: Column(
//                             children: [
//                               ValueListenableBuilder<String>(
//                                 valueListenable: model.rateError,
//                                 builder: (context, error, child) {
//                                   if (error.isNotEmpty) {
//                                     return Padding(
//                                       padding:
//                                           const EdgeInsets.only(bottom: 8.0),
//                                       child: Text(
//                                         error,
//                                         style: const TextStyle(
//                                             color: Colors.red, fontSize: 12),
//                                       ),
//                                     );
//                                   }
//                                   return const SizedBox.shrink();
//                                 },
//                               ),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Rate',
//                                       style: TextStyle(
//                                           color: AppColors.grey, fontSize: 14)),
//                                   ValueListenableBuilder<double>(
//                                     valueListenable: model.currentExchangeRate,
//                                     builder: (context, rate, child) {
//                                       return Text(
//                                         rate > 0
//                                             ? '1 ${selectedSendCryptoSymbol} = ${NumberFormat.currency(symbol: '').format(rate)} $selectedReceiveCurrency'
//                                             : 'Rate loading...',
//                                         style: const TextStyle(
//                                             fontSize: 14,
//                                             fontWeight: FontWeight.w500),
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//                               8.sbH,
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Transaction Charge (1.7%)',
//                                       style: TextStyle(
//                                           color: AppColors.grey, fontSize: 14)),
//                                   Text(
//                                     '${NumberFormat.currency(symbol: selectedReceiveCurrency).format(_calculateTransactionCharge())}',
//                                     style: const TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w500),
//                                   ),
//                                 ],
//                               ),
//                               8.sbH,
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('You\'ll Receive',
//                                       style: TextStyle(
//                                           color: AppColors.grey, fontSize: 14)),
//                                   Text(
//                                     '${NumberFormat.currency(symbol: selectedReceiveCurrency).format(_calculateFinalAmount())}',
//                                     style: const TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.bold),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         )
//                       else
//                         const SizedBox.shrink(),

//                       20.sbH,

//                       //  SWAP BUTTON
//                       UiButton(
//                         text: "Swap",
//                         onPressed: sendAmountController.text.isNotEmpty
//                             ? () => _navigateToSwap(model)
//                             : null,
//                       ),

//                       24.sbH,
//                       Text("Watchlist", style: AppTextStyle.headingHeading4),
//                       12.sbH,
//                       _buildMarketWatchlist(model),
//                       10.sbH,
//                       24.sbH,
//                       _buildInfoCards(),
//                       12.sbH,
//                     ],
//                   ),
//                 ),
//               ),
//             ));
//   }

//   void _initializeSwapData(CryptoWalletViewModel model) async {
//     try {
//       await model.setSelectedCurrency(selectedSendCryptoSymbol.toLowerCase());

//       model.currentExchangeRate.addListener(() {
//         if (mounted && model.currentExchangeRate.value > 0) {
//           setState(() {
//             currentRate = model.currentExchangeRate.value;
//           });
//           _updateConversion();
//         }
//       });
//     } catch (e) {
//       debugPrint("Error initializing swap data: $e");
//       if (mounted) {
//         showCustomToast("Couldn't load currency data. Try again later.");
//       }
//     }
//   }

//   void _updateConversion() {
//     if (sendAmountController.text.isNotEmpty) {
//       final amount = double.tryParse(sendAmountController.text) ?? 0.0;
//       if (amount > 0 && currentRate > 0) {
//         final converted = amount * currentRate;
//         setState(() {
//           receiveAmountController.text = converted.toStringAsFixed(2);
//         });
//       } else {
//         setState(() {
//           receiveAmountController.text = "0.0";
//         });
//       }
//     } else {
//       setState(() {
//         receiveAmountController.text = "0.0";
//       });
//     }
//   }

//   double _calculateTransactionCharge() {
//     if (sendAmountController.text.isEmpty) return 0.0;
//     final amount = double.tryParse(sendAmountController.text) ?? 0.0;
//     return (amount * currentRate) * transactionCharge;
//   }

//   double _calculateFinalAmount() {
//     if (sendAmountController.text.isEmpty) return 0.0;
//     final amount = double.tryParse(sendAmountController.text) ?? 0.0;
//     final grossAmount = amount * currentRate;
//     return grossAmount - _calculateTransactionCharge();
//   }

//   void _navigateToSwap(CryptoWalletViewModel model) {
//     if (sendAmountController.text.isEmpty ||
//         double.tryParse(sendAmountController.text) == null ||
//         double.parse(sendAmountController.text) <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Please enter a valid amount to swap")));
//       return;
//     }

//     final amount = double.parse(sendAmountController.text);
//     final receiveAmount = _calculateFinalAmount();

//     final swapViewModel = getIt<SwapViewModel>();
//     swapViewModel.fromCurrency = selectedSendCryptoSymbol;
//     swapViewModel.toCurrency = selectedReceiveCurrency;
//     swapViewModel.fromAmount = amount;
//     swapViewModel.toAmount = receiveAmount;
//     swapViewModel.rate = currentRate;
//     swapViewModel.fee = _calculateTransactionCharge();
//     swapViewModel.cryptoImageUrl = cryptoImageUrl;
//     swapViewModel.currentStep = 0;

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => SwapProgressScreen(viewModel: swapViewModel),
//       ),
//     );
//   }

//   void _showCryptoSelectionDialog(CryptoWalletViewModel model) {
//     TextEditingController searchController = TextEditingController();
//     List<Wallet> filteredWallets = model.wallets;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (context) => StatefulBuilder(
//         builder: (context, setModalState) => Container(
//           padding: const EdgeInsets.all(16),
//           height: MediaQuery.of(context).size.height * 0.7,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF5F7FA),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: TextField(
//                   controller: searchController,
//                   decoration: InputDecoration(
//                     icon: SvgPicture.asset('search'.svg),
//                     hintText: 'Search for currency',
//                     hintStyle: TextStyle(
//                       color: Color(0xFF9CA3AF),
//                       fontSize: 15,
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   onChanged: (value) {
//                     setModalState(() {
//                       filteredWallets = model.wallets.where((wallet) {
//                         return wallet.name
//                                 .toLowerCase()
//                                 .contains(value.toLowerCase()) ||
//                             wallet.currency
//                                 .toLowerCase()
//                                 .contains(value.toLowerCase());
//                       }).toList();
//                     });
//                   },
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: filteredWallets.length,
//                   itemBuilder: (context, index) {
//                     final wallet = filteredWallets[index];
//                     return ListTile(
//                       leading: CircleAvatar(
//                         backgroundColor: Colors.grey[200],
//                         child: wallet.isCrypto &&
//                                 (wallet.imageUrl?.isNotEmpty ?? false)
//                             ? Image.network(
//                                 wallet.imageUrl!,
//                                 errorBuilder: (context, error, stackTrace) =>
//                                     SvgPicture.asset('${wallet.currency}.svg'),
//                               )
//                             : const Icon(Icons.currency_exchange),
//                       ),
//                       title: Text(wallet.name),
//                       subtitle: Text(wallet.currency.toUpperCase()),
//                       onTap: () async {
//                         Navigator.pop(context);
//                         await model.setSelectedCurrency(wallet.currency.toLowerCase());
//                         setState(() {
//                           selectedSendCrypto = wallet.name;
//                           selectedSendCryptoSymbol = wallet.currency.toUpperCase();
//                           cryptoImageUrl = wallet.imageUrl ?? '';
//                         });
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showCurrencySelectionDialog() {
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) => Container(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Swap to",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             ListTile(
//               leading: Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.white,
//                   border: Border.all(color: Colors.green),
//                 ),
//                 child: Center(
//                   child: SvgPicture.asset('ngn'.svg),
//                 ),
//               ),
//               title: const Text("Nigerian Naira"),
//               subtitle: const Text("NGN"),
//               onTap: () {
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMarketWatchlist(CryptoWalletViewModel model) {
//     return Column(
//       children: model.marketPrices.take(5).map((crypto) {
//         return GestureDetector(
//           onTap: () => Navigator.pushNamed(
//               context, Routes.currencyViewPageRoute,
//               arguments: crypto),
//           behavior: HitTestBehavior.opaque,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Image.network(crypto["image"],
//                         width: 40,
//                         height: 40,
//                         errorBuilder: (context, error, stackTrace) =>
//                             const Icon(Icons.image_not_supported)),
//                     12.sbW,
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(crypto["name"], style: AppTextStyle.labelMdBold),
//                         8.sbH,
//                         Text(crypto["symbol"].toUpperCase(),
//                             style: AppTextStyle.labelXsRegular),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Column(
//                   // crossAxisAlignment: CrossAxisAlignment.end,
//                   // children: [
//                   //   Text("\${crypto["currentPrice"].toStringAsFixed(2)}",
//                   //       style: AppTextStyle.labelMdBold),
//                   //   Text(
//                   //     "${crypto["percentageChange24h"].toStringAsFixed(2)}%",
//                   //     style: TextStyle(
//                   //         color: crypto["percentageChange24h"] >= 0
//                   //             ? Colors.green
//                   //             : Colors.red), 

//                    crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text("\$${crypto["currentPrice"].toStringAsFixed(2)}",
//                         style: AppTextStyle.labelMdBold),
//                     Text(
//                       "${crypto["percentageChange24h"].toStringAsFixed(2)}%",
//                       style: TextStyle(
//                           color: crypto["percentageChange24h"] >= 0
//                               ? Colors.green
//                               : Colors.red),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }

//   Widget _buildInfoCards() {
//     List<String> infos = [
//       'Investing 101: Investing Strategies',
//       'Decentralized Applications (DApps) - How it works',
//     ];

//     return Row(
//       children: infos
//           .map((e) => Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 12),
//                   padding:
//                       const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(12),
//                     color: AppColors.subtleAccent,
//                   ),
//                   child: Column(
//                     children: [
//                       Text(e, style: AppTextStyle.labelXsBold),
//                       24.sbH,
//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: AppColors.moderateBlue,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(Icons.arrow_forward,
//                               color: AppColors.white),
//                         ),
//                       )
//                     ],
//                   ),
//                 ),
//               ))
//           .toList(),
//     );
//   }

//   @override
//   void dispose() {
//     sendAmountController.dispose();
//     receiveAmountController.dispose();
//     super.dispose();
//   }
// }
