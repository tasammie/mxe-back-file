// import 'package:contacts_service/contacts_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:mxe_mobile/widgets/initials-widget.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';

// class ContactListPage extends StatefulWidget {
//   const ContactListPage({Key? key}) : super(key: key);

//   @override
//   State<ContactListPage> createState() => _ContactListPageState();
// }

// class _ContactListPageState extends State<ContactListPage> {
//   List<Contact> contacts = [];
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     fetchContacts();
//   }

//   Future<void> fetchContacts() async {
//     final status = await Permission.contacts.request();
//     if (status.isGranted) {
//       final List<Contact> _contacts =
//           (await ContactsService.getContacts()).toList();
//       setState(() {
//         contacts = _contacts;
//         isLoading = false;
//       });
//     } else {
//       setState(() => isLoading = false);
//       // Show error or prompt again
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgColor,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgColor,
//         elevation: 0,
//         leading: BackButton(color: AppColors.bgContrast),
//         title: Text(
//           "Contacts",
//           style: GoogleFonts.plusJakartaSans(
//               fontWeight: FontWeight.w700,
//               fontSize: 20.sp,
//               color: AppColors.bgContrast),
//         ),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : ListView.builder(
//               itemCount: contacts.length,
//               itemBuilder: (context, index) {
//                 final c = contacts[index];
//                 final name = c.displayName ?? '';
//                 final initials = name.isNotEmpty
//                     ? name.trim().split(' ').map((e) => e[0]).join()
//                     : '';

//                 return ListTile(
//                   contentPadding:
//                       EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
//                   leading: (c.avatar != null && c.avatar!.isNotEmpty)
//                       ? CircleAvatar(backgroundImage: MemoryImage(c.avatar!))
//                       : UserNameWidget(userFullName: initials),
//                   title: Text(name,
//                       style: GoogleFonts.plusJakartaSans(
//                           fontWeight: FontWeight.w600, fontSize: 16.sp)),
//                   subtitle: Text(
//                     c.phones!.isNotEmpty ? c.phones!.first.value! : '',
//                     style: GoogleFonts.plusJakartaSans(
//                         fontWeight: FontWeight.w400,
//                         fontSize: 14.sp,
//                         color: AppColors.textLight),
//                   ),
//                   onTap: () {

//                     Navigator.pop(context, c); // optional
//                   },
//                 );
//               },
//             ),
//     );
//   }
// }

// import 'package:contacts_service/contacts_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:mxe_mobile/widgets/initials-widget.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';

// class ContactListPage extends StatefulWidget {
//   const ContactListPage({Key? key}) : super(key: key);

//   @override
//   State<ContactListPage> createState() => _ContactListPageState();
// }

// class _ContactListPageState extends State<ContactListPage> {
//   List<Contact> allContacts = [];
//   List<Contact> filteredContacts = [];
//   bool isLoading = true;
//   final TextEditingController _searchController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     fetchContacts();
//     _searchController.addListener(_filterContacts);
//   }

//   Future<void> fetchContacts() async {
//     final status = await Permission.contacts.request();
//     if (status.isGranted) {
//       final List<Contact> _contacts =
//           (await ContactsService.getContacts(withThumbnails: false)).toList();
//       _contacts.removeWhere((c) =>
//           (c.displayName ?? '').isEmpty ||
//           c.phones == null ||
//           c.phones!.isEmpty);

//       setState(() {
//         allContacts = _contacts;
//         filteredContacts = _contacts;
//         isLoading = false;
//       });
//     } else {
//       setState(() => isLoading = false);
//     }
//   }

//   void _filterContacts() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       filteredContacts = allContacts.where((c) {
//         final name = (c.displayName ?? '').toLowerCase();
//         final hasMxeTag = name.contains('@');
//         return name.contains(query) || hasMxeTag;
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgColor,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgColor,
//         elevation: 0,
//         leading: BackButton(color: AppColors.bgContrast),
//         title: Text(
//           "Contacts",
//           style: GoogleFonts.plusJakartaSans(
//               fontWeight: FontWeight.w700,
//               fontSize: 20.sp,
//               color: AppColors.bgContrast),
//         ),
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: 16.w),
//             child: Icon(Icons.search, color: AppColors.bgContrast),
//           )
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 Padding(
//                   padding:
//                       EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//                   child: TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: 'Search by name or @tag',
//                       prefixIcon: Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.grey.shade100,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: filteredContacts.length,
//                     itemBuilder: (context, index) {
//                       final c = filteredContacts[index];
//                       final name = c.displayName ?? '';
//                       final initials = name.isNotEmpty
//                           ? name.trim().split(' ').map((e) => e[0]).join()
//                           : '';

//                       return ListTile(
//                         contentPadding: EdgeInsets.symmetric(
//                             horizontal: 20.w, vertical: 8.h),
//                         leading: UserNameWidget(userFullName: initials),
//                         title: Text(name,
//                             style: GoogleFonts.plusJakartaSans(
//                                 fontWeight: FontWeight.w600, fontSize: 16.sp)),
//                         subtitle: Text(
//                           c.phones!.isNotEmpty ? c.phones!.first.value! : '',
//                           style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 14.sp,
//                               color: AppColors.textLight),
//                         ),
//                         onTap: () => Navigator.pop(context, c),
//                       );
//                     },
//                   ),
//                 )
//               ],
//             ),
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
// }
