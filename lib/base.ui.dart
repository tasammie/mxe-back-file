// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:provider/provider.dart';

// import 'base.vm.dart';

// class BaseView<T extends BaseViewModel> extends StatefulWidget {
//   final Widget Function(BuildContext context, T model, Widget? child)? builder;
//   final Function(T)? onModelReady;
//   const BaseView({Key? key, this.builder, this.onModelReady}) : super(key: key);

//   @override
//   _BaseViewState<T> createState() => _BaseViewState<T>();
// }

// class _BaseViewState<T extends BaseViewModel> extends State<BaseView<T>> {
//   T model = getIt<T>();

//   @override
//   void initState() {
//     super.initState();
//     if (widget.onModelReady != null) {
//       widget.onModelReady!(model);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider<T>(
//       create: (_) => model,
//       child: Consumer<T>(
//         builder: (_, model, __) => Stack(
//           children: [
//             widget.builder!.call(_, model, __),
//             if (model.isLoading)
//               Stack(children: [
//                 BackdropFilter(
//                   filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
//                   child: ModalBarrier(
//                     color: Colors.white.withOpacity(.7),
//                     dismissible: false,
//                   ),
//                 ),
//                 Center(
//                     child: Image.asset(
//                   "assets/animation/Loader.gif",
//                   height: 100,
//                   width: 100,
//                 ))
//               ])
//             else
//               const SizedBox(),
//             if (model.hasError)
//               Scaffold(
//                 backgroundColor: Colors.transparent,
//                 body: Stack(children: [
//                   ModalBarrier(
//                     color: Colors.black12.withOpacity(.8),
//                     dismissible: false,
//                   ),
//                   Center(
//                       child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       const Spacer(),
//                       50.sbH,
//                       Text(
//                         model.errorMessage!,
//                         style: TextStyle(
//                             color: AppColors.white,
//                             fontWeight: FontWeight.w700,
//                             fontSize: 18.sp),
//                         textAlign: TextAlign.center,
//                       ),
//                       32.sbH,
//                       if (model.retryFunction != null)
//                         GestureDetector(
//                             onTap: () => model.retryFunction!(),
//                             child: Container(
//                               width: double.infinity,
//                               margin: EdgeInsets.symmetric(horizontal: 32.w),
//                               padding: EdgeInsets.symmetric(vertical: 12.h),
//                               decoration: BoxDecoration(
//                                   color: AppColors.primaryColor,
//                                   borderRadius: BorderRadius.circular(32)),
//                               child: Center(
//                                 child: Text(
//                                   "Retry",
//                                   style: TextStyle(
//                                       color: AppColors.white,
//                                       fontSize: 18.sp,
//                                       fontWeight: FontWeight.w700),
//                                 ),
//                               ),
//                             )),
//                       16.sbH,
//                       GestureDetector(
//                           onTap: () => model.clearError(),
//                           child: Container(
//                             width: double.infinity,
//                             margin: EdgeInsets.symmetric(horizontal: 32.w),
//                             padding: EdgeInsets.symmetric(vertical: 12.h),
//                             decoration: BoxDecoration(
//                                 color: AppColors.white,
//                                 borderRadius: BorderRadius.circular(32)),
//                             child: Center(
//                               child: Text(
//                                 "Close",
//                                 style: TextStyle(
//                                     color: AppColors.primaryDark,
//                                     fontSize: 18.sp,
//                                     fontWeight: FontWeight.w700),
//                               ),
//                             ),
//                           )),
//                       const Spacer(),
//                     ],
//                   ))
//                 ]),
//               )
//             else
//               const SizedBox(),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:provider/provider.dart';

// import 'base.vm.dart';

// class BaseView<T extends BaseViewModel> extends StatefulWidget {
//   final Widget Function(BuildContext context, T model, Widget? child)? builder;
//   final Function(T)? onModelReady;
//   const BaseView({Key? key, this.builder, this.onModelReady}) : super(key: key);

//   @override
//   _BaseViewState<T> createState() => _BaseViewState<T>();
// }

// class _BaseViewState<T extends BaseViewModel> extends State<BaseView<T>> {
//   late T model;
//   bool _modelInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     _initializeModel();
//   }

