import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';

class IdNumberVerify extends StatefulWidget {
  const IdNumberVerify({super.key});

  @override
  State<IdNumberVerify> createState() => _IdNumberVerifyState();
}

class _IdNumberVerifyState extends State<IdNumberVerify> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isButtonActive = false;
  String? _idType;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateButtonState);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get route arguments once dependencies are available
    if (_idType == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      _idType = args is String ? args : null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    final isActive = _controller.text.trim().isNotEmpty;
    if (isActive != _isButtonActive) {
      setState(() => _isButtonActive = isActive);
    }
  }

  void _proceed() {
    if (!_isButtonActive || _idType == null) return;

    Navigator.pushNamed(
      context,
      Routes.cameraVerificationPageRoute,
      arguments: {
        'idType': _idType!,
        'idNumber': _controller.text.trim(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(""),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header('ID Number', usePadding: false),
              Text(
                'Enter the ID Number of your Selected ID Type',
                style: TextStyle(color: AppColors.grey),
              ),
              40.sbH,
              Input(
                controller: _controller,
                focusNode: _focusNode,
                key: const Key("id_number"),
                textColor: AppColors.primaryDark,
                hintText: "Enter",
                textInputAction: TextInputAction.next,
                hintStyleColor: AppColors.primaryDark.withOpacity(0.3),
                underlineBorderStyle: BorderSide(
                  width: 1,
                  color: AppColors.primaryDark.withOpacity(0.3),
                ),
              ),
              20.sbH,
              UiButton(
                text: 'Next',
                onPressed: _isButtonActive ? _proceed : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
