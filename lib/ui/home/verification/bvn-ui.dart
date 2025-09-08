// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/ui/home/verification/verification.vm.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/input.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class BvnNumberVerification extends StatefulWidget {
//   const BvnNumberVerification({super.key});

//   @override
//   State<BvnNumberVerification> createState() => _BvnNumberVerificationState();
// }

// class _BvnNumberVerificationState extends State<BvnNumberVerification> {
//   final _bvnController = TextEditingController();
//   bool _isButtonActive = false;
//   bool _isLoading = false;

//   // Data from previous screens
//   String? _idType;
//   String? _idNumber;
//   String? _imagePath;

//   @override
//   void initState() {
//     super.initState();
//     _bvnController.addListener(_updateButtonState);
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Get data from previous screens
//     if (_idType == null) {
//       final args = ModalRoute.of(context)?.settings.arguments;

//       if (args is Map<String, dynamic>) {
//         _idType = args['idType'];
//         _idNumber = args['idNumber'];
//         _imagePath = args['imagePath'];
//       } else if (args is String) {
//         // Fallback for old format - but this shouldn't happen with new flow
//         _idType = args;
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _bvnController.dispose();
//     super.dispose();
//   }

//   void _updateButtonState() {
//     final isActive = _bvnController.text.trim().length == 11;
//     if (isActive != _isButtonActive) {
//       setState(() => _isButtonActive = isActive);
//     }
//   }

//   Future<void> _submitVerification() async {
//     if (!_isButtonActive || _isLoading) return;

//     // Validate required data
//     if (_idType == null || _idNumber == null || _imagePath == null) {
//       showCustomToast("Missing verification data. Please start over.");
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       // Create verification data object
//       final verificationData = {
//         'idType': _idType!,
//         'idNumber': _idNumber!,
//         'imagePath': _imagePath!,
//         'bvn': _bvnController.text.trim(),
//       };

//       // TODO: Replace with actual API call
//       await _uploadVerificationDetails(verificationData);

//       // Handle success (navigate to success screen or show success message)
//       showCustomToast("Verification submitted successfully!");

//     } catch (e) {
//       showCustomToast("Verification failed. Please try again.");
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   Future<void> _uploadVerificationDetails(Map<String, String> data) async {
//     final viewModel = getIt<VerificationViewModel>();

//     await viewModel.uploadVerificationDetails(
//       context: context,
//       idType: data['idType']!,
//       idNumber: data['idNumber']!,
//       imagePath: data['imagePath']!,
//       bvn: data['bvn']!,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: customAppBar(""),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.all(16.sp),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 header('BVN Verification', usePadding: false),
//                 6.sbH,
//                 Text(
//                   'We will need to verify your information with your BVN.',
//                   style: AppTextStyle.paragraphMd.copyWith(color: AppColors.grey),
//                 ),
//                 Text(
//                   'Please note that your BVN does not give us access to your bank account.',
//                   style: AppTextStyle.paragraphMd.copyWith(color: AppColors.grey),
//                 ),
//                 40.sbH,
//                 Input(
//                   controller: _bvnController,
//                   textColor: AppColors.primaryDark,
//                   hintText: "Enter BVN",
//                   autofocus: true,
//                   textInputAction: TextInputAction.done,
//                   keyboardType: TextInputType.number,
//                   inputFormatters: [
//                     FilteringTextInputFormatter.digitsOnly,
//                     LengthLimitingTextInputFormatter(11),
//                   ],
//                   hintStyleColor: AppColors.primaryDark.withOpacity(0.3),
//                   underlineBorderStyle: BorderSide(
//                     width: 1,
//                     color: AppColors.white.withOpacity(0.5),
//                   ),
//                 ),
//                 20.sbH,
//                 UiButton(
//                   text: _isLoading ? 'Submitting...' : 'Next',
//                   onPressed: _isButtonActive && !_isLoading ? _submitVerification : null,
//                 ),
//                 20.sbH,
//                 Text(
//                   'To get your BVN, dial *565*0# on your mobile phone.',
//                   style: TextStyle(
//                     color: AppColors.grey,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w400,
//                     fontFamily: 'Plus Jakarta Sans',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/ui/home/verification/verification.vm.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class BvnNumberVerification extends StatefulWidget {
  const BvnNumberVerification({super.key});

  @override
  State<BvnNumberVerification> createState() => _BvnNumberVerificationState();
}

class _BvnNumberVerificationState extends State<BvnNumberVerification> {
  final _bvnController = TextEditingController();
  bool _isButtonActive = false;
  bool _isLoading = false;

  // Data from previous screens
  String? _idType;
  String? _idNumber;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _bvnController.addListener(_updateButtonState);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get data from previous screens
    if (_idType == null) {
      final args = ModalRoute.of(context)?.settings.arguments;

      if (args is Map<String, dynamic>) {
        _idType = args['idType'];
        _idNumber = args['idNumber'];
        _imagePath = args['imagePath'];
      } else if (args is String) {
        // Fallback for old format - but this shouldn't happen with new flow
        _idType = args;
      }
    }
  }

  @override
  void dispose() {
    _bvnController.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    final isActive = _bvnController.text.trim().length == 11;
    if (isActive != _isButtonActive) {
      setState(() => _isButtonActive = isActive);
    }
  }

  Future<void> _submitVerification() async {
    if (!_isButtonActive || _isLoading) return;

    // Validate required data
    if (_idType == null || _idNumber == null || _imagePath == null) {
      showCustomToast("Missing verification data. Please start over.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create verification data object
      final verificationData = {
        'idType': _idType!,
        'idNumber': _idNumber!,
        'imagePath': _imagePath!,
        'bvn': _bvnController.text.trim(),
      };

      // TODO: Replace with actual API call
      await _uploadVerificationDetails(verificationData);

      // Handle success (navigate to success screen or show success message)
      showCustomToast("Verification submitted successfully!");
    } catch (e) {
      showCustomToast("Verification failed. Please try again.");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _uploadVerificationDetails(Map<String, String> data) async {
    final viewModel = getIt<VerificationViewModel>();

    await viewModel.uploadVerificationDetails(
      context: context,
      idType: data['idType']!,
      idNumber: data['idNumber']!,
      imagePath: data['imagePath']!,
      bvn: data['bvn']!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(""),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header('BVN Verification', usePadding: false),
                6.sbH,
                Text(
                  'We will need to verify your information with your BVN.',
                  style:
                      AppTextStyle.paragraphMd.copyWith(color: AppColors.grey),
                ),
                Text(
                  'Please note that your BVN does not give us access to your bank account.',
                  style:
                      AppTextStyle.paragraphMd.copyWith(color: AppColors.grey),
                ),
                40.sbH,
                Input(
                  controller: _bvnController,
                  textColor: AppColors.primaryDark,
                  hintText: "Enter BVN",
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  hintStyleColor: AppColors.primaryDark.withOpacity(0.3),
                  underlineBorderStyle: BorderSide(
                    width: 1,
                    color: AppColors.white.withOpacity(0.5),
                  ),
                ),
                20.sbH,
                UiButton(
                  text: _isLoading ? 'Submitting...' : 'Next',
                  onPressed: _isButtonActive && !_isLoading
                      ? _submitVerification
                      : null,
                ),
                20.sbH,
                Text(
                  'To get your BVN, dial *565*0# on your mobile phone.',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
