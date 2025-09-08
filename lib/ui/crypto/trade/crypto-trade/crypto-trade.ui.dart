// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
// import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/cryptoTabsEnum.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';

// class CryptoTradePage extends StatefulWidget {
//   const CryptoTradePage({super.key});

//   @override
//   State<CryptoTradePage> createState() => _CryptoTradePageState();
// }

// class _CryptoTradePageState extends State<CryptoTradePage> {
//   ValueNotifier<CryptoTabsEnum> selectedTab = ValueNotifier(CryptoTabsEnum.all);

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<CryptoWalletViewModel>(
//       onModelReady: (model) {
//         // Fetch initial data for the "All" tab
//         model.fetchAllCurrencies();
//       },
//       builder: (context, model, child) => SingleChildScrollView(
//         child: Container(
//           decoration: const BoxDecoration(color: AppColors.bgColor),
//           padding: EdgeInsets.symmetric(horizontal: 16.w),
//           child: ValueListenableBuilder(
//             valueListenable: selectedTab,
//             builder: (context, tab, _) => Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 header("Trade", usePadding: false),
//                 12.sbH,
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: CryptoTabsEnum.values
//                       .map((e) => GestureDetector(
//                             onTap: () {
//                               selectedTab.value = e;
//                               // Fetch data for the selected tab
//                               switch (e) {
//                                 case CryptoTabsEnum.all:
//                                   model.fetchAllCurrencies();
//                                   break;
//                                 case CryptoTabsEnum.watchlist:
//                                   model.fetchWatchlistCurrencies();
//                                   break;
//                                 case CryptoTabsEnum.topMovers:
//                                   model.fetchTopMoversCurrencies();
//                                   break;
//                               }
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                   vertical: 8, horizontal: 16),
//                               decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(18),
//                                   color: tab == e
//                                       ? AppColors.moderateBlue
//                                       : Colors.transparent,
//                                   border: Border.all(
//                                       color: tab == e
//                                           ? Colors.transparent
//                                           : AppColors.accentColor,
//                                       width: 2)),
//                               child: Row(
//                                 children: [
//                                   if (e.icon != null)
//                                     SvgPicture.asset(
//                                         "${e.icon}${tab == e ? "white" : "blue"}"
//                                             .svg),
//                                   if (e.icon != null) 8.sbW,
//                                   Text(
//                                     e.title!,
//                                     style: AppTextStyle.labelMdBold.copyWith(
//                                         color: tab == e
//                                             ? AppColors.white
//                                             : AppColors.moderateBlue),
//                                   )
//                                 ],
//                               ),
//                             ),
//                           ))
//                       .toList(),
//                 ),
//                 12.sbH,
//                 body(tab, model),
//                 50.sbH,
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget body(CryptoTabsEnum e, CryptoWalletViewModel model) {
//     switch (e) {
//       case CryptoTabsEnum.all:
//         return AllTrade(
//           list: model.allCurrencies,
//           index: 0,
//         );
//       case CryptoTabsEnum.watchlist:
//         return AllTrade(
//           list: model.watchlistCurrencies,
//           index: 1,
//         );
//       case CryptoTabsEnum.topMovers:
//         return AllTrade(
//           list: model.topMoversCurrencies,
//           index: 2,
//         );
//       default:
//         return AllTrade(
//           list: model.allCurrencies,
//           index: 0,
//         );
//     }
//   }
// }

// class AllTrade extends StatelessWidget {
//   final int index;
//   final List<Map<String, dynamic>> list;
//   const AllTrade({super.key, required this.list, this.index = 0});

//   @override
//   Widget build(BuildContext context) {
//     return (list.isNotEmpty)
//         ? Column(
//             children: list
//                 .map((e) => GestureDetector(
//                       onTap: () => Navigator.pushNamed(
//                           context, Routes.currencyViewPageRoute,
//                           arguments: e),
//                       behavior: HitTestBehavior.opaque,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Row(
//                               children: [
//                                 Image.network(
//                                   e["image"] ?? "",
//                                   height: 24,
//                                   width: 24,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Icon(Icons.error_outline,
//                                         size: 24); // Fallback widget
//                                   },
//                                 ),
//                                 16.sbW,
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       e["name"] ??
//                                           "", // Use the name from the data
//                                       style: AppTextStyle.labelMdRegular
//                                           .copyWith(
//                                               color: AppColors.bgContrast),
//                                     ),
//                                     10.sbH,
//                                     Text(
//                                       e["symbol"] ??
//                                           "", // Use the symbol from the data
//                                       style: AppTextStyle.labelXsRegular
//                                           .copyWith(color: AppColors.textLight),
//                                     ),
//                                   ],
//                                 ),
//                                 const Spacer(),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       "\$${e["currentPrice"] ?? 0}", // Use the price from the data
//                                       style: AppTextStyle.paragraphMd.copyWith(
//                                           color: AppColors.bgContrast),
//                                     ),
//                                     10.sbH,
//                                     Text(
//                                       "${e["percentageChange24h"] ?? 0}%", // Use the percentage change from the data
//                                       style: AppTextStyle.labelXsRegular
//                                           .copyWith(
//                                               color:
//                                                   (e["percentageChange24h"] ??
//                                                               0) >=
//                                                           0
//                                                       ? Colors.green
//                                                       : Colors.red),
//                                     ),
//                                   ],
//                                 )
//                               ],
//                             ),
//                             4.sbH,
//                             const Divider(),
//                           ],
//                         ),
//                       ),
//                     ))
//                 .toList())
//         : emptyState(index);
//   }

//   Widget emptyState(int index) {
//     switch (index) {
//       case 0:
//         return Center(child: Text("No data available for 'All' tab."));
//       case 1:
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             200.sbH,
//             SvgPicture.asset('fav-empty-state'.svg),
//             16.sbH,
//             Text(
//               "Your watchlist is empty.",
//               style: AppTextStyle.labelMdRegular
//                   .copyWith(color: AppColors.textLight),
//             ),
//           ],
//         );
//       case 2:
//         return Center(child: Text("No data available for 'Top Movers' tab."));
//       default:
//         return Center(child: Text("No data available."));
//     }
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
// import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/cryptoTabsEnum.dart';
// import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';

// class CryptoTradePage extends StatefulWidget {
//   const CryptoTradePage({super.key});

//   @override
//   State<CryptoTradePage> createState() => _CryptoTradePageState();
// }

// class _CryptoTradePageState extends State<CryptoTradePage> {
//   ValueNotifier<CryptoTabsEnum> selectedTab = ValueNotifier(CryptoTabsEnum.all);

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<CryptoMarketViewModel>(
//       onModelReady: (model) {
//         // Initialize with cached data first, then fetch fresh data
//         model.init();
//       },
//       builder: (context, model, child) => SingleChildScrollView(
//         child: Container(
//           decoration: const BoxDecoration(color: AppColors.bgColor),
//           padding: EdgeInsets.symmetric(horizontal: 16.w),
//           child: ValueListenableBuilder(
//             valueListenable: selectedTab,
//             builder: (context, tab, _) => Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 header("Trade", usePadding: false),
//                 12.sbH,
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: CryptoTabsEnum.values
//                       .map((e) => GestureDetector(
//                             onTap: () {
//                               selectedTab.value = e;
//                               // Fetch data for the selected tab
//                               switch (e) {
//                                 case CryptoTabsEnum.all:
//                                   model.fetchAllCurrencies();
//                                   break;
//                                 case CryptoTabsEnum.watchlist:
//                                   model.fetchWatchlistCurrencies();
//                                   break;
//                                 case CryptoTabsEnum.topMovers:
//                                   model.fetchTopMoversCurrencies();
//                                   break;
//                               }
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                   vertical: 8, horizontal: 16),
//                               decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(18),
//                                   color: tab == e
//                                       ? AppColors.moderateBlue
//                                       : Colors.transparent,
//                                   border: Border.all(
//                                       color: tab == e
//                                           ? Colors.transparent
//                                           : AppColors.accentColor,
//                                       width: 2)),
//                               child: Row(
//                                 children: [
//                                   if (e.icon != null)
//                                     SvgPicture.asset(
//                                         "${e.icon}${tab == e ? "white" : "blue"}"
//                                             .svg),
//                                   if (e.icon != null) 8.sbW,
//                                   Text(
//                                     e.title!,
//                                     style: AppTextStyle.labelMdBold.copyWith(
//                                         color: tab == e
//                                             ? AppColors.white
//                                             : AppColors.moderateBlue),
//                                   )
//                                 ],
//                               ),
//                             ),
//                           ))
//                       .toList(),
//                 ),
//                 12.sbH,
//                 body(tab, model),
//                 50.sbH,
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // 🚀 FIX: Changed parameter type from CryptoWalletViewModel to CryptoMarketViewModel
//   Widget body(CryptoTabsEnum e, CryptoMarketViewModel model) {
//     switch (e) {
//       case CryptoTabsEnum.all:
//         return AllTrade(
//           list: model.allCurrencies,
//           index: 0,
//         );
//       case CryptoTabsEnum.watchlist:
//         return AllTrade(
//           list: model.watchlistCurrencies,
//           index: 1,
//         );
//       case CryptoTabsEnum.topMovers:
//         return AllTrade(
//           list: model.topMoversCurrencies,
//           index: 2,
//         );
//       default:
//         return AllTrade(
//           list: model.allCurrencies,
//           index: 0,
//         );
//     }
//   }
// }

// // Keep your AllTrade class exactly the same - no changes needed
// class AllTrade extends StatelessWidget {
//   final int index;
//   final List<Map<String, dynamic>> list;
//   const AllTrade({super.key, required this.list, this.index = 0});

//   @override
//   Widget build(BuildContext context) {
//     return (list.isNotEmpty)
//         ? Column(
//             children: list
//                 .map((e) => GestureDetector(
//                       onTap: () => Navigator.pushNamed(
//                           context, Routes.currencyViewPageRoute,
//                           arguments: e),
//                       behavior: HitTestBehavior.opaque,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Row(
//                               children: [
//                                 Image.network(
//                                   e["image"] ?? "",
//                                   height: 24,
//                                   width: 24,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Icon(Icons.error_outline, size: 24);
//                                   },
//                                 ),
//                                 16.sbW,
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       e["name"] ?? "",
//                                       style: AppTextStyle.labelMdRegular
//                                           .copyWith(
//                                               color: AppColors.bgContrast),
//                                     ),
//                                     10.sbH,
//                                     Text(
//                                       e["symbol"] ?? "",
//                                       style: AppTextStyle.labelXsRegular
//                                           .copyWith(color: AppColors.textLight),
//                                     ),
//                                   ],
//                                 ),
//                                 const Spacer(),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       "\$${e["currentPrice"] ?? 0}",
//                                       style: AppTextStyle.paragraphMd.copyWith(
//                                           color: AppColors.bgContrast),
//                                     ),
//                                     10.sbH,
//                                     Text(
//                                       "${e["percentageChange24h"] ?? 0}%",
//                                       style: AppTextStyle.labelXsRegular
//                                           .copyWith(
//                                               color:
//                                                   (e["percentageChange24h"] ??
//                                                               0) >=
//                                                           0
//                                                       ? Colors.green
//                                                       : Colors.red),
//                                     ),
//                                   ],
//                                 )
//                               ],
//                             ),
//                             4.sbH,
//                             const Divider(),
//                           ],
//                         ),
//                       ),
//                     ))
//                 .toList())
//         : emptyState(index);
//   }

//   Widget emptyState(int index) {
//     switch (index) {
//       case 0:
//         return Center(child: Text("No data available for 'All' tab."));
//       case 1:
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             200.sbH,
//             SvgPicture.asset('fav-empty-state'.svg),
//             16.sbH,
//             Text(
//               "Your watchlist is empty.",
//               style: AppTextStyle.labelMdRegular
//                   .copyWith(color: AppColors.textLight),
//             ),
//           ],
//         );
//       case 2:
//         return Center(child: Text("No data available for 'Top Movers' tab."));
//       default:
//         return Center(child: Text("No data available."));
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/cryptoTabsEnum.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class CryptoTradePage extends StatefulWidget {
  const CryptoTradePage({super.key});

  @override
  State<CryptoTradePage> createState() => _CryptoTradePageState();
}

class _CryptoTradePageState extends State<CryptoTradePage> {
  ValueNotifier<CryptoTabsEnum> selectedTab = ValueNotifier(CryptoTabsEnum.all);

  @override
  Widget build(BuildContext context) {
    return BaseView<CryptoMarketViewModel>(
      onModelReady: (model) {
        // Initialize with cached data first, then fetch fresh data
        model.init();
      },
      builder: (context, model, child) => SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(color: AppColors.bgColor),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: ValueListenableBuilder(
            valueListenable: selectedTab,
            builder: (context, tab, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header("Trade", usePadding: false),
                12.sbH,
                // 🚀 FIX: Use Flexible tabs with proper spacing
                Row(
                  children: CryptoTabsEnum.values.asMap().entries.map((entry) {
                    final index = entry.key;
                    final e = entry.value;
                    final isLast = index == CryptoTabsEnum.values.length - 1;

                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                            right: isLast ? 0 : 8.w), // No margin on last item
                        child: GestureDetector(
                          onTap: () {
                            selectedTab.value = e;
                            // Fetch data for the selected tab
                            switch (e) {
                              case CryptoTabsEnum.all:
                                model.fetchAllCurrencies();
                                break;
                              case CryptoTabsEnum.watchlist:
                                model.fetchWatchlistCurrencies();
                                break;
                              case CryptoTabsEnum.topMovers:
                                model.fetchTopMoversCurrencies();
                                break;
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 8.h,
                                horizontal: 8.w), // Reduced padding
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: tab == e
                                  ? AppColors.moderateBlue
                                  : Colors.transparent,
                              border: Border.all(
                                color: tab == e
                                    ? Colors.transparent
                                    : AppColors.accentColor,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (e.icon != null) ...[
                                  SvgPicture.asset(
                                    "${e.icon}${tab == e ? "white" : "blue"}"
                                        .svg,
                                    width: 16.w, // Fixed icon size
                                    height: 16.h,
                                  ),
                                  4.sbW, // Reduced spacing
                                ],
                                Flexible(
                                  child: Text(
                                    e.title!,
                                    style: AppTextStyle.labelMdBold.copyWith(
                                      color: tab == e
                                          ? AppColors.white
                                          : AppColors.moderateBlue,
                                      fontSize: 12.sp, // Smaller font size
                                    ),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                12.sbH,
                body(tab, model),
                50.sbH,
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Changed parameter type from CryptoWalletViewModel to CryptoMarketViewModel
  Widget body(CryptoTabsEnum e, CryptoMarketViewModel model) {
    switch (e) {
      case CryptoTabsEnum.all:
        return AllTrade(
          list: model.allCurrencies,
          index: 0,
        );
      case CryptoTabsEnum.watchlist:
        return AllTrade(
          list: model.watchlistCurrencies,
          index: 1,
        );
      case CryptoTabsEnum.topMovers:
        return AllTrade(
          list: model.topMoversCurrencies,
          index: 2,
        );
      default:
        return AllTrade(
          list: model.allCurrencies,
          index: 0,
        );
    }
  }
}

// Keep your AllTrade class exactly the same - no changes needed
class AllTrade extends StatelessWidget {
  final int index;
  final List<Map<String, dynamic>> list;
  const AllTrade({super.key, required this.list, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return (list.isNotEmpty)
        ? Column(
            children: list
                .map((e) => GestureDetector(
                      onTap: () => Navigator.pushNamed(
                          context, Routes.currencyViewPageRoute,
                          arguments: e),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Row(
                            //   children: [
                            //     Image.network(
                            //       e["image"] ?? "",
                            //       height: 24,
                            //       width: 24,
                            //       errorBuilder: (context, error, stackTrace) {
                            //         return Icon(Icons.error_outline, size: 24);
                            //       },
                            //     ),
                            //     16.sbW,
                            //     Column(
                            //       crossAxisAlignment: CrossAxisAlignment.start,
                            //       mainAxisSize: MainAxisSize.min,
                            //       children: [
                            //         Text(
                            //           e["name"] ?? "",
                            //           style: AppTextStyle.labelMdRegular
                            //               .copyWith(
                            //                   color: AppColors.bgContrast),
                            //         ),
                            //         10.sbH,
                            //         Text(
                            //           e["symbol"] ?? "",
                            //           style: AppTextStyle.labelXsRegular
                            //               .copyWith(color: AppColors.textLight),
                            //         ),
                            //       ],
                            //     ),
                            //     const Spacer(),
                            //     Column(
                            //       crossAxisAlignment: CrossAxisAlignment.end,
                            //       mainAxisSize: MainAxisSize.min,
                            //       children: [
                            //         Text(
                            //           "\$${e["currentPrice"] ?? 0}",
                            //           style: AppTextStyle.paragraphMd.copyWith(
                            //               color: AppColors.bgContrast),
                            //         ),
                            //         10.sbH,
                            //         Text(
                            //           "${e["percentageChange24h"] ?? 0}%",
                            //           style: AppTextStyle.labelXsRegular
                            //               .copyWith(
                            //                   color:
                            //                       (e["percentageChange24h"] ??
                            //                                   0) >=
                            //                               0
                            //                           ? Colors.green
                            //                           : Colors.red),
                            //         ),
                            //       ],
                            //     )
                            //   ],
                            // ),

                            Row(
                              children: [
                                Image.network(
                                  e["image"] ?? "",
                                  height: 24,
                                  width: 24,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.error_outline, size: 24);
                                  },
                                ),
                                16.sbW,
                                Expanded(
                                  // 🚀 FIX: Wrap in Expanded
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        e["name"] ?? "",
                                        style: AppTextStyle.labelMdRegular
                                            .copyWith(
                                                color: AppColors.bgContrast),
                                        overflow: TextOverflow
                                            .ellipsis, // 🚀 FIX: Add ellipsis
                                        maxLines: 1, // 🚀 FIX: Single line only
                                      ),
                                      10.sbH,
                                      Text(
                                        e["symbol"] ?? "",
                                        style: AppTextStyle.labelXsRegular
                                            .copyWith(
                                                color: AppColors.textLight),
                                      ),
                                    ],
                                  ),
                                ),
                                8.sbW, // 🚀 FIX: Add small spacing
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "\$${e["currentPrice"] ?? 0}",
                                      style: AppTextStyle.paragraphMd.copyWith(
                                          color: AppColors.bgContrast),
                                    ),
                                    10.sbH,
                                    Text(
                                      "${e["percentageChange24h"] ?? 0}%",
                                      style: AppTextStyle.labelXsRegular
                                          .copyWith(
                                              color:
                                                  (e["percentageChange24h"] ??
                                                              0) >=
                                                          0
                                                      ? Colors.green
                                                      : Colors.red),
                                    ),
                                  ],
                                )
                              ],
                            ),
                            4.sbH,
                            const Divider(),
                          ],
                        ),
                      ),
                    ))
                .toList())
        : emptyState(index);
  }

  Widget emptyState(int index) {
    switch (index) {
      case 0:
        // return Center(
        //   child: SvgPicture.asset('empty-icon'.svg),
        // );
        // return Center(child: Text("No data available for 'All' tab."));
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              100.sbH,
              SvgPicture.asset('empty-icon'.svg),
              36.sbH,
              const Text(
                "It's empty here.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        );

      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            200.sbH,
            SvgPicture.asset('fav-empty-state'.svg),
            16.sbH,
            // Text(
            //   "Your watchlist is empty.",
            //   style: AppTextStyle.labelMdRegular
            //       .copyWith(color: AppColors.textLight),
            // ),
          ],
        );
      case 2:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              100.sbH,
              SvgPicture.asset('empty-icon'.svg),
              36.sbH,
              const Text(
                "It's empty here.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        );
      default:
        return Center(child: Text("No data available."));
    }
  }
}
