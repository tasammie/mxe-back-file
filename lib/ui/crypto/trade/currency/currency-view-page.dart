import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/chartModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/chartViewModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/cryptochart-enum.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:provider/provider.dart';

class ViewCurrencyPage extends StatefulWidget {
  final Map<String, dynamic> asset;
  const ViewCurrencyPage({super.key, required this.asset});

  @override
  State<ViewCurrencyPage> createState() => _ViewCurrencyPageState();
}

class _ViewCurrencyPageState extends State<ViewCurrencyPage> {
  final ValueNotifier<CryptoTimeTabsEnum> _selectedTab =
      ValueNotifier(CryptoTimeTabsEnum.oneHour);
  late CryptoTradeViewModel _tradeViewModel;
  late CryptoMarketViewModel _marketViewModel;

  @override
  void initState() {
    super.initState();
    _tradeViewModel = getIt<CryptoTradeViewModel>();
    _marketViewModel = getIt<CryptoMarketViewModel>();
     _marketViewModel.refreshWatchlistIfNeeded();
    _fetchHistoricalData();
  }

  @override
  void dispose() {
    _selectedTab.dispose();
    super.dispose();
  }

  Future<void> _fetchHistoricalData() async {
    await _tradeViewModel.getMarketChartData(
      marketSymbol: widget.asset["symbol"],
      period: _selectedTab.value.apiParam,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _tradeViewModel),
        ChangeNotifierProvider.value(value: _marketViewModel),
      ],
      child: Scaffold(
        // appBar: customAppBar("", actions: [
        //   SvgPicture.asset("heart".svg),
        //   18.sbW,
        // ]),
        appBar: customAppBar("", actions: [
          // Consumer<CryptoMarketViewModel>(
          //   builder: (context, model, child) => IconButton(
          //     onPressed: () => model.toggleWatchlist(widget.asset["id"]),
          //     icon: Icon(
          //       model.isInWatchlist(widget.asset["id"])
          //           ? Icons.favorite
          //           : Icons.favorite_border,
          //       color: model.isInWatchlist(widget.asset["id"])
          //           ? Colors.red
          //           : Colors.grey,
          //     ),
          //   ),
          // ),

          Consumer<CryptoMarketViewModel>(
            builder: (context, model, child) {
              debugPrint(
                  "🔍 Heart check for ${widget.asset["id"]}: ${model.isInWatchlist(widget.asset["id"])}");
              debugPrint("🔍 Current favorites: ${model.favoriteSymbols}");

              return IconButton(
                onPressed: () => model.toggleWatchlist(widget.asset["id"]),
                icon: Icon(
                  model.isInWatchlist(widget.asset["id"])
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: model.isInWatchlist(widget.asset["id"])
                      ? Colors.red
                      : Colors.grey,
                ),
              );
            },
          ),
          18.sbW,
        ]),
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildPriceSection(),
                Consumer<CryptoTradeViewModel>(
                  builder: (context, model, _) => _buildChart(model),
                ),
                _buildTimeSelectors(),
                _buildMarketStats(),
                _buildTradeButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChart(CryptoTradeViewModel model) {
    if (model.isMarketChartDataLoading) {
      return Container(
        height: 300,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (model.marketChartDataError != null) {
      return Container(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon(Icons.error_outline, color: Colors.red),
              Text(model.marketChartDataError!),
              // ElevatedButton(
              //   onPressed: _fetchHistoricalData,
              //   child: Text("Retry"),
              // ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 300,
      child: model.candleData.isEmpty
          ? const Center(child: Text("No data available"))
          : LineCryptoChart(chartData: model.candleData),
    );
  }

  Widget _buildMarketStats() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _tradeViewModel.getMarketStats(widget.asset["symbol"]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text("Failed to load market stats"));
        }

        final stats = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            26.sbH,
            Text("Market Stats", style: AppTextStyle.headingHeading3),
            _buildStatRow("Volume (24H)", "\$${stats["volume_24h"] ?? "N/A"}"),
            _buildStatRow(
                "All time Low", "\$${stats["all_time_low"] ?? "N/A"}"),
            _buildStatRow(
                "All time High", "\$${stats["all_time_high"] ?? "N/A"}"),
          ],
        );
      },
    );
  }

  // 🚀 FIX: Added the missing trade button method
  Widget _buildTradeButton() {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 20.h),
      child: UiButton(
        text: "Trade ${widget.asset['name']}",
        onPressed: () {
          Navigator.pushNamed(context, Routes.cryptoHome);
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Image.network(
          widget.asset["image"],
          height: 43,
          width: 43,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.error_outline, size: 43, color: Colors.red),
        ),
        16.sbW,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.asset["name"], style: AppTextStyle.headingHeading3),
            Text(
              widget.asset["symbol"].toUpperCase(),
              style:
                  AppTextStyle.paragraphSm.copyWith(color: AppColors.textLight),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        8.sbH,
        Text("\$${widget.asset["currentPrice"]}",
            style: AppTextStyle.headingHeading1),
        Row(
          children: [
            Text(
              "${widget.asset["percentageChange24h"] >= 0 ? '+' : ''}${widget.asset["percentageChange24h"]}%",
              style: AppTextStyle.labelXsRegular.copyWith(
                color: widget.asset["percentageChange24h"] >= 0
                    ? Colors.green
                    : Colors.red,
              ),
            ),
            Text(
              " Over the last ${_selectedTab.value.title}",
              style:
                  AppTextStyle.paragraphSm.copyWith(color: AppColors.textLight),
            ),
          ],
        ),
      ],
    );
  }

  /// Time Selector triggers data fetch with new period
  Widget _buildTimeSelectors() {
    return SizedBox(
      height: 40.h,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: CryptoTimeTabsEnum.values.map((e) {
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedTab.value = e;
                  });
                  _fetchHistoricalData();
                },
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: _selectedTab.value == e
                        ? AppColors.moderateBlue
                        : Colors.transparent,
                    border: Border.all(
                      color: _selectedTab.value == e
                          ? Colors.transparent
                          : AppColors.accentColor,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    e.title,
                    style: AppTextStyle.labelMdBold.copyWith(
                      color: _selectedTab.value == e
                          ? AppColors.white
                          : AppColors.moderateBlue,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyle.paragraphMd),
          Text(value, style: AppTextStyle.paragraphMd),
        ],
      ),
    );
  }
}
