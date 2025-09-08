// import 'dart:io';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/core/styles/textstyles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/verification/verification.vm.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';

// class FacePreviewScreen extends StatelessWidget {
//   final XFile picture;
//   final String type;
//   final VerificationViewModel model;

//   const FacePreviewScreen({
//     Key? key,
//     required this.picture,
//     required this.type,
//     required this.model,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: customAppBar(""),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 16.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Section
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   24.sbH,
//                   header('Face Identity Verification', usePadding: false),
//                   4.sbH,
//                   Text(
//                     'Does it look right?',
//                     style: AppTextStyle.paragraphMd.copyWith(
//                       color: AppColors.grey,
//                     ),
//                   ),
//                   24.sbH,
//                 ],
//               ),

//               // Centered Preview Container
//               Expanded(
//                 child: Center(
//                   child: Container(
//                     width: 331.w,
//                     height: 331.w,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFFBD0C9),
//                       borderRadius: BorderRadius.circular(8.r),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(8.r),
//                       child: Image.file(
//                         File(picture.path),
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),

//               // Button Section
//               Padding(
//                 padding: EdgeInsets.only(bottom: 24.h),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: UiButton(
//                             text: "Retake",
//                             color: const Color(0xFFE6EDFF),
//                             textColor: const Color(0xFF0052CC),
//                             onPressed: () {
//                               Navigator.pop(context);
//                               model.updateCapturedFaceImage(null);
//                             },
//                           ),
//                         ),
//                         16.sbW,
//                         Expanded(
//                           child: UiButton(
//                             text: "Next",
//                             color: AppColors.boldSemantic,
//                             textColor: Colors.white,
//                             onPressed: () {
//                               Navigator.pushNamed(
//                                 context,
//                                 Routes.bvnVerificationPageRoute,
//                                 arguments: type,
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                     24.sbH,
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class FacePreviewScreen extends StatelessWidget {
  final XFile picture;
  final String type;

  const FacePreviewScreen({
    Key? key,
    required this.picture,
    required this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(""),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.sbH,
                  header('Face Identity Verification', usePadding: false),
                  4.sbH,
                  Text(
                    'Does it look right?',
                    style: AppTextStyle.paragraphMd.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                  24.sbH,
                ],
              ),

              // Centered Preview Container
              Expanded(
                child: Center(
                  child: Container(
                    width: 331.w,
                    height: 331.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBD0C9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.file(
                        File(picture.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              // Button Section
              Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: UiButton(
                            text: "Retake",
                            color: const Color(0xFFE6EDFF),
                            textColor: const Color(0xFF0052CC),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        16.sbW,
                        Expanded(
                          child: UiButton(
                            text: "Next",
                            color: AppColors.boldSemantic,
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                Routes.faceVerificationPageRoute,
                                arguments: type,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    24.sbH,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}