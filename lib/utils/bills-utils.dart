
import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/routes/routes.dart';

String? getRouteFromIdentifier(String identifier) {
  switch (identifier.toUpperCase()) {
    case "AIRTIME":
      return Routes.airtimePageRoute; 
    case "DATA":
      return Routes.dataPageRoute;
    case "UTILITY":
      return Routes.electricityPageRoute;
    case "CABLETV":
      return Routes.cablePageRoute;
    default:
      return null;
  }
}

BillsEnum? tryMatchBillEnum(String identifier) {
  try {
    return BillsEnum.values.firstWhere((e) => e.identifier == identifier);
  } catch (e) {
    return null;
  }
}

