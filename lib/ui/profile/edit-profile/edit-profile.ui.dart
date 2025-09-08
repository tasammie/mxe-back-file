
import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/profile/profile.vm.dart';
import 'package:mxe_mobile/ui/profile/profile_image.dart';
import 'package:mxe_mobile/utils/file-picker-utils.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/appbar.dart';
import 'package:mxe_mobile/widgets/custom_btn.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';
import 'package:mxe_mobile/widgets/input.dart';
import 'package:mxe_mobile/widgets/toast.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BaseView<ProfileViewModel>(
      onModelReady: (m) {
        // debugPrint("EditProfilePage: initializing viewModel");
        m.editProfileInitialization();
      },
      builder: (context, model, child) => Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.bgColor,
        appBar: customAppBar("", bgColor: AppColors.bgColor),
        body: SingleChildScrollView(
          child: Column(
            children: [
              header("Edit Profile"),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    38.sbH,
                    ValueListenableBuilder<File>(
                      valueListenable: model.imageFile,
                      builder: (context, file, _) {
                        final networkUrl = model
                            .userService.userCredentials.value.profileImageUrl;

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => openFilePicker(
                            context,
                            (pickedFile) => model.imageFile.value = pickedFile,
                            showDocs: false,
                          ),
                          child: Badge(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.topRight,
                            offset: const Offset(0, 0),
                            largeSize: 30,
                            isLabelVisible: true,
                            backgroundColor: Colors.transparent,
                            label: SvgPicture.asset('edit-image'.svg),
                            child: ClipOval(
                              child: buildProfileImageWidget(
                                file: file,
                                networkImageUrl: networkUrl,
                                size: 100.0,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    12.sbH,
                    AutoSizeText(
                      "${model.userService.userCredentials.value.MXETag}",
                      style: AppTextStyle.labelMdRegular
                          .copyWith(color: AppColors.bgContrast),
                    ),
                    32.sbH,
                    Container(
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12)),
                            child: Input(
                              readOnly: false,
                              enabled: true,
                              autofocus: false,
                              controller: model.firstNameController,
                              hintText: "First Name",
                              onChanged: (v) {
                                debugPrint("First name changed to: $v");
                              },
                            ),
                          ),
                          16.sbH,
                          Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12)),
                            child: Input(
                              readOnly: false,
                              enabled: true,
                              autofocus: false,
                              controller: model.lastNameController,
                              hintText: "Last Name",
                              onChanged: (v) {
                                debugPrint("Last name changed to: $v");
                              },
                            ),
                          ),
                          16.sbH,
                          Container(
                            decoration: BoxDecoration(
                                color: AppColors.disabledBg,
                                borderRadius: BorderRadius.circular(12)),
                            child: Input(
                              hintText: "Phone Number",
                              prefixWidget: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  16.sbW,
                                  SvgPicture.asset('ngn-flag'.svg),
                                  5.sbW,
                                  const Text("+234"),
                                  5.sbW,
                                  const Icon(Icons.keyboard_arrow_down_rounded)
                                ],
                              ),
                              readOnly: true,
                              onChanged: (v) => {},
                              controller: TextEditingController(
                                text: model.userService.userCredentials.value
                                    .phoneNumber,
                              ),
                            ),
                          ),
                          16.sbH,
                          Container(
                            decoration: BoxDecoration(
                                color: AppColors.disabledBg,
                                borderRadius: BorderRadius.circular(12)),
                            child: Input(
                              hintText: "Email",
                              readOnly: true,
                              onChanged: (v) => {},
                              controller: TextEditingController(
                                text: model
                                    .userService.userCredentials.value.email,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    16.sbH,
                    32.sbH,
                    24.sbH,
                    ValueListenableBuilder<File>(
                      valueListenable: model.imageFile,
                      builder: (context, file, _) {
                        // debugPrint("Current first name in controller: ${model.firstNameController.text}");
                        // debugPrint("Current last name in controller: ${model.lastNameController.text}");
                        // debugPrint("Original first name: ${model.userService.userCredentials.value.firstName}");
                        // debugPrint("Original last name: ${model.userService.userCredentials.value.lastName}");

                        return UiButton(
                          text: "Continue",
                          onPressed: () {
                            final isEditingFirstOrLastName =
                                model.lastNameController.text.trim() !=
                                        model.userService.userCredentials.value
                                            .lastName ||
                                    model.firstNameController.text.trim() !=
                                        model.userService.userCredentials.value
                                            .firstName;

                            final isUploadingPhoto =
                                file.path.isNotNullNorEmpty;

                            // debugPrint("Is editing names: $isEditingFirstOrLastName");
                            // debugPrint("Is uploading photo: $isUploadingPhoto");

                            if (!isEditingFirstOrLastName &&
                                !isUploadingPhoto) {
                              showCustomToast("No changes made");
                              return;
                            }

                            if (isUploadingPhoto) {
                              // debugPrint("Uploading photo: ${file.path}");
                              model.uploadPhoto(file: file);
                            }

                            if (isEditingFirstOrLastName) {
                              // debugPrint("Submitting first name: ${model.firstNameController.text}");
                              // debugPrint("Submitting last name: ${model.lastNameController.text}");
                              model.submitEditProfileChanges();
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
