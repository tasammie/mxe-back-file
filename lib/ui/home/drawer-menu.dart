import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/ui/auth/login/login.vm.dart';
import 'package:mxe_mobile/ui/home/finance/finance.ui.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/dual-action-sheet.dart';
import 'package:mxe_mobile/widgets/theme-mode-bottomsheet.dart';
import 'package:url_launcher/url_launcher.dart';

class NavDrawerMenu extends StatefulWidget {
  const NavDrawerMenu({super.key});

  @override
  State<NavDrawerMenu> createState() => _NavDrawerMenuState();
}

class _NavDrawerMenuState extends State<NavDrawerMenu> {
  @override
  Widget build(BuildContext context) {
    final loginViewModel = getIt<LoginViewModel>();
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 40,
        leading: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.close,
            color: AppColors.textLight,
          ),
        ),
        backgroundColor: const Color(0xffF5F5F7),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            // decoration: const BoxDecoration(color: Color(0xffF5F5F7)),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16),
            child: Column(
              // mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                32.sbH,
                Text(
                  "MXE",
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.bgContrast,
                      fontWeight: FontWeight.w700,
                      fontSize: 24.sp),
                ),
                16.sbH,
                const Divider(),
                42.sbH,
                Text(
                  "Account Management",
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.bgContrast,
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp),
                ),
                18.sbH,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionItem(
                        title: "My Profile",
                        icon: 'my-profile',
                        onTap: () => Navigator.pushReplacementNamed(
                            context, Routes.profilePageRoute)),
                    ActionItem(
                        title: "Insights",
                        icon: 'insights',
                        onTap: () => Navigator.pushReplacementNamed(
                            context, Routes.insightsPageRoute)),
                    ActionItem(
                        title: "FAQ",
                        icon: 'faq',
                        onTap: () {
                          Navigator.pushReplacementNamed(
                              context, Routes.helpAndSupportPageRoute);
                        }),
                    ActionItem(
                        title: "Statement of Account",
                        icon: 'account-statement',
                        onTap: () {}),
                  ],
                ),
                32.sbH,
                const Divider(),
                24.sbH,
                Text(
                  "Connect with us",
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.bgContrast,
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp),
                ),
                16.sbH,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionItem(
                        title: "Instagram", icon: 'instagram', onTap: () {}),
                    ActionItem(
                        title: "Facebook", icon: 'facebook', onTap: () {}),
                    ActionItem(title: "Twitter", icon: 'x', onTap: () {}),
                    ActionItem(title: "Discord", icon: 'discord', onTap: () {}),
                  ],
                ),
                32.sbH,
                const Divider(),
                24.sbH,
                Text(
                  "More",
                  style: GoogleFonts.plusJakartaSans(
                      color: AppColors.bgContrast,
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp),
                ),
                16.sbH,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionItem(title: "Community", icon: 'more', onTap: () {}),
                    ActionItem(
                        title: "About MXE",
                        icon: 'about-mxe',
                        onTap: () async {
                          print('Launching About MXE...');
                          final Uri url = Uri.parse('https://www.mymxe.com/');

                          // Try opening in external browser
                          bool launched = await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );

                          if (!launched) {
                            print(
                                'External browser failed, trying platform default...');
                            // Try platform default fallback
                            launched = await launchUrl(
                              url,
                              mode: LaunchMode.platformDefault,
                            );
                          }

                          if (!launched) {
                            print('All attempts failed.');
                            throw 'Could not launch $url';
                          }
                        }),
                    ActionItem(
                        title: "ID verification",
                        icon: 'my-profile',
                        onTap: () => Navigator.pushReplacementNamed(
                            context, Routes.accountVerificationPageRoute)),
                    Visibility(
                        visible: false,
                        maintainSize: true,
                        maintainState: true,
                        maintainAnimation: true,
                        child: ActionItem(
                            title: "Twitter", icon: 'x', onTap: () {})),
                    Visibility(
                        visible: false,
                        maintainSize: true,
                        maintainState: true,
                        maintainAnimation: true,
                        child: ActionItem(
                            title: "Discord", icon: 'discord', onTap: () {})),
                  ],
                ),
                32.sbH,
                const Divider(),
                24.sbH,
                ActionItem(
                  title: "Logout",
                  icon: 'logout',
                  onTap: () => dualActionSheets(
                    context,
                    title: "Logout",
                    subTitle:
                        "You are about to logout your account. Are you sure you want to logout?",
                    actionTitle: "Logout",
                    icon: "logout-white".svg,
                    onTap: () {
                      Navigator.pop(context);
                      loginViewModel.logout();
                    },
                  ),
                ),
                32.sbH,
                // Spacer(),
                Divider(),
                8.sbH,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => showThemeModeBottomSheet(context),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          SvgPicture.asset('theme-mode'.svg),
                          8.sbW,
                          Text(
                            "Light Mode",
                            style: GoogleFonts.plusJakartaSans(
                                color: AppColors.bgContrast,
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "Version 1.0.0",
                      style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp),
                    ),
                  ],
                ),
                20.sbH,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
