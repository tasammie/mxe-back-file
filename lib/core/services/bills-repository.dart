

import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';

class BillsRepository {
  String? phone;
  num amount = 0;
  String? beneficiaryName;
  bool? saveBeneficiary;
  bool? schedulePayment;
  
  // ✅ Keep NetworkProvider for airtime compatibility
  NetworkProvider? networkProvider;
  
  // ✅ Add BillService for data compatibility
  BillService? selectedDataProvider;
  
  // ✅ Add DataPlan for data purchases
  DataPlan? selectedDataPlan;
  
  // ✅ Add BillService for cable compatibility
  BillService? selectedCableProvider;
  
  // ✅ Add CablePlan for cable purchases
  CablePlan? selectedCablePlan;
  
  // ✅ Add BillService for electricity compatibility
  BillService? selectedElectricityProvider;

   EScheduleType? scheduleType;
  
  ElectricityProviderEnum? electricityProviderEnum; // Keep for backward compatibility
  // BettingProviderEnum? bettingProvider;
  // CableEnum? cableProvider; // Keep for backward compatibility
  CableMeta? cableProvider;
  String? meterNo;
  String? betUserID;
  String? smartCardNo;
}