//   void _initializeModel() {
//     try {
//       model = getIt<T>();
//       _modelInitialized = true;

//       if (widget.onModelReady != null) {
//         widget.onModelReady!(model);
//       }
//     } catch (e) {
//       debugPrint("❌ Error initializing ViewModel: $e");
//       _modelInitialized = false;
//     }
//   }

//   @override
//   void dispose() {
//     // ✅ Only dispose if we successfully initialized and the model is not already disposed
//     if (_modelInitialized && model.mounted) {
//       try {
//         // Don't dispose singleton ViewModels managed by GetIt
//         // GetIt handles the lifecycle
//       } catch (e) {
//         debugPrint("⚠️ Error during ViewModel disposal: $e");
//       }
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ✅ Safety check to prevent using disposed ViewModels
//     if (!_modelInitialized) {
//       return Scaffold(
//         backgroundColor: AppColors.bgColor,
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               16.sbH,
//               Text(
//                 "Loading...",
//                 style: TextStyle(
//                   color: AppColors.textLight,
//                   fontSize: 16.sp,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return ChangeNotifierProvider<T>.value(
//       value: model, // ✅ Use .value constructor to avoid creating new instance
//       child: Consumer<T>(
//         builder: (_, model, __) {
//           // ✅ Additional safety check
//           if (!model.mounted) {
//             return Scaffold(
//               backgroundColor: AppColors.bgColor,
//               body: Center(
//                 child: Text(
//                   "Screen is loading...",
//                   style: TextStyle(
//                     color: AppColors.textLight,
//                     fontSize: 16.sp,
//                   ),
//                 ),
//               ),
//             );
//           }

//           return Stack(
//             children: [
//               widget.builder!.call(_, model, __),
//               if (model.isLoading)
//                 Stack(children: [
//                   BackdropFilter(
//                     filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
//                     child: ModalBarrier(
//                       color: Colors.white.withOpacity(.7),
//                       dismissible: false,
//                     ),
//                   ),
//                   Center(
//                       child: Image.asset(
//                     "assets/animation/Loader.gif",
//                     height: 100,
//                     width: 100,
//                   ))
//                 ])
//               else
//                 const SizedBox(),
//               if (model.hasError)
//                 Scaffold(
//                   backgroundColor: Colors.transparent,
//                   body: Stack(children: [
//                     ModalBarrier(
//                       color: Colors.black12.withOpacity(.8),
//                       dismissible: false,
//                     ),
//                     Center(
//                         child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         const Spacer(),
//                         50.sbH,
//                         // Text(
//                         //   model.errorMessage!,
//                         //   style: TextStyle(
//                         //       color: AppColors.white,
//                         //       fontWeight: FontWeight.w700,
//                         //       fontSize: 18.sp),
//                         //   textAlign: TextAlign.center,
//                         // ),
//                         Text(
//                           model.errorMessage ??
//                               "An error occurred", // ✅ Safe null handling
//                           style: TextStyle(
//                               color: AppColors.white,
//                               fontWeight: FontWeight.w700,
//                               fontSize: 18.sp),
//                           textAlign: TextAlign.center,
//                         ),
//                         32.sbH,
//                         if (model.retryFunction != null)
//                           GestureDetector(
//                               onTap: () => model.retryFunction!(),
//                               child: Container(
//                                 width: double.infinity,
//                                 margin: EdgeInsets.symmetric(horizontal: 32.w),
//                                 padding: EdgeInsets.symmetric(vertical: 12.h),
//                                 decoration: BoxDecoration(
//                                     color: AppColors.primaryColor,
//                                     borderRadius: BorderRadius.circular(32)),
//                                 child: Center(
//                                   child: Text(
//                                     "Retry",
//                                     style: TextStyle(
//                                         color: AppColors.white,
//                                         fontSize: 18.sp,
//                                         fontWeight: FontWeight.w700),
//                                   ),
//                                 ),
//                               )),
//                         16.sbH,
//                         GestureDetector(
//                             onTap: () => model.clearError(),
//                             child: Container(
//                               width: double.infinity,
//                               margin: EdgeInsets.symmetric(horizontal: 32.w),
//                               padding: EdgeInsets.symmetric(vertical: 12.h),
//                               decoration: BoxDecoration(
//                                   color: AppColors.white,
//                                   borderRadius: BorderRadius.circular(32)),
//                               child: Center(
//                                 child: Text(
//                                   "Close",
//                                   style: TextStyle(
//                                       color: AppColors.primaryDark,
//                                       fontSize: 18.sp,
//                                       fontWeight: FontWeight.w700),
//                                 ),
//                               ),
//                             )),
//                         const Spacer(),
//                       ],
//                     ))
//                   ]),
//                 )
//               else
//                 const SizedBox(),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:provider/provider.dart';

