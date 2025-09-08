import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/constant/palette.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/crypto-trade.ui.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
// import 'package:mxe_mobile/ui/crypto/trade/giftcard-trade/giftcard-trade.ui.dart';
import 'package:mxe_mobile/ui/crypto/trade/trade-tab.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/keyboard-utils.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/statefull-wrapper.dart';
import 'package:visibility_detector/visibility_detector.dart';

class TradePage extends StatefulWidget {
  final Function()? function;
  const TradePage({Key? key, this.function}) : super(key: key);

  @override
  _TradePageState createState() => _TradePageState();
}

class _TradePageState extends State<TradePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  late TextEditingController _searchController;

  bool isSearching = false;
  bool isGiftCardEnabled = false;
  List<Map<String, dynamic>> allCurrencies = [];
  List<Map<String, dynamic>> filteredCurrencies = [];

  @override
  void initState() {
    _scrollController = ScrollController();
    _tabController = TabController(length: 1, vsync: this);
    // _tabController = TabController(length: 2, vsync: this);
    _searchController = TextEditingController();

    _fetchCurrencies();
    _searchController.addListener(_filterCurrencies);

    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  _fetchCurrencies() async {
    try {
      final model = getIt<CryptoMarketViewModel>();
      await model.fetchAllCurrencies();
      setState(() {
        allCurrencies = model.allCurrencies;
      });
    } catch (e) {
      // debugPrint("⚠️ Error fetching currencies: $e");
    }
  }

  /// **🔍 Filter currencies based on search input**
  _filterCurrencies() {
    String query = _searchController.text.toLowerCase();
    if (query.length >= 3) {
      setState(() {
        filteredCurrencies = allCurrencies.where((currency) {
          return currency["name"].toLowerCase().startsWith(query) ||
              currency["symbol"].toLowerCase().startsWith(query);
        }).toList();
      });
    } else {
      setState(() {
        filteredCurrencies = [];
      });
    }
  }

  /// **🔄 Reset search**
  void _resetSearch() {
    setState(() {
      isSearching = false;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<TradeHomeViewModel>(
      onModelReady: (model) => _tabController.animateTo(model.selectedIndex),
      builder: (context, model, child) => StatefulWrapper(
        onInit: () {
          _tabController.addListener(() {
            model.onItemTapped(_tabController.index);
          });
        },
        child: VisibilityDetector(
          key: const Key('home-ui'),
          onVisibilityChanged: (visibilityInfo) {
            if (visibilityInfo.visibleFraction == 1) {
              model.checkIndexCache();
              _tabController.animateTo(model.selectedIndex);
            }
          },
          child: SafeArea(
            child: DefaultTabController(
              length: 1,
              child: Scaffold(
                backgroundColor: AppColors.bgColor,
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(70),
                  child: AppBar(
                    automaticallyImplyLeading: false,
                    elevation: 0,
                    backgroundColor: AppColors.bgColor,
                    leading: isSearching
                        ? IconButton(
                            icon: Icon(Icons.arrow_back_ios,
                                color: AppColors.grey),
                            onPressed: _resetSearch,
                          )
                        : Row(
                            children: [
                              14.sbW,
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, Routes.navDrawerRoute);
                                },
                                child: SvgPicture.asset('menu-icon'.svg),
                              ),
                            ],
                          ),
                    title: isSearching
                        ? _buildSearchField()
                        : _buildDefaultTitle(),
                    actions: [
                      if (!isSearching)
                        InkWell(
                          onTap: () {
                            setState(() {
                              isSearching = true;
                              _searchController.clear();
                            });
                          },
                          child: SvgPicture.asset('search'.svg),
                        ),
                      14.sbW,
                    ],
                  ),
                ),
                body: isSearching ? _buildSearchResults() : _buildTabContent(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// **🔹 Default AppBar Title**
  Widget _buildDefaultTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 35,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xffF5F5F7),
            border: Border.all(color: const Color(0xffD9D9D8)),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 0),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8.0),
            ),
            labelColor: AppColors.bgContrast,
            unselectedLabelColor: AppColors.textLight,
            tabs: [
              Tab(
                  child: AutoSizeText('Crypto',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700))),

              // Tab(
              //   child: AutoSizeText(
              //     'GiftCard',
              //     style: GoogleFonts.plusJakartaSans(
              //       fontWeight: FontWeight.w700,
              //       color: isGiftCardEnabled
              //           ? AppColors.bgContrast
              //           : AppColors.textLight.withOpacity(0.4),
              //     ),
              //   ),
              // ),

              // Tab(
              //     child: AutoSizeText('GiftCard',
              //         style: GoogleFonts.plusJakartaSans(
              //             fontWeight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    );
  }

  /// **🔹 Search Field UI**
  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.only(right: 10, left: 5),
      child: Container(
        decoration: BoxDecoration(
          color: searchFieldColor,
          border: Border.all(color: AppColors.bgColor),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 15),
        child: Row(
          children: [
            SvgPicture.asset('search'.svg),
            SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                cursorHeight: 16,
                cursorWidth: 2,
                cursorColor: AppColors.textLight,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: AppTextStyle.paragraphMd,
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: _resetSearch,
                child: Icon(Icons.close, color: AppColors.textLight),
              ),
          ],
        ),
      ),
    );
  }

  /// **🔹 TabBar Content (Hidden When Searching)**
  Widget _buildTabContent() {
    return isSearching
        ? SizedBox.shrink()
        : TabBarView(
            controller: _tabController,
            children: const [
              CryptoTradePage(),
            ],
          );
  }

  // / **🔹 Search Results**

  Widget _buildSearchResults() {
    return Container(
      margin: EdgeInsets.all(10),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: filteredCurrencies.map((currency) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: 15,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _navigateToCurrency(currency),
                  child: Image.network(
                    currency["image"],
                    width: 52,
                    height: 52,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.error, size: 52, color: Colors.red);
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _navigateToCurrency(currency),
                        child: Text(
                          currency["name"],
                          style: AppTextStyle.headingHeading3,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        currency["symbol"].toUpperCase(),
                        style: AppTextStyle.paragraphSm.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _navigateToCurrency(Map<String, dynamic> currency) {
    Navigator.pushNamed(context, Routes.currencyViewPageRoute,
        arguments: currency);
  }
}
