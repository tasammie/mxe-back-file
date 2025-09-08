// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart' hide Badge;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.ui.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/statefull-wrapper.dart';
// import 'package:visibility_detector/visibility_detector.dart';

// class CryptoHomePage extends StatefulWidget {
//   final Function()? function;
//   const CryptoHomePage({Key? key, this.function}) : super(key: key);

//   @override
//   _CryptoHomePageState createState() => _CryptoHomePageState();
// }

// class _CryptoHomePageState extends State<CryptoHomePage>
//     with SingleTickerProviderStateMixin {
//   @override
//   void initState() {
//     _scrollController = ScrollController();
//     _scrollController.addListener(_scrollListener);
//     _tabController = TabController(length: 2, vsync: this);
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<CryptoHomeTabViewModel>(
//       // useTouchListener: false,
//       onModelReady: (m) => {_tabController.animateTo(m.selectedIndex)},
//       builder: (context, model, child) => StatefulWrapper(
//         onInit: () {
//           _tabController.addListener(() {
//             _smoothScrollToTop();
//             model.onItemTapped(_tabController.index);
//           });

//           // _tabController.
//         },
//         child: VisibilityDetector(
//           key: const Key('home-ui'),
//           onVisibilityChanged: (visibilityInfo) {
//             if (visibilityInfo.visibleFraction == 1) {
//               model.checkIndexCache();
//               _tabController.animateTo(model.selectedIndex);
//             }
//           },
//           child: DefaultTabController(
//               length: 2,
//               child: Scaffold(
//                   backgroundColor: AppColors.bgColor,
//                   appBar: AppBar(
//                     automaticallyImplyLeading: false,
//                     elevation: 0,
//                     backgroundColor: AppColors.bgColor,
//                     leading: Row(
//                       children: [
//                         14.sbW,
//                         GestureDetector(
//                           onTap: () {
//                             Navigator.pushNamed(
//                                 context, Routes.profilePageRoute);
//                             // Navigator.pushNamed(
//                             //     context, Routes.cryptoNavDrawerRoute);
//                           },
//                           child: SvgPicture.asset('menu-icon'.svg),
//                         ),
//                       ],
//                     ),
//                     title: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 4),
//                       child: SizedBox(
//                         height: 35,
//                         child: Container(
//                           decoration: BoxDecoration(
//                               color: const Color(0xffF5F5F7),
//                               border:
//                                   Border.all(color: const Color(0xffD9D9D8)),
//                               borderRadius: BorderRadius.circular(8)),
//                           padding: const EdgeInsets.symmetric(
//                               vertical: 2, horizontal: 0),
//                           child: TabBar(
//                             enableFeedback: false,
//                             automaticIndicatorColorAdjustment: false,
//                             splashFactory: NoSplash.splashFactory,
//                             overlayColor: MaterialStateProperty.resolveWith(
//                               (Set states) {
//                                 return states.contains(MaterialState.focused)
//                                     ? null
//                                     : Colors.transparent;
//                               },
//                             ),
//                             controller: _tabController,
//                             indicatorWeight: 0,
//                             indicatorSize: TabBarIndicatorSize.tab,
//                             padding: const EdgeInsets.symmetric(
//                                 vertical: 1, horizontal: 4),
//                             indicatorPadding: EdgeInsets.zero,
//                             labelPadding: EdgeInsets.zero,
//                             onTap: (index) => model.onItemTapped(index),
//                             indicator: BoxDecoration(
//                                 color: AppColors.white,
//                                 borderRadius: BorderRadius.circular(8.0)),
//                             labelColor: AppColors.bgContrast,
//                             unselectedLabelColor: AppColors.textLight,
//                             tabs: [
//                               Tab(
//                                 child: Padding(
//                                   padding: EdgeInsets.symmetric(
//                                       horizontal: 8.w, vertical: 4.h),
//                                   child: AutoSizeText(
//                                     'Finance',
//                                     style: GoogleFonts.plusJakartaSans(
//                                       fontWeight: FontWeight.w700,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               Tab(
//                                 child: Padding(
//                                   padding: EdgeInsets.symmetric(
//                                       horizontal: 6.w, vertical: 2.h),
//                                   child: AutoSizeText(
//                                     'Wallets',
//                                     style: GoogleFonts.plusJakartaSans(
//                                       fontWeight: FontWeight.w700,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     actions: [
//                       InkWell(
//                         onTap: () => Navigator.pushNamed(
//                             context, Routes.cryptoNotificationsPageRoute),
//                         child: SvgPicture.asset('notification-icon'.svg),
//                       ),
//                       14.sbW
//                     ],
//                   ),
//                   body: NestedScrollView(
//                     controller: _scrollController,
//                     body: TabBarView(
//                       controller: _tabController,
//                       children: const [FinancePage(), CryptoWalletPage()],
//                     ),
//                     headerSliverBuilder:
//                         (BuildContext context, bool innerBoxIsScrolled) {
//                       return [
//                         const SliverToBoxAdapter(
//                           child: Text(""),
//                         )
//                       ];
//                     },
//                   ))),
//         ),
//       ),
//     );
//   }

//   late TabController _tabController;
//   late ScrollController _scrollController;
//   bool fixedScroll = false;

//   _scrollListener() {
//     if (fixedScroll) {
//       _scrollController.jumpTo(0);
//     }
//   }

//   _smoothScrollToTop() {
//     _scrollController.animateTo(
//       0,
//       duration: const Duration(microseconds: 300),
//       curve: Curves.ease,
//     );

//     setState(() {
//       fixedScroll = _tabController.index == 2;
//     });
//   }
// }

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart' hide Badge;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/crypto/intro/crypto-onboarding.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.ui.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/statefull-wrapper.dart';
// import 'package:visibility_detector/visibility_detector.dart';

// class CryptoHomePage extends StatefulWidget {
//   final Function()? function;
//   const CryptoHomePage({Key? key, this.function}) : super(key: key);

//   @override
//   _CryptoHomePageState createState() => _CryptoHomePageState();
// }

// class _CryptoHomePageState extends State<CryptoHomePage>
//     with SingleTickerProviderStateMixin {
//   late TabController tabController;
//   late ScrollController scrollController;

//   @override
//   void initState() {
//     super.initState();
//     scrollController = ScrollController();
//     scrollController.addListener(scrollListener);
//     tabController = TabController(length: 2, vsync: this);
//     debugPrint("🚀 CryptoHomePage: Initialized");
//   }

//   @override
//   void dispose() {
//     tabController.dispose();
//     scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<CryptoHomeTabViewModel>(
//       onModelReady: (m) {
//         debugPrint(
//             "🚀 CryptoHomePage: Model ready, selectedIndex = ${m.selectedIndex}");
//         tabController.animateTo(m.selectedIndex);
//       },
//       builder: (context, model, child) => StatefulWrapper(
//         onInit: () {
//           tabController.addListener(() {
//             debugPrint(
//                 "🚀 CryptoHomePage: Tab changed to ${tabController.index}");
//             smoothScrollToTop();
//             model.onItemTapped(tabController.index);
//           });
//         },
//         child: VisibilityDetector(
//           key: const Key('crypto-home-ui'),
//           onVisibilityChanged: (visibilityInfo) {
//             if (visibilityInfo.visibleFraction == 1) {
//               debugPrint("🚀 CryptoHomePage: Became visible");
//               model.checkIndexCache();
//               tabController.animateTo(model.selectedIndex);
//             }
//           },
//           child: DefaultTabController(
//             length: 2,
//             child: Scaffold(
//               backgroundColor: AppColors.bgColor,
//               appBar: AppBar(
//                 automaticallyImplyLeading: false,
//                 elevation: 0,
//                 backgroundColor: AppColors.bgColor,
//                 leading: Row(
//                   children: [
//                     14.sbW,
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pushNamed(context, Routes.profilePageRoute);
//                       },
//                       child: SvgPicture.asset('menu-icon'.svg),
//                     ),
//                   ],
//                 ),
//                 title: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 4),
//                   child: SizedBox(
//                     height: 35,
//                     child: Container(
//                       decoration: BoxDecoration(
//                           color: const Color(0xffF5F5F7),
//                           border: Border.all(color: const Color(0xffD9D9D8)),
//                           borderRadius: BorderRadius.circular(8)),
//                       padding: const EdgeInsets.symmetric(
//                           vertical: 2, horizontal: 0),
//                       child: TabBar(
//                         enableFeedback: false,
//                         automaticIndicatorColorAdjustment: false,
//                         splashFactory: NoSplash.splashFactory,
//                         overlayColor: MaterialStateProperty.resolveWith(
//                           (Set states) {
//                             return states.contains(MaterialState.focused)
//                                 ? null
//                                 : Colors.transparent;
//                           },
//                         ),
//                         controller: tabController,
//                         indicatorWeight: 0,
//                         indicatorSize: TabBarIndicatorSize.tab,
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 1, horizontal: 4),
//                         indicatorPadding: EdgeInsets.zero,
//                         labelPadding: EdgeInsets.zero,
//                         onTap: (index) {
//                           debugPrint("🚀 CryptoHomePage: Tab tapped: $index");
//                           model.onItemTapped(index);
//                         },
//                         indicator: BoxDecoration(
//                             color: AppColors.white,
//                             borderRadius: BorderRadius.circular(8.0)),
//                         labelColor: AppColors.bgContrast,
//                         unselectedLabelColor: AppColors.textLight,
//                         tabs: [
//                           Tab(
//                             child: Padding(
//                               padding: EdgeInsets.symmetric(
//                                   horizontal: 8.w, vertical: 4.h),
//                               child: AutoSizeText(
//                                 'Finance',
//                                 style: GoogleFonts.plusJakartaSans(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           Tab(
//                             child: Padding(
//                               padding: EdgeInsets.symmetric(
//                                   horizontal: 6.w, vertical: 2.h),
//                               child: AutoSizeText(
//                                 'Wallets',
//                                 style: GoogleFonts.plusJakartaSans(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 actions: [
//                   InkWell(
//                     onTap: () => Navigator.pushNamed(
//                         context, Routes.cryptoNotificationsPageRoute),
//                     child: SvgPicture.asset('notification-icon'.svg),
//                   ),
//                   14.sbW
//                 ],
//               ),
//               // FIXED: Use IndexedStack instead of NestedScrollView/TabBarView
//               // body: IndexedStack(
//               //   index: model.selectedIndex,
//               //   children: [
//               //     // Finance tab
//               //     SingleChildScrollView(
//               //       controller: scrollController,
//               //       physics: const AlwaysScrollableScrollPhysics(),
//               //       child: const FinancePage(),
//               //     ),
//               //     // Wallet tab - Show crypto wallet directly
//               //     const CryptoWalletPage(),
//               //   ],
//               // ),
//               body: IndexedStack(
//                 index: model.selectedIndex,
//                 children: [
//                   // Finance tab
//                   SingleChildScrollView(
//                     controller: scrollController,
//                     physics: const AlwaysScrollableScrollPhysics(),
//                     child: const FinancePage(),
//                   ),
//                   // Wallet tab - Show crypto wallet with onboarding wrapper
//                   const CryptoWalletWrapper(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   bool fixedScroll = false;

