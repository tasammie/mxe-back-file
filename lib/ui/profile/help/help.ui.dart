// import 'package:ruut_flutter/ruut_flutter.dart';
// import 'package:ruut_flutter/ui/ruut_home.dart';
// import 'package:flutter/material.dart';

// class HelpPage extends StatefulWidget {
//   HelpPage({required this.title}) : super();
//   final String title;

//   @override
//   _HelpPageState createState() => _HelpPageState();
// }

// class _HelpPageState extends State<HelpPage> {
//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: RuutChat(
//         inboxIdentifier: 'HwPQX4qqAEVtE6uQNnUsZuxq',
//         blogUrl: "",
//         logoUrl:
//             "https://media.licdn.com/dms/image/v2/D4E0BAQGsjIPAbYXtEQ/company-logo_200_200/B4EZh5yPE_HoAI-/0/1754389870053?e=1757548800&v=beta&t=VYDL6Vh8AEwAlaffcK3oZN9-fxEtzfmPKOZLw5DaI9k",
//         showBlog: false,
//         showHelpCenter: false,
//         theme: RuutChatTheme(),
//         user: RuutUser(
//           identifier: "bmKHEbrY5WFoMN8rAJWPzvuf",
//           name: "MXE User",
//           email: "user@mxe.com",
//         ),
//       ),
//     );
//   }
// }

// import 'package:ruut_flutter/ruut_flutter.dart';
// import 'package:ruut_flutter/ui/ruut_home.dart';
// import 'package:flutter/material.dart';
// import 'package:mxe_mobile/base.ui.dart';
// import 'package:mxe_mobile/ui/profile/profile.vm.dart';

// class HelpPage extends StatefulWidget {
//   const HelpPage({super.key, required this.title});

//   final String title;

//   @override
//   State<HelpPage> createState() => _HelpPageState();
// }

// class _HelpPageState extends State<HelpPage> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<ProfileViewModel>(
//       onModelReady: (model) => model.init(),
//       builder: (context, model, child) {
//         final user = model.userService.userCredentials.value;

//         return Scaffold(
//           body: RuutChat(
//             inboxIdentifier: 'HwPQX4qqAEVtE6uQNnUsZuxq',
//             blogUrl: "",
//             logoUrl:
//                 "https://media.licdn.com/dms/image/v2/D4E0BAQGsjIPAbYXtEQ/company-logo_200_200/B4EZh5yPE_HoAI-/0/1754389870053?e=1757548800&v=beta&t=VYDL6Vh8AEwAlaffcK3oZN9-fxEtzfmPKOZLw5DaI9k",
//             showBlog: false,
//             showHelpCenter: false,
//             theme: RuutChatTheme(),
//             user: RuutUser(
//               // ✅ Use actual user data instead of hardcoded values
//               identifier: user.MXETag ?? user.id ?? 'unknown_user',
//               name: user.fullName ??
//                   '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim(),
//               email: user.email ?? 'no-email@mxe.com',
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// // ✅ Alternative version with better error handling and loading state
// class HelpPageWithLoading extends StatefulWidget {
//   const HelpPageWithLoading({super.key, required this.title});

//   final String title;

//   @override
//   State<HelpPageWithLoading> createState() => _HelpPageWithLoadingState();
// }

// class _HelpPageWithLoadingState extends State<HelpPageWithLoading> {
//   @override
//   Widget build(BuildContext context) {
//     return BaseView<ProfileViewModel>(
//       onModelReady: (model) => model.init(),
//       builder: (context, model, child) {
//         final user = model.userService.userCredentials.value;

//         // ✅ Show loading if user data is not available
//         if (user.id == null && user.MXETag == null) {
//           return Scaffold(
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text('Loading user information...'),
//                 ],
//               ),
//             ),
//           );
//         }

//         return Scaffold(
//           body: RuutChat(
//             inboxIdentifier: 'HwPQX4qqAEVtE6uQNnUsZuxq',
//             blogUrl: "",
//             logoUrl:
//                 "https://media.licdn.com/dms/image/v2/D4E0BAQGsjIPAbYXtEQ/company-logo_200_200/B4EZh5yPE_HoAI-/0/1754389870053?e=1757548800&v=beta&t=VYDL6Vh8AEwAlaffcK3oZN9-fxEtzfmPKOZLw5DaI9k",
//             showBlog: false,
//             showHelpCenter: false,
//             theme: RuutChatTheme(),
//             user: RuutUser(
//               // ✅ Smart fallbacks for user identification
//               identifier: _getUserIdentifier(user),
//               name: _getUserDisplayName(user),
//               email: _getUserEmail(user),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // ✅ Helper methods for clean user data extraction
//   String _getUserIdentifier(dynamic user) {
//     // Prefer MXETag, then id, then generate from email
//     if (user.MXETag?.isNotEmpty == true) {
//       return user.MXETag!;
//     }
//     if (user.id?.isNotEmpty == true) {
//       return user.id!;
//     }
//     if (user.email?.isNotEmpty == true) {
//       return 'user_${user.email!.split('@').first}';
//     }
//     return 'anonymous_${DateTime.now().millisecondsSinceEpoch}';
//   }

//   String _getUserDisplayName(dynamic user) {
//     // Try fullName first, then combine first/last, then fallback
//     if (user.fullName?.isNotEmpty == true) {
//       return user.fullName!;
//     }

//     final firstName = user.firstName ?? '';
//     final lastName = user.lastName ?? '';
//     final combinedName = '$firstName $lastName'.trim();

//     if (combinedName.isNotEmpty) {
//       return combinedName;
//     }

//     if (user.email?.isNotEmpty == true) {
//       return user.email!.split('@').first.replaceAll('.', ' ').toUpperCase();
//     }

//     return 'MXE User';
//   }

//   String _getUserEmail(dynamic user) {
//     return user.email?.isNotEmpty == true ? user.email! : 'support@mxe.com';
//   }
// }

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
