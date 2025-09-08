import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/routes/routes.dart';

class IDSelectionSheet extends StatelessWidget {
  final Function(String) onSelect;

  const IDSelectionSheet({key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.boldSemantic,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Which kind of ID would you like to use?",
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          ListTile(
            title: Text("Passport",
                style: TextStyle(color: AppColors.primaryDark)),
            onTap: () => _onSelect(context, "Passport"),
          ),
          ListTile(
            title: Text("Driving Licence",
                style: TextStyle(color: AppColors.primaryDark)),
            onTap: () => _onSelect(context, "Driving Licence"),
          ),
          ListTile(
            title: Text("National Identity Card",
                style: TextStyle(color: AppColors.primaryDark)),
            onTap: () => _onSelect(context, "nin"),
          ),
          SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text("Cancel", style: TextStyle(color: AppColors.primaryDark)),
          ),
        ],
      ),
    );
  }

  void _onSelect(BuildContext context, String idType) {
  Navigator.pop(context);
  onSelect(idType);
  // Immediately navigate to IdNumberVerify with the selected type
  Navigator.pushNamed(
    context,
    Routes.idVerificationPageRoute,
    arguments: idType,
  );
}
}

// void showIDSelectionSheet(BuildContext context, Function(String) onSelect) {
//   showModalBottomSheet(
//     context: context,
//     builder: (context) => IDSelectionSheet(onSelect: onSelect),
//   );
// }
