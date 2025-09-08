

import 'package:ruut_flutter/ruut_flutter.dart';
import 'package:ruut_flutter/ui/ruut_home.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/ui/profile/profile.vm.dart';

class HelpPage extends StatefulWidget {
  HelpPage({required this.title}) : super();
  final String title;

  @override
  _HelpPageState createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<ProfileViewModel>(
      onModelReady: (m) => m.init(),
      builder: (context, model, child) {
        final user = model.userService.userCredentials.value;

        return Scaffold(
          body: RuutChat(
            inboxIdentifier: 'HwPQX4qqAEVtE6uQNnUsZuxq',
            blogUrl: "",
            logoUrl:
                "https://media.licdn.com/dms/image/v2/D4E0BAQGsjIPAbYXtEQ/company-logo_200_200/B4EZh5yPE_HoAI-/0/1754389870053?e=1757548800&v=beta&t=VYDL6Vh8AEwAlaffcK3oZN9-fxEtzfmPKOZLw5DaI9k",
            showBlog: false,
            showHelpCenter: false,
            showCloseButton: false,
            theme: RuutChatTheme(),
            user: RuutUser(
              identifier: "bmKHEbrY5WFoMN8rAJWPzvuf",
              // identifier: user.MXETag ?? user.id ?? 'unknown_user',
              name: user.fullName ?? 'MXE User',
              email: user.email ?? 'user@mxe.com',
            ),
          ),
        );
      },
    );
  }
}
