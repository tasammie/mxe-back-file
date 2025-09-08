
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
      debugPrint(" Error initializing ViewModel: $e");
      _modelInitialized = false;
    }
  }

  @override
  void dispose() {
    // ✅ Only dispose if we successfully initialized and the model is not already disposed
    if (_modelInitialized && model.mounted) {
      try {
     
      } catch (e) {
        debugPrint("⚠️ Error during ViewModel disposal: $e");
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_modelInitialized) {
      return _buildLoadingScreen();
    }

    if (widget.builder == null) {
      return _buildErrorScreen("No builder provided for BaseView");
    }

    return ChangeNotifierProvider<T>.value(
      value: model,
      child: Consumer<T>(
        builder: (context, model, child) {
        
          if (!model.mounted) {
            return _buildLoadingScreen("Screen is loading...");
          }

          return Stack(
            children: [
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
                      "An error occurred", 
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