//   scrollListener() {
//     if (fixedScroll) {
//       scrollController.jumpTo(0);
//     }
//   }

//   smoothScrollToTop() {
//     if (scrollController.hasClients) {
//       scrollController.animateTo(
//         0,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.ease,
//       );
//     }

//     setState(() {
//       fixedScroll = tabController.index == 2;
//     });
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
import 'package:mxe_mobile/ui/crypto/intro/crypto-onboarding.dart';
import 'package:mxe_mobile/ui/home/finance/finance.ui.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/statefull-wrapper.dart';
import 'package:visibility_detector/visibility_detector.dart';

class CryptoHomePage extends StatefulWidget {
  final Function()? function;
  const CryptoHomePage({Key? key, this.function}) : super(key: key);

  @override
  _CryptoHomePageState createState() => _CryptoHomePageState();
}

class _CryptoHomePageState extends State<CryptoHomePage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late ScrollController scrollController;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    scrollController.addListener(scrollListener);
    // FIXED: Start TabController at index 1 (Wallets tab)
    tabController = TabController(length: 2, vsync: this, initialIndex: 1);
    debugPrint("🚀 CryptoHomePage: Initialized with TabController index 1");
  }

  @override
  void dispose() {
    tabController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<CryptoHomeTabViewModel>(
      onModelReady: (m) {
        debugPrint(
            "🚀 CryptoHomePage: Model ready, selectedIndex = ${m.selectedIndex}");
        // FIXED: Force the TabController to match the ViewModel's selectedIndex
        WidgetsBinding.instance.addPostFrameCallback((_) {
          debugPrint(
              "🚀 CryptoHomePage: Forcing TabController to index ${m.selectedIndex}");
          tabController.index = m.selectedIndex;
        });
      },
      builder: (context, model, child) => StatefulWrapper(
        onInit: () {
          tabController.addListener(() {
            debugPrint(
                "🚀 CryptoHomePage: Tab changed to ${tabController.index}");
            // FIXED: Prevent calling onItemTapped during programmatic changes
            if (!tabController.indexIsChanging) {
              model.onItemTapped(tabController.index);
            }
            smoothScrollToTop();
          });
        },
        child: VisibilityDetector(
          key: const Key('crypto-home-ui'),
          onVisibilityChanged: (visibilityInfo) {
            if (visibilityInfo.visibleFraction == 1) {
              debugPrint("🚀 CryptoHomePage: Became visible");
              model.checkIndexCache();
              // FIXED: Sync TabController when page becomes visible
              WidgetsBinding.instance.addPostFrameCallback((_) {
                debugPrint(
                    "🚀 CryptoHomePage: Forcing TabController to index ${model.selectedIndex} on visibility");
                tabController.index = model.selectedIndex;
              });
            }
          },
          child: DefaultTabController(
            length: 2,
            child: Scaffold(
              backgroundColor: AppColors.bgColor,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                elevation: 0,
                backgroundColor: AppColors.bgColor,
                leading: Row(
                  children: [
                    14.sbW,
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, Routes.profilePageRoute);
                      },
                      child: SvgPicture.asset('menu-icon'.svg),
                    ),
                  ],
                ),
                title: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    height: 35,
                    child: Container(
                      decoration: BoxDecoration(
                          color: const Color(0xffF5F5F7),
                          border: Border.all(color: const Color(0xffD9D9D8)),
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 0),
                      child: TabBar(
                        enableFeedback: false,
                        automaticIndicatorColorAdjustment: false,
                        splashFactory: NoSplash.splashFactory,
                        overlayColor: MaterialStateProperty.resolveWith(
                          (Set states) {
                            return states.contains(MaterialState.focused)
                                ? null
                                : Colors.transparent;
                          },
                        ),
                        controller: tabController,
                        indicatorWeight: 0,
                        indicatorSize: TabBarIndicatorSize.tab,
                        padding: const EdgeInsets.symmetric(
                            vertical: 1, horizontal: 4),
                        indicatorPadding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.zero,
                        onTap: (index) {
                          debugPrint("🚀 CryptoHomePage: Tab tapped: $index");
                          model.onItemTapped(index);
                        },
                        indicator: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(8.0)),
                        labelColor: AppColors.bgContrast,
                        unselectedLabelColor: AppColors.textLight,
                        tabs: [
                          Tab(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 4.h),
                              child: AutoSizeText(
                                'Finance',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          Tab(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 2.h),
                              child: AutoSizeText(
                                'Wallets',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  InkWell(
                    onTap: () => Navigator.pushNamed(
                        context, Routes.cryptoNotificationsPageRoute),
                    child: SvgPicture.asset('notification-icon'.svg),
                  ),
                  14.sbW
                ],
              ),
              // FIXED: Use model.selectedIndex to show correct page
              body: IndexedStack(
                index: model.selectedIndex,
                children: [
                  // Finance tab
                  SingleChildScrollView(
                    controller: scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: const FinancePage(),
                  ),
                  // Wallet tab - Show crypto wallet with onboarding wrapper
                  const CryptoWalletWrapper(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool fixedScroll = false;

  scrollListener() {
    if (fixedScroll) {
      scrollController.jumpTo(0);
    }
  }

  smoothScrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }

    setState(() {
      fixedScroll = tabController.index == 2;
    });
  }
}

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart' hide Badge;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/core/services/storage-service.dart'; // Add this import
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/locator.dart'; // Add this import
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
// import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.ui.dart';
// import 'package:mxe_mobile/ui/home/finance/finance.ui.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/statefull-wrapper.dart';
// import 'package:visibility_detector/visibility_detector.dart';

// class CryptoHomePage extends StatefulWidget {
//   final Function()? function;
//   const CryptoHomePage({Key? key, this.function}) : super(key: key);

//   @override
//   _CryptoHomePageState createState() => _CryptoHomePageState();
// }

// class _CryptoHomePageState extends State<CryptoHomePage>
//     with SingleTickerProviderStateMixin {
//   @override
//   void initState() {
//     _scrollController = ScrollController();
//     _scrollController.addListener(_scrollListener);
//     _tabController = TabController(length: 2, vsync: this);
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<CryptoHomeTabViewModel>(
//       onModelReady: (m) => {_tabController.animateTo(m.selectedIndex)},
//       builder: (context, model, child) => StatefulWrapper(
//         onInit: () {
//           _tabController.addListener(() {
//             _smoothScrollToTop();
//             model.onItemTapped(_tabController.index);
//           });
//         },
//         child: VisibilityDetector(
//           key: const Key('home-ui'),
//           onVisibilityChanged: (visibilityInfo) {
//             if (visibilityInfo.visibleFraction == 1) {
//               model.checkIndexCache();
//               _tabController.animateTo(model.selectedIndex);
//             }
//           },
//           child: DefaultTabController(
//               length: 2,
//               child: Scaffold(
//                   backgroundColor: AppColors.bgColor,
//                   appBar: AppBar(
//                     automaticallyImplyLeading: false,
//                     elevation: 0,
//                     backgroundColor: AppColors.bgColor,
//                     leading: Row(
//                       children: [
//                         14.sbW,
//                         GestureDetector(
//                           onTap: () {
//                             Navigator.pushNamed(
//                                 context, Routes.profilePageRoute);
//                           },
//                           child: SvgPicture.asset('menu-icon'.svg),
//                         ),
//                       ],
//                     ),
//                     title: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 4),
//                       child: SizedBox(
//                         height: 35,
//                         child: Container(
//                           decoration: BoxDecoration(
//                               color: const Color(0xffF5F5F7),
//                               border:
//                                   Border.all(color: const Color(0xffD9D9D8)),
//                               borderRadius: BorderRadius.circular(8)),
//                           padding: const EdgeInsets.symmetric(
//                               vertical: 2, horizontal: 0),
//                           child: TabBar(
//                             enableFeedback: false,
//                             automaticIndicatorColorAdjustment: false,
//                             splashFactory: NoSplash.splashFactory,
//                             overlayColor: MaterialStateProperty.resolveWith(
//                               (Set states) {
//                                 return states.contains(MaterialState.focused)
//                                     ? null
//                                     : Colors.transparent;
//                               },
//                             ),
//                             controller: _tabController,
//                             indicatorWeight: 0,
//                             indicatorSize: TabBarIndicatorSize.tab,
//                             padding: const EdgeInsets.symmetric(
//                                 vertical: 1, horizontal: 4),
//                             indicatorPadding: EdgeInsets.zero,
//                             labelPadding: EdgeInsets.zero,
//                             // 🚀 UPDATED: Check onboarding before tab switch
//                             onTap: (index) async {
//                               debugPrint(
//                                   "🔄 Tab tapped: $index"); // Add this debug
//                               if (index == 1) {
//                                 // Wallet tab
//                                 final storageService = getIt<StorageService>();
//                                 final hasSeenOnboarding = await storageService
//                                     .hasCryptoOnboardingBeenSeen();
//                                 if (!hasSeenOnboarding) {
//                                   await Navigator.pushNamed(
//                                       context, Routes.cryptoOnboarding);
//                                 }
//                               }
//                               model.onItemTapped(index);
//                               // Force tab controller to match the selected index
//                               _tabController.animateTo(model.selectedIndex);
//                             },
//                             indicator: BoxDecoration(
//                                 color: AppColors.white,
//                                 borderRadius: BorderRadius.circular(8.0)),
//                             labelColor: AppColors.bgContrast,
//                             unselectedLabelColor: AppColors.textLight,
//                             tabs: [
//                               Tab(
//                                 child: Padding(
//                                   padding: EdgeInsets.symmetric(
//                                       horizontal: 8.w, vertical: 4.h),
//                                   child: AutoSizeText(
//                                     'Finance',
//                                     style: GoogleFonts.plusJakartaSans(
//                                       fontWeight: FontWeight.w700,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               Tab(
//                                 child: Padding(
//                                   padding: EdgeInsets.symmetric(
//                                       horizontal: 6.w, vertical: 2.h),
//                                   child: AutoSizeText(
//                                     'Wallet',
//                                     style: GoogleFonts.plusJakartaSans(
//                                       fontWeight: FontWeight.w700,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     actions: [
//                       InkWell(
//                         onTap: () => Navigator.pushNamed(
//                             context, Routes.cryptoNotificationsPageRoute),
//                         child: SvgPicture.asset('notification-icon'.svg),
//                       ),
//                       14.sbW
//                     ],
//                   ),
//                   body: NestedScrollView(
//                     controller: _scrollController,
//                     body: TabBarView(
//                       controller: _tabController,
//                       children: const [FinancePage(), CryptoWalletPage()],
//                     ),
//                     headerSliverBuilder:
//                         (BuildContext context, bool innerBoxIsScrolled) {
//                       return [
//                         const SliverToBoxAdapter(
//                           child: Text(""),
//                         )
//                       ];
//                     },
//                   ))),
//         ),
//       ),
//     );
//   }

//   late TabController _tabController;
//   late ScrollController _scrollController;
//   bool fixedScroll = false;

//   _scrollListener() {
//     if (fixedScroll) {
//       _scrollController.jumpTo(0);
//     }
//   }

//   _smoothScrollToTop() {
//     _scrollController.animateTo(
//       0,
//       duration: const Duration(microseconds: 300),
//       curve: Curves.ease,
//     );

//     setState(() {
//       fixedScroll = _tabController.index == 2;
//     });
//   }
// }
