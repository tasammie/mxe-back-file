

import 'package:mxe_mobile/core/enum/bills-enum.dart';
import 'package:mxe_mobile/core/enum/eSchedule.dart';
import 'package:mxe_mobile/core/model/request/bills-request.dart';

class BillsRepository {
  String? phone;
  num amount = 0;
  String? beneficiaryName;
  bool? saveBeneficiary;
  bool? schedulePayment;
  
  NetworkProvider? networkProvider;
  
  BillService? selectedDataProvider;
  
  DataPlan? selectedDataPlan;
  
  BillService? selectedCableProvider;
  
  CablePlan? selectedCablePlan;
  
  BillService? selectedElectricityProvider;

   EScheduleType? scheduleType;
  
  ElectricityProviderEnum? electricityProviderEnum; 
 
  CableMeta? cableProvider;
  String? meterNo;
  String? betUserID;
  String? smartCardNo;
}
