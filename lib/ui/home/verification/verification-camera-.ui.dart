// import 'dart:io';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/appbar.dart';
// import 'package:mxe_mobile/widgets/custom_btn.dart';
// import 'package:mxe_mobile/widgets/header-widget.dart';
// import 'package:mxe_mobile/widgets/toast.dart';

// class CameraVerification extends StatefulWidget {
//   const CameraVerification({super.key});

//   @override
//   State<CameraVerification> createState() => _CameraVerificationState();
// }

// class _CameraVerificationState extends State<CameraVerification> {
//   CameraController? _controller;
//   XFile? _capturedImage;
//   bool _isLoading = true;
//   String? _error;
//   bool _isCapturing = false;

//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//   }

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }

//   Future<void> _initCamera() async {
//     try {
//       final cameras = await availableCameras();
//       if (cameras.isEmpty) {
//         setState(() {
//           _error = "No camera available";
//           _isLoading = false;
//         });
//         return;
//       }

//       // Use back camera for better quality
//       final camera = cameras.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras.first,
//       );

//       _controller = CameraController(
//         camera,
//         ResolutionPreset.veryHigh, // Higher resolution
//         enableAudio: false, // Disable audio for faster performance
//         imageFormatGroup: ImageFormatGroup.jpeg,
//       );
//       await _controller!.initialize();

