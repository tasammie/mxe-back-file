// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/ui/home/nav_model.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';

// class BottomNavWidget extends StatelessWidget {
//   final int selectedIndex;

//   const BottomNavWidget({super.key, required this.selectedIndex});

//   @override
//   Widget build(BuildContext context) {
//     return BottomAppBar(
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: navigationModel.map((e) {
//             final isActive = e.index == selectedIndex;
//             return InkWell(
//               onTap: () {
//                 // Navigate to the appropriate route
//                 switch (e.index) {
//                   case 0:
//                     Navigator.pushNamedAndRemoveUntil(
//                         context, Routes.dashboardPageRoute, (_) => false);
//                     break;
//                   case 1:
//                     Navigator.pushNamedAndRemoveUntil(
//                         context, Routes.cardPageRoute, (_) => false);
//                     break;
//                   case 2:
//                     Navigator.pushNamedAndRemoveUntil(
//                         context, Routes.helpAndSupportPageRoute, (_) => false);
//                     break;
//                 }
//               },
//               splashFactory: NoSplash.splashFactory,
//               highlightColor: Colors.transparent,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   SvgPicture.asset(isActive ? e.activeIcon : e.icon),
//                   4.sbH,
//                   Text(
//                     e.title,
//                     style: TextStyle(
//                       color: isActive
//                           ? AppColors.moderateBlue
//                           : AppColors.textLight,
//                       fontSize: 12,
//                       fontWeight:
//                           isActive ? FontWeight.bold : FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
// }