import 'base.vm.dart';

class BaseView<T extends BaseViewModel> extends StatefulWidget {
  final Widget Function(BuildContext context, T model, Widget? child)? builder;
  final Function(T)? onModelReady;
  const BaseView({Key? key, this.builder, this.onModelReady}) : super(key: key);

  @override
  _BaseViewState<T> createState() => _BaseViewState<T>();
}

class _BaseViewState<T extends BaseViewModel> extends State<BaseView<T>> {
  late T model;
  bool _modelInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  void _initializeModel() {
    try {
      model = getIt<T>();
      _modelInitialized = true;

      if (widget.onModelReady != null) {
        widget.onModelReady!(model);
      }
    } catch (e) {
      debugPrint("❌ Error initializing ViewModel: $e");
      _modelInitialized = false;
    }
  }

  @override
  void dispose() {
    // ✅ Only dispose if we successfully initialized and the model is not already disposed
    if (_modelInitialized && model.mounted) {
      try {
        // Don't dispose singleton ViewModels managed by GetIt
        // GetIt handles the lifecycle
      } catch (e) {
        debugPrint("⚠️ Error during ViewModel disposal: $e");
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Safety check to prevent using disposed ViewModels
    if (!_modelInitialized) {
      return _buildLoadingScreen();
    }

    // ✅ Check if builder is null - this prevents the crash
    if (widget.builder == null) {
      return _buildErrorScreen("No builder provided for BaseView");
    }

    return ChangeNotifierProvider<T>.value(
      value: model, // ✅ Use .value constructor to avoid creating new instance
      child: Consumer<T>(
        builder: (context, model, child) {
          // ✅ Additional safety check
          if (!model.mounted) {
            return _buildLoadingScreen("Screen is loading...");
          }

          return Stack(
            children: [
              // ✅ Safe call to builder - we already checked it's not null above
              widget.builder!(context, model, child),

              // Loading overlay
              if (model.isLoading) _buildLoadingOverlay(),

              // Error overlay
              if (model.hasError) _buildErrorOverlay(model),
            ],
          );
        },
      ),
    );
  }

  // ✅ Extract loading screen to reusable method
  Widget _buildLoadingScreen([String? message]) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            16.sbH,
            Text(
              message ?? "Loading...",
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Extract error screen to reusable method
  Widget _buildErrorScreen(String errorMessage) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48.sp,
            ),
            16.sbH,
            Text(
              errorMessage,
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Extract loading overlay to reusable method
  Widget _buildLoadingOverlay() {
    return Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: ModalBarrier(
            color: Colors.white.withOpacity(.7),
            dismissible: false,
          ),
        ),
        Center(
          child: Image.asset(
            "assets/animation/Loader.gif",
            height: 100,
            width: 100,
          ),
        ),
      ],
    );
  }

  // ✅ Extract error overlay to reusable method
  Widget _buildErrorOverlay(T model) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          ModalBarrier(
            color: Colors.black12.withOpacity(.8),
            dismissible: false,
          ),
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                50.sbH,
                Text(
                  model.errorMessage ??
                      "An error occurred", // ✅ Safe null handling
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                32.sbH,

                // Retry button (if retry function available)
                if (model.retryFunction != null)
                  _buildErrorButton(
                    text: "Retry",
                    backgroundColor: AppColors.primaryColor,
                    textColor: AppColors.white,
                    onTap: () => model.retryFunction!(),
                  ),

                16.sbH,

                // Close button
                _buildErrorButton(
                  text: "Close",
                  backgroundColor: AppColors.white,
                  textColor: AppColors.primaryDark,
                  onTap: () => model.clearError(),
                ),

                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Extract error button to reusable method
  Widget _buildErrorButton({
    required String text,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 32.w),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