//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _error = "Camera initialization failed";
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _captureImage() async {
//     if (_controller == null ||
//         !_controller!.value.isInitialized ||
//         _isCapturing) {
//       return;
//     }

//     setState(() => _isCapturing = true);

//     try {
//       final image = await _controller!.takePicture();
//       setState(() => _capturedImage = image);
//     } catch (e) {
//       showCustomToast("Failed to capture image");
//     } finally {
//       setState(() => _isCapturing = false);
//     }
//   }

//   void _retakeImage() {
//     setState(() => _capturedImage = null);
//   }

//   void _proceed() {
//     final args = ModalRoute.of(context)?.settings.arguments;
//     final idType = args is String ? args : "";

//     if (idType.isEmpty) {
//       showCustomToast("Invalid ID type");
//       return;
//     }

//     Navigator.pushNamed(
//       context,
//       Routes.bvnVerificationPageRoute,
//       arguments: {
//         'idType': idType,
//         'imagePath': _capturedImage?.path,
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: customAppBar(""),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(16.sp),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               header('Scan ID', usePadding: false),
//               Text(
//                 'Make sure your ID is captured in the camera frame',
//                 style: TextStyle(color: AppColors.grey, fontSize: 15.sp),
//               ),
//               24.sbH,
//               _buildCameraSection(),
//               20.sbH,
//               _buildActionButtons(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCameraSection() {
//     return SizedBox(
//       width: double.infinity,
//       height: 350.h,
//       child: Container(
//         color: Colors.black,
//         child: _buildCameraContent(),
//       ),
//     );
//   }

//   Widget _buildCameraContent() {
//     if (_capturedImage != null) {
//       return Image.file(File(_capturedImage!.path), fit: BoxFit.cover);
//     }

//     if (_error != null) {
//       return Center(
//         child: Text(
//           _error!,
//           style: const TextStyle(color: Colors.white),
//         ),
//       );
//     }

//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: Colors.white),
//       );
//     }

//     return CameraPreview(_controller!);
//   }

//   Widget _buildActionButtons() {
//     if (_capturedImage != null) {
//       return Column(
//         children: [
//           UiButton(
//             text: "Next",
//             color: AppColors.moderateBlue,
//             textColor: AppColors.white,
//             onPressed: _proceed,
//           ),
//           12.sbH,
//           TextButton(
//             onPressed: _retakeImage,
//             child: const Text(
//               "Retake",
//               style: TextStyle(color: AppColors.moderateBlue),
//             ),
//           ),
//         ],
//       );
//     }

//     return Center(
//       child: GestureDetector(
//         onTap: _isCapturing ? null : _captureImage,
//         child: Icon(
//           Icons.circle_rounded,
//           size: 80.sp,
//           color: _isCapturing ? Colors.grey : Colors.black,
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
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class CameraVerification extends StatefulWidget {
  const CameraVerification({super.key});

  @override
  State<CameraVerification> createState() => _CameraVerificationState();
}

class _CameraVerificationState extends State<CameraVerification> {
  CameraController? _controller;
  XFile? _capturedImage;
  bool _isLoading = true;
  String? _error;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _error = "No camera available";
          _isLoading = false;
        });
        return;
      }

      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.high, // Changed from veryHigh to high
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "Camera initialization failed";
          _isLoading = false;
        });
      }
    }
  }

  // Future<void> _initCamera() async {
  //   try {
  //     final cameras = await availableCameras();
  //     if (cameras.isEmpty) {
  //       setState(() {
  //         _error = "No camera available";
  //         _isLoading = false;
  //       });
  //       return;
  //     }

  //     // Use back camera for better quality
  //     final camera = cameras.firstWhere(
  //       (camera) => camera.lensDirection == CameraLensDirection.back,
  //       orElse: () => cameras.first,
  //     );

  //     _controller = CameraController(
  //       camera,
  //       ResolutionPreset.veryHigh, // Higher resolution
  //       enableAudio: false, // Disable audio for faster performance
  //       imageFormatGroup: ImageFormatGroup.jpeg,
  //     );
  //     await _controller!.initialize();

  //     if (mounted) {
  //       setState(() => _isLoading = false);
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         _error = "Camera initialization failed";
  //         _isLoading = false;
  //       });
  //     }
  //   }
  // }

  Future<void> _captureImage() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isCapturing) {
      return;
    }

    setState(() => _isCapturing = true);

    try {
      final image = await _controller!.takePicture();
      setState(() => _capturedImage = image);
    } catch (e) {
      showCustomToast("Failed to capture image");
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  void _retakeImage() {
    setState(() => _capturedImage = null);
  }

  void _proceed() {
    final args = ModalRoute.of(context)?.settings.arguments;

    String? idType;
    String? idNumber;

    if (args is Map<String, dynamic>) {
      idType = args['idType'];
      idNumber = args['idNumber'];
    } else if (args is String) {
      idType = args; // Fallback for old format
    }

    if (idType == null || idNumber == null) {
      showCustomToast("Missing verification data");
      return;
    }

    Navigator.pushNamed(
      context,
      Routes.bvnVerificationPageRoute,
      arguments: {
        'idType': idType,
        'idNumber': idNumber,
        'imagePath': _capturedImage?.path,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(""),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header('Scan ID', usePadding: false),
              Text(
                'Make sure your ID is captured in the camera frame',
                style: TextStyle(color: AppColors.grey, fontSize: 15.sp),
              ),
              24.sbH,
              _buildCameraSection(),
              20.sbH,
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraSection() {
    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: 350.h,
        child: Container(
          color: Colors.black,
          child: _buildCameraContent(),
        ),
      ),
    );
  }

// Update _buildCameraContent for the preview:
  Widget _buildCameraContent() {
    if (_capturedImage != null) {
      return Image.file(
        File(_capturedImage!.path),
        fit: BoxFit.cover, 
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          style: const TextStyle(color: Colors.white),
        ),
      );
    }

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller!.value.previewSize!.height,
        height: _controller!.value.previewSize!.width,
        child: CameraPreview(_controller!),
      ),
    );
  }

  // Widget _buildCameraSection() {
  //   return SizedBox(
  //     width: double.infinity,
  //     height: 350.h,
  //     child: Container(
  //       color: Colors.black,
  //       child: _buildCameraContent(),
  //     ),
  //   );
  // }

  // Widget _buildCameraContent() {
  //   if (_capturedImage != null) {
  //     return Image.file(
  //       File(_capturedImage!.path),
  //       fit: BoxFit.cover,
  //     );
  //   }

  //   if (_error != null) {
  //     return Center(
  //       child: Text(
  //         _error!,
  //         style: const TextStyle(color: Colors.white),
  //       ),
  //     );
  //   }

  //   if (_isLoading) {
  //     return const Center(
  //       child: CircularProgressIndicator(color: Colors.white),
  //     );
  //   }

  //   return AspectRatio(
  //     aspectRatio: _controller!.value.aspectRatio,
  //     child: CameraPreview(_controller!),
  //   );
  // }

  // Widget _buildCameraContent() {
  //   if (_capturedImage != null) {
  //     return Image.file(
  //       File(_capturedImage!.path),
  //       fit: BoxFit.contain,
  //     );
  //   }

  //   if (_error != null) {
  //     return Center(
  //       child: Text(
  //         _error!,
  //         style: const TextStyle(color: Colors.white),
  //       ),
  //     );
  //   }

  //   if (_isLoading) {
  //     return const Center(
  //       child: CircularProgressIndicator(color: Colors.white),
  //     );
  //   }

  //   return CameraPreview(_controller!);
  // }

  Widget _buildActionButtons() {
    if (_capturedImage != null) {
      return Column(
        children: [
          UiButton(
            text: "Next",
            color: AppColors.moderateBlue,
            textColor: AppColors.white,
            onPressed: _proceed,
          ),
          12.sbH,
          TextButton(
            onPressed: _retakeImage,
            child: const Text(
              "Retake",
              style: TextStyle(color: AppColors.moderateBlue),
            ),
          ),
        ],
      );
    }

    return Center(
      child: GestureDetector(
        onTap: _isCapturing ? null : _captureImage,
        child: Icon(
          Icons.circle_rounded,
          size: 80.sp,
          color: _isCapturing ? Colors.grey : Colors.black,
        ),
      ),
    );
  }
}
