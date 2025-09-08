// import 'package:flutter/cupertino.dart';
// import 'package:mxe_mobile/base.vm.dart';
// import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
// import 'package:mxe_mobile/core/model/banks-response.dart';
// import 'package:mxe_mobile/core/model/request/beneficiary.dart';
// import 'package:mxe_mobile/core/model/request/mxe-tag-withdrawals.dart';
// import 'package:mxe_mobile/core/model/request/transfer-request.dart';
// import 'package:mxe_mobile/core/model/res_model.dart';
// import 'package:mxe_mobile/core/model/withdrawal-beneficiary-response.dart';
// import 'package:mxe_mobile/core/services/auth-repository.dart';
// import 'package:mxe_mobile/core/services/transfer-repository.dart';
// import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
// import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
// import 'package:mxe_mobile/core/services/web-services/transfer-api-service.dart';
// import 'package:mxe_mobile/locator.dart';
// import 'package:mxe_mobile/routes/routes.dart';
// import 'package:mxe_mobile/utils/debounce.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

// class SendFundsViewModel extends BaseViewModel {
//   final beneficiaryNameController = TextEditingController();
//   final tagController = TextEditingController();
//   final accountNo = TextEditingController();
//   final transferApi = getIt<TransferApiService>();
//   final beneficiaryApi = getIt<BeneficiaryApiService>();
//   final authenticationRepo = getIt<AuthenticationRepository>();
//   final transactionApi = getIt<TransactionsApiService>();

//   ValueNotifier<List<String>> queryResult = ValueNotifier([]);
//   ValueNotifier<TransferCurrency> currency =
//       ValueNotifier(TransferCurrency.ngn);
//   ValueNotifier<bool> saveBeneficiary_ = ValueNotifier(false);
//   ValueNotifier<String?> localBeneficiaryName = ValueNotifier(null);
//   ValueNotifier<List<BankModel>> banksList = ValueNotifier([]);
//   ValueNotifier<BankModel?> selectedBank = ValueNotifier(null);
//   ValueNotifier<num> withdrawalFee = ValueNotifier(0);

//   ValueNotifier<List<WithdrawalBeneficiary>> withdrawalBeneficiaries =
//       ValueNotifier([]);

//   num numAmount = 0;
//   String? accountNumber;
//   String? sortCode;
//   String? swiftCode;
//   String? receiverName;
//   String? searchName;
//   String? userTag;

//   TextEditingController amountController = TextEditingController();
//   setAmount(String v) {
//     numAmount = num.tryParse(v) ?? 0;

//     if (v.isEmpty || numAmount == 0) {
//       amountController.text = "0";
//     } else {
//       try {
//         final formatted = formatPrice(v);
//         amountController.text = formatted.length > 1
//             ? formatted.substring(1).replaceAll(".00", "")
//             : "0";
//       } catch (e) {
//         debugPrint("⚠️ Format error in setAmount: $e");
//         amountController.text = "0";
//       }
//     }
//     fetchWithdrawalFee();
//     notifyListeners();
//   }

//   bool get isLocalBankTransfer =>
//       transferRepo.sendCurrency == TransferCurrency.ngn;
//   bool get hasBank => selectedBank.value != null;
//   bool get hasAccountNumber =>
//       accountNumber.isNotNullNorEmpty && accountNumber!.length > 3;
//   bool get hasSortCode => sortCode.isNotNullNorEmpty && sortCode!.length > 3;
//   bool get hasSwiftCode => swiftCode.isNotNullNorEmpty && swiftCode!.length > 3;
//   bool get hasReceiversName =>
//       receiverName.isNotNullNorEmpty && receiverName!.length > 3;

//   bool get isResolved =>
//       localBeneficiaryName.value.isNotNullNorEmpty &&
//       localBeneficiaryName.value!.length > 3;
//   bool get hasTag => queryResult.value.length != 0;
//   bool get hasRef => reference.isNotNullNorEmpty;
//   bool get hasAmount => numAmount > 50;
//   bool get hasBeneficiaryName => beneficiaryName.isNotNullNorEmpty;
//   bool get hasValue => (saveBeneficiary_.value)
//       ? hasTag && hasRef && hasBeneficiaryName
//       : hasTag && hasRef;

//   bool get hasTransferDetails => (isLocalBankTransfer)
//       ? hasBank && hasAccountNumber && isResolved
//       : hasBank &&
//           hasAccountNumber &&
//           hasSortCode &&
//           hasSwiftCode &&
//           hasReceiversName;
//   static bool isVerified(bool check) {
//     return check ? true : false;
//   }

//   String? reference;
//   String? beneficiaryName;

//   setTag(String v) {
//     userTag = v;
//     tagController.text = userTag ?? "";
//     notifyListeners();
//   }

//   setBank(BankModel v) {
//     selectedBank.value = v;
//     // print("selectedBank: ${v.bankName}, BankCode: ${v.bankCode},");
//     if (numAmount > 0) {
//       fetchWithdrawalFee();
//     }

//     notifyListeners();
//   }

//   setSaveBeneficiary(bool v) {
//     saveBeneficiary_.value = v;
//     notifyListeners();
//   }

//   setRef(String v) {
//     reference = v;
//     notifyListeners();
//   }

//   setBeneficiaryName(String v) {
//     beneficiaryName = v;
//     notifyListeners();
//   }

//   final transferRepo = getIt<TransferRepository>();

//   save1() {
//     transferRepo.sendCurrency = currency.value;
//     transferRepo.amount = numAmount;
//   }

//   // get1() async {
//   //   currency.value = transferRepo.sendCurrency!;
//   //   numAmount = transferRepo.amount;
//   //   await getBanks();
//   //   notifyListeners();
//   //   // print(banksList.value);
//   // }

//   get1() async {
//     currency.value =
//         transferRepo.sendCurrency ?? TransferCurrency.ngn;
//     numAmount = transferRepo.amount;
//     await getBanks();
//     notifyListeners();
//   }

//   setAccNo(String v) {
//     accountNumber = v;
//     notifyListeners();
//   }

//   setSortCode(String v) {
//     sortCode = v;
//     notifyListeners();
//   }

//   setSwiftCode(String v) {
//     swiftCode = v;
//     notifyListeners();
//   }

//   setReceiverName(String v) {
//     receiverName = v;
//     debugPrint(
//         "$hasBank $hasAccountNumber $hasSortCode $hasSwiftCode $hasReceiversName");
//     notifyListeners();
//   }

//   Future<void> getBanks() async {
//     // dropKeyboard();
//     startLoader();

//     try {
//       BankResModel res = await transferApi.getBanks();
//       // print("this is the response ${res.message}");
//       // if (res.message == 'Approved or completed successfully') {
//       if (res.message == 'Bank list found') {
//         List<BankModel> fetchedBanks =
//             res.data.map<BankModel>((e) => BankModel.fromJson(e)).toList();

//         fetchedBanks.sort((a, b) {
//           final nameA = a.bankName?.toLowerCase() ?? '';
//           final nameB = b.bankName?.toLowerCase() ?? '';
//           return nameA.compareTo(nameB);
//         });

//         banksList.value = fetchedBanks;
//         // print("these are the banks:::::::::::${fetchedBanks}");
//         notifyListeners();
//         stopLoader();
//       } else {
//         stopLoader();
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   Future<void> fetchWithdrawalFee() async {
//     // ✅ Add null checks before making API call
//     if (numAmount <= 0) {
//       debugPrint("⚠️ Amount is zero or negative, skipping fee fetch");
//       withdrawalFee.value = 0;
//       return;
//     }

//     if (selectedBank.value == null) {
//       debugPrint("⚠️ No bank selected, skipping fee fetch");
//       withdrawalFee.value = 0;
//       return;
//     }

//     if (selectedBank.value!.bankCode == null ||
//         selectedBank.value!.bankCode!.isEmpty) {
//       debugPrint("⚠️ Bank code is null or empty, skipping fee fetch");
//       withdrawalFee.value = 0;
//       return;
//     }

//     try {
//       debugPrint(
//           "🔄 Fetching withdrawal fee for amount: $numAmount, bank: ${selectedBank.value!.bankName}");

//       ResModel res = await transferApi.getWithdrawalFee(
//         amount: numAmount,
//         bankCode: selectedBank.value!.bankCode!,
//       );

//       if (res.success ?? false) {
//         // ✅ Handle different response formats
//         if (res.data != null) {
//           // Check if data is a Map (object) with fee field
//           if (res.data is Map<String, dynamic>) {
//             withdrawalFee.value = num.tryParse(res.data['fee'].toString()) ?? 0;
//           }
//           // Check if data is directly the fee value (number)
//           else if (res.data is num) {
//             withdrawalFee.value = res.data;
//           }
//           // Try to parse data as string to number
//           else {
//             withdrawalFee.value = num.tryParse(res.data.toString()) ?? 0;
//           }

//           debugPrint("💸 Withdrawal Fee: ${withdrawalFee.value}");
//         } else {
//           debugPrint("⚠️ Fee data is null in response");
//           withdrawalFee.value = 0;
//         }
//       } else {
//         debugPrint("⚠️ API returned unsuccessful response: ${res.message}");
//         withdrawalFee.value = 0;
//       }
//     } catch (e) {
//       debugPrint("❌ Error fetching withdrawal fee: $e");
//       withdrawalFee.value = 0;
//     }
//   }

//   // Replace the resolveAccount method in your SendFundsViewModel

//   resolveAccount() async {
//     dropKeyboard();
//     startLoader();

//     if (accountNumber == null || accountNumber!.isEmpty) {
//       stopLoader();
//       showCustomToast("Account number is required");
//       return;
//     }

//     if (selectedBank.value?.bankCode == null) {
//       stopLoader();
//       showCustomToast("Please select a bank");
//       return;
//     }

//     try {
//       // Log the bank details before making the request
//       print("🏦 Selected bank code: ${selectedBank.value!.bankCode!}");
//       print("🏦 Account number: $accountNumber");

//       ResModel res = await transferApi.resolveAccount(
//         accountNo: accountNumber!,
//         bankCode: selectedBank.value!.bankCode!,
//       );

//       // Check for success more flexibly - don't rely on exact message
//       if (res.statusCode == 200 || res.statusCode == 201) {
//         stopLoader();

//         // Extract the account name
//         String? resolvedName =
//             res.data != null ? res.data['accountName'] : null;
//         if (resolvedName == null || resolvedName.isEmpty) {
//           print("⚠️ Account name is null. Using account number as fallback.");
//           resolvedName = accountNumber;
//         }

//         localBeneficiaryName.value = resolvedName;
//         beneficiaryNameController.text = resolvedName!;
//         print("✅ Resolved Account Name: $resolvedName");
//         return;
//       } else {
//         stopLoader();
//         String errorMsg = res.message ?? "Could not verify account";
//         print("❌ Error message: $errorMsg");

//         if (res.statusCode == 404) {
//           showCustomToast(
//               "Account not found. Please check the account number and bank selection.");
//         } else {
//           showCustomToast(errorMsg);
//         }
//       }
//     } catch (e) {
//       debugPrint("❌ Exception: $e");
//       stopLoader();
//       showCustomToast("Account verification failed. Please try again.");
//     }
//   }

//   Future<void> transferToBank() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       debugPrint('💰 Starting bank transfer...');
//       debugPrint('📋 Transfer details:');
//       debugPrint('   Amount: ${transferRepo.amount}');
//       debugPrint('   Bank: ${selectedBank.value?.bankName}');
//       debugPrint('   Account: $accountNumber');
//       debugPrint('   User ID: ${getIt<AuthenticationRepository>().userId}');

//       final request = SendMoneyRequest(
//         amount: transferRepo.amount,
//         bankName: selectedBank.value?.bankName,
//         userId: getIt<AuthenticationRepository>().userId,
//         beneficiaryAccountNumber: accountNumber,
//         beneficiaryBankCode: selectedBank.value?.bankCode,
//         transactionPin: userService.transactionPin,
//       );

//       debugPrint('📤 Request payload: ${request.toJson()}');

//       ResModel res = await transferApi.withdrawMoneyRequest(request: request);

//       debugPrint('✅ API Response: $res');
//       debugPrint('✅ API Message: ${res.message}');
//       debugPrint('✅ API Status Code: ${res.statusCode}');
//       debugPrint('✅ API Data: ${res.data}');

//       // Handle specific error cases
//       if (res.statusCode == 400) {
//         // debugPrint('❌ Bad Request - Check field mapping');
//         showCustomToast("Request failed: ${res.message}");
//         stopLoader();
//         return;
//       }

//       if (res.message == "Invalid Account") {
//         showCustomToast(
//             " Account verification failed. Please check account number or bank details.");
//         stopLoader();
//         return;
//       }

//       if (res.success ?? false) {
//         if (saveBeneficiary_.value) {
//           await saveBeneficiary();
//         }

//         debugPrint('🎉 Bank transfer successful!');
//         stopLoader();

//         navigationService.navigateToReplace(Routes.transactionSuccessPageRoute,
//             argument: SuccessData(
//                 amount: "",
//                 title: "Your Funds Transfer was Successful",
//                 transType: "Transfer",
//                 recipient: localBeneficiaryName.value!,
//                 subTitle:
//                     "You have successfully transferred ${currency.value.code} ${formatPrice(numAmount.toString()).substring(1)} to ${localBeneficiaryName.value} ($accountNumber)"));
//         return;
//       } else {
//         debugPrint('❌ Transfer failed: ${res.message}');
//         stopLoader();
//         showCustomToast(res.message ?? "Transfer failed");
//       }
//     } catch (e) {
//       debugPrint('❌ Exception during transfer: $e');
//       stopLoader();
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   transferToMXeUser() async {
//     dropKeyboard();
//     startLoader();
//     try {
//       ResModel res = await transferApi.withdrawMoneyWithMxeTag(
//           request: MxeTagWithdrawalRequest(
//               amount: transferRepo.amount,
//               mxetag: userTag,
//               userId: getIt<AuthenticationRepository>().userId,
//               transactionPin: userService.transactionPin));
//       if (res.success ?? false) {
//         if (saveBeneficiary_.value) {
//           await saveBeneficiary();
//         }
//         stopLoader();

//         navigationService.navigateToReplace(Routes.transactionSuccessPageRoute,
//             argument: SuccessData(
//                 amount: '${formatPrice(numAmount.toString()).substring(1)}',
//                 title: "Your Funds Transfer was Successful",
//                 transType: "Transfer",
//                 recipient: "",
//                 subTitle:
//                     "You have successfully transferred  ${currency.value.code} ${formatPrice(numAmount.toString()).substring(1)} to ($userTag) "));
//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message!);
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   saveBeneficiary() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await beneficiaryApi.addWithdrawalBeneficiary(
//           request: WithdrawalBeneficiaryReq(
//               accountNumber: accountNumber,
//               bankCode: selectedBank.value?.bankCode,
//               userId: authenticationRepo.userId,
//               bankName: selectedBank.value?.bankName,
//               name: localBeneficiaryName.value));

//       if (res.success ?? false) {
//         stopLoader();
//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message ?? "");
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   getBeneficiaries() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await beneficiaryApi.getWithdrawalBeneficiary();
//       if (res.success ?? false) {
//         withdrawalBeneficiaries.value =
//             appCache.cacheWithdrawalBeneficiaries.value;
//         stopLoader();
//         notifyListeners();
//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message ?? "");
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   getAccNo(String? v) async {
//     print('this is the account number $v');
//     if (v == null || v.isEmpty) {
//       print("Account number is empty");
//       return;
//     }
//     accountNumber = v!;
//     print("✅ Entered Account Number: $accountNumber");
//     if (accountNumber?.length == 10 && selectedBank.value?.bankCode != null) {
//       await resolveAccount();
//     } else {
//       localBeneficiaryName.value = "";
//       notifyListeners();
//     }
//   }

//   bool _isQueryingUser = false;
//   bool get isQueryingUser => _isQueryingUser;

//   set isQueryingUser(bool value) {
//     _isQueryingUser = value;
//     notifyListeners();
//   }

//   searchBeneficiary(String v) {
//     withdrawalBeneficiaries.value = [];

//     if (v.isNotEmpty) {
//       for (WithdrawalBeneficiary e
//           in appCache.cacheWithdrawalBeneficiaries.value ?? []) {
//         if (e.bankName != null &&
//                 e.bankName!.toLowerCase().contains(v.toLowerCase()) ||
//             e.name != null && e.name!.toLowerCase().contains(v.toLowerCase()) ||
//             e.accountNumber != null &&
//                 e.accountNumber!
//                     .toString()
//                     .toLowerCase()
//                     .contains(v.toLowerCase())) {
//           withdrawalBeneficiaries.value.add(e);
//         }
//       }
//     } else {
//       withdrawalBeneficiaries.value
//           .addAll(appCache.cacheWithdrawalBeneficiaries.value);
//     }
//   }

//   void setBeneficiary(WithdrawalBeneficiary result) {
//     selectedBank.value = banksList.value
//         ?.firstWhere((element) => element.bankCode == result.bankCode);
//     localBeneficiaryName.value = result.name;
//     accountNumber = result.accountNumber.toString();
//     accountNo.text = accountNumber ?? "";
//     notifyListeners();
//   }

//   search(String q) async {
//     isLoading = true;
//     queryResult.value = [];
//     if (q.isNotEmpty) {
//       userTag = q;
//       searchName = q;
//       debounceThis(() async {
//         await getUserNames();
//       });
//     }
//     isLoading = false;
//   }

//   getUserNames() async {
//     dropKeyboard();
//     isLoading = true;

//     try {
//       // Use the new direct method
//       List<String> usernames =
//           await transactionApi.searchUserName(name: searchName);

//       debugPrint("🔍 Found usernames: $usernames");

//       // Clear and populate results
//       queryResult.value.clear();
//       queryResult.value.addAll(usernames);

//       isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       debugPrint(e.toString());
//       isLoading = false;
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   saveMXEBeneficiary() async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res = await beneficiaryApi.addWithdrawalBeneficiary(
//           request: WithdrawalBeneficiaryReq(
//               accountNumber: accountNumber,
//               bankCode: selectedBank.value?.bankCode,
//               userId: authenticationRepo.userId,
//               bankName: selectedBank.value?.bankName,
//               name: localBeneficiaryName.value));

//       if (res.success ?? false) {
//         stopLoader();
//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message ?? "");
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }

//   deleteWithdrawalBeneficiary({String? id, bool pop = true}) async {
//     dropKeyboard();
//     startLoader();

//     try {
//       ResModel res =
//           await beneficiaryApi.deleteWithdrawalBeneficiaryById(id: id);

//       if (res.success ?? false) {
//         await getBeneficiaries();
//         stopLoader();
//         if (pop) {
//           navigationService.goBack();
//         }
//         showCustomToast("Beneficiary Deleted Successfully", success: true);
//         return;
//       } else {
//         //update viewState
//         stopLoader();
//         //show error message if any
//         showCustomToast(res.message ?? "");
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//       stopLoader();
//       //show error message if any
//       showCustomToast(genericErrorMessage);
//     }
//   }
// }

import 'package:flutter/cupertino.dart';
import 'package:mxe_mobile/base.vm.dart';
import 'package:mxe_mobile/core/enum/fundtype-enum.dart';
import 'package:mxe_mobile/core/model/banks-response.dart';
import 'package:mxe_mobile/core/model/request/beneficiary.dart';
import 'package:mxe_mobile/core/model/request/mxe-tag-withdrawals.dart';
import 'package:mxe_mobile/core/model/request/transfer-request.dart';
import 'package:mxe_mobile/core/model/res_model.dart';
import 'package:mxe_mobile/core/model/withdrawal-beneficiary-response.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/transfer-repository.dart';
import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/transfer-api-service.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:mxe_mobile/utils/debounce.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:mxe_mobile/widgets/transaction-success/transaction-success-widget.dart';

class SendFundsViewModel extends BaseViewModel {
  final beneficiaryNameController = TextEditingController();
  final tagController = TextEditingController();
  final accountNo = TextEditingController();
  final transferApi = getIt<TransferApiService>();
  final beneficiaryApi = getIt<BeneficiaryApiService>();
  final authenticationRepo = getIt<AuthenticationRepository>();
  final transactionApi = getIt<TransactionsApiService>();

  ValueNotifier<List<String>> queryResult = ValueNotifier([]);
  ValueNotifier<TransferCurrency> currency =
      ValueNotifier(TransferCurrency.ngn);
  ValueNotifier<bool> saveBeneficiary_ = ValueNotifier(false);
  ValueNotifier<String?> localBeneficiaryName = ValueNotifier(null);
  ValueNotifier<List<BankModel>> banksList = ValueNotifier([]);
  ValueNotifier<BankModel?> selectedBank = ValueNotifier(null);
  ValueNotifier<num> withdrawalFee = ValueNotifier(0);

  ValueNotifier<List<WithdrawalBeneficiary>> withdrawalBeneficiaries =
      ValueNotifier([]);

  num numAmount = 0;
  String? accountNumber;
  String? sortCode;
  String? swiftCode;
  String? receiverName;
  String? searchName;
  String? userTag;

  TextEditingController amountController = TextEditingController();
  setAmount(String v) {
    numAmount = num.tryParse(v) ?? 0;

    if (v.isEmpty || numAmount == 0) {
      amountController.text = "0";
    } else {
      try {
        final formatted = formatPrice(v);
        amountController.text = formatted.length > 1
            ? formatted.substring(1).replaceAll(".00", "")
            : "0";
      } catch (e) {
        debugPrint("⚠️ Format error in setAmount: $e");
        amountController.text = "0";
      }
    }
    fetchWithdrawalFee();
    notifyListeners();
  }

  bool get isLocalBankTransfer =>
      transferRepo.sendCurrency == TransferCurrency.ngn;
  bool get hasBank => selectedBank.value != null;
  bool get hasAccountNumber =>
      accountNumber.isNotNullNorEmpty && accountNumber!.length > 3;
  bool get hasSortCode => sortCode.isNotNullNorEmpty && sortCode!.length > 3;
  bool get hasSwiftCode => swiftCode.isNotNullNorEmpty && swiftCode!.length > 3;
  bool get hasReceiversName =>
      receiverName.isNotNullNorEmpty && receiverName!.length > 3;

  bool get isResolved =>
      localBeneficiaryName.value.isNotNullNorEmpty &&
      localBeneficiaryName.value!.length > 3;
  bool get hasTag => queryResult.value.length != 0;
  bool get hasRef => reference.isNotNullNorEmpty;
  bool get hasAmount => numAmount > 50;
  bool get hasBeneficiaryName => beneficiaryName.isNotNullNorEmpty;
  bool get hasValue => (saveBeneficiary_.value)
      ? hasTag && hasRef && hasBeneficiaryName
      : hasTag && hasRef;

  bool get hasTransferDetails => (isLocalBankTransfer)
      ? hasBank && hasAccountNumber && isResolved
      : hasBank &&
          hasAccountNumber &&
          hasSortCode &&
          hasSwiftCode &&
          hasReceiversName;
  static bool isVerified(bool check) {
    return check ? true : false;
  }

  String? reference;
  String? beneficiaryName;

  setTag(String v) {
    userTag = v;
    tagController.text = userTag ?? "";
    notifyListeners();
  }

  setBank(BankModel v) {
    selectedBank.value = v;
    // print("selectedBank: ${v.bankName}, BankCode: ${v.bankCode},");
    if (numAmount > 0) {
      fetchWithdrawalFee();
    }

    notifyListeners();
  }

  setSaveBeneficiary(bool v) {
    saveBeneficiary_.value = v;
    notifyListeners();
  }

  setRef(String v) {
    reference = v;
    notifyListeners();
  }

  setBeneficiaryName(String v) {
    beneficiaryName = v;
    notifyListeners();
  }

  final transferRepo = getIt<TransferRepository>();

  save1() {
    transferRepo.sendCurrency = currency.value;
    transferRepo.amount = numAmount;
  }

  // get1() async {
  //   currency.value = transferRepo.sendCurrency!;
  //   numAmount = transferRepo.amount;
  //   await getBanks();
  //   notifyListeners();
  //   // print(banksList.value);
  // }

  get1() async {
    currency.value =
        transferRepo.sendCurrency ?? TransferCurrency.ngn; // ← Add ?? default
    numAmount = transferRepo.amount;
    await getBanks();
    notifyListeners();
  }

  setAccNo(String v) {
    accountNumber = v;
    notifyListeners();
  }

  setSortCode(String v) {
    sortCode = v;
    notifyListeners();
  }

  setSwiftCode(String v) {
    swiftCode = v;
    notifyListeners();
  }

  setReceiverName(String v) {
    receiverName = v;
    debugPrint(
        "$hasBank $hasAccountNumber $hasSortCode $hasSwiftCode $hasReceiversName");
    notifyListeners();
  }

  Future<void> getBanks() async {
    // dropKeyboard();
    startLoader();

    try {
      BankResModel res = await transferApi.getBanks();
      // print("this is the response ${res.message}");
      // if (res.message == 'Approved or completed successfully') {
      if (res.message == 'Bank list found') {
        List<BankModel> fetchedBanks =
            res.data.map<BankModel>((e) => BankModel.fromJson(e)).toList();

        fetchedBanks.sort((a, b) {
          final nameA = a.bankName?.toLowerCase() ?? '';
          final nameB = b.bankName?.toLowerCase() ?? '';
          return nameA.compareTo(nameB);
        });

        banksList.value = fetchedBanks;
        // print("these are the banks:::::::::::${fetchedBanks}");
        notifyListeners();
        stopLoader();
      } else {
        stopLoader();
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  Future<void> fetchWithdrawalFee() async {
    // ✅ Add null checks before making API call
    if (numAmount <= 0) {
      debugPrint("⚠️ Amount is zero or negative, skipping fee fetch");
      withdrawalFee.value = 0;
      return;
    }

    if (selectedBank.value == null) {
      debugPrint("⚠️ No bank selected, skipping fee fetch");
      withdrawalFee.value = 0;
      return;
    }

    if (selectedBank.value!.bankCode == null ||
        selectedBank.value!.bankCode!.isEmpty) {
      debugPrint("⚠️ Bank code is null or empty, skipping fee fetch");
      withdrawalFee.value = 0;
      return;
    }

    try {
      debugPrint(
          "🔄 Fetching withdrawal fee for amount: $numAmount, bank: ${selectedBank.value!.bankName}");

      ResModel res = await transferApi.getWithdrawalFee(
        amount: numAmount,
        bankCode: selectedBank.value!.bankCode!,
      );

      if (res.success ?? false) {
        // ✅ Handle different response formats
        if (res.data != null) {
          // Check if data is a Map (object) with fee field
          if (res.data is Map<String, dynamic>) {
            withdrawalFee.value = num.tryParse(res.data['fee'].toString()) ?? 0;
          }
          // Check if data is directly the fee value (number)
          else if (res.data is num) {
            withdrawalFee.value = res.data;
          }
          // Try to parse data as string to number
          else {
            withdrawalFee.value = num.tryParse(res.data.toString()) ?? 0;
          }

          debugPrint("💸 Withdrawal Fee: ${withdrawalFee.value}");
        } else {
          debugPrint("⚠️ Fee data is null in response");
          withdrawalFee.value = 0;
        }
      } else {
        debugPrint("⚠️ API returned unsuccessful response: ${res.message}");
        withdrawalFee.value = 0;
      }
    } catch (e) {
      debugPrint("❌ Error fetching withdrawal fee: $e");
      withdrawalFee.value = 0;
    }
  }

  // Replace the resolveAccount method in your SendFundsViewModel

  resolveAccount() async {
    dropKeyboard();
    startLoader();

    if (accountNumber == null || accountNumber!.isEmpty) {
      stopLoader();
      showCustomToast("Account number is required");
      return;
    }

    if (selectedBank.value?.bankCode == null) {
      stopLoader();
      showCustomToast("Please select a bank");
      return;
    }

    try {
      // Log the bank details before making the request
      print("🏦 Selected bank code: ${selectedBank.value!.bankCode!}");
      print("🏦 Account number: $accountNumber");

      ResModel res = await transferApi.resolveAccount(
        accountNo: accountNumber!,
        bankCode: selectedBank.value!.bankCode!,
      );

      // Check for success more flexibly - don't rely on exact message
      if (res.statusCode == 200 || res.statusCode == 201) {
        stopLoader();

        // Extract the account name
        String? resolvedName =
            res.data != null ? res.data['accountName'] : null;
        if (resolvedName == null || resolvedName.isEmpty) {
          print("⚠️ Account name is null. Using account number as fallback.");
          resolvedName = accountNumber;
        }

        localBeneficiaryName.value = resolvedName;
        beneficiaryNameController.text = resolvedName!;
        print("✅ Resolved Account Name: $resolvedName");
        return;
      } else {
        stopLoader();
        String errorMsg = res.message ?? "Could not verify account";
        print("❌ Error message: $errorMsg");

        if (res.statusCode == 404) {
          showCustomToast(
              "Account not found. Please check the account number and bank selection.");
        } else {
          showCustomToast(errorMsg);
        }
      }
    } catch (e) {
      debugPrint("❌ Exception: $e");
      stopLoader();
      showCustomToast("Account verification failed. Please try again.");
    }
  }

  Future<void> transferToBank() async {
    dropKeyboard();
    startLoader();

    try {
      debugPrint('💰 Starting bank transfer...');
      debugPrint('📋 Transfer details:');
      debugPrint('   Amount: ${transferRepo.amount}');
      debugPrint('   Bank: ${selectedBank.value?.bankName}');
      debugPrint('   Account: $accountNumber');
      debugPrint('   User ID: ${getIt<AuthenticationRepository>().userId}');

      final request = SendMoneyRequest(
        amount: transferRepo.amount,
        bankName: selectedBank.value?.bankName,
        userId: getIt<AuthenticationRepository>().userId,
        beneficiaryAccountNumber: accountNumber,
        beneficiaryBankCode: selectedBank.value?.bankCode,
        transactionPin: userService.transactionPin,
      );

      debugPrint('📤 Request payload: ${request.toJson()}');

      ResModel res = await transferApi.withdrawMoneyRequest(request: request);

      debugPrint('✅ API Response: $res');
      debugPrint('✅ API Message: ${res.message}');
      debugPrint('✅ API Status Code: ${res.statusCode}');
      debugPrint('✅ API Data: ${res.data}');

      // Handle specific error cases
      if (res.statusCode == 400) {
        // debugPrint('❌ Bad Request - Check field mapping');
        showCustomToast("Request failed: ${res.message}");
        stopLoader();
        return;
      }

      if (res.message == "Invalid Account") {
        showCustomToast(
            " Account verification failed. Please check account number or bank details.");
        stopLoader();
        return;
      }

      if (res.success ?? false) {
        if (saveBeneficiary_.value) {
          await saveBeneficiary();
        }

        debugPrint('🎉 Bank transfer successful!');
        stopLoader();

        navigationService.navigateToReplace(Routes.transactionSuccessPageRoute,
            argument: SuccessData(
                amount: "NGN ${transferRepo.amount}",
                title: "Your Funds Transfer was Successful",
                transType: "Transfer",
                recipient: localBeneficiaryName.value!,
                subTitle:
                    "You have successfully transferred ${currency.value.code} ${formatPrice(numAmount.toString()).substring(1)} to ${localBeneficiaryName.value} ($accountNumber)"));
        return;
      } else {
        debugPrint('❌ Transfer failed: ${res.message}');
        stopLoader();
        showCustomToast(res.message ?? "Transfer failed");
      }
    } catch (e) {
      debugPrint('❌ Exception during transfer: $e');
      stopLoader();
      showCustomToast(genericErrorMessage);
    }
  }

  transferToMXeUser() async {
    dropKeyboard();
    startLoader();
    try {
      ResModel res = await transferApi.withdrawMoneyWithMxeTag(
          request: MxeTagWithdrawalRequest(
              amount: transferRepo.amount,
              mxetag: userTag,
              userId: getIt<AuthenticationRepository>().userId,
              transactionPin: userService.transactionPin));
      if (res.success ?? false) {
        if (saveBeneficiary_.value) {
          await saveBeneficiary();
        }
        stopLoader();

        navigationService.navigateToReplace(Routes.transactionSuccessPageRoute,
            argument: SuccessData(
                amount: '${formatPrice(numAmount.toString()).substring(1)}',
                title: "Your Funds Transfer was Successful",
                transType: "Transfer",
                recipient: "",
                subTitle:
                    "You have successfully transferred  ${currency.value.code} ${formatPrice(numAmount.toString()).substring(1)} to ($userTag) "));
        return;
      } else {
        //update viewState
        stopLoader();
        //show error message if any
        showCustomToast(res.message!);
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      //show error message if any
      showCustomToast(genericErrorMessage);
    }
  }

  saveBeneficiary() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await beneficiaryApi.addWithdrawalBeneficiary(
          request: WithdrawalBeneficiaryReq(
              accountNumber: accountNumber,
              bankCode: selectedBank.value?.bankCode,
              userId: authenticationRepo.userId,
              bankName: selectedBank.value?.bankName,
              name: localBeneficiaryName.value));

      if (res.success ?? false) {
        stopLoader();
        return;
      } else {
        //update viewState
        stopLoader();
        //show error message if any
        showCustomToast(res.message ?? "");
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      //show error message if any
      showCustomToast(genericErrorMessage);
    }
  }

  getBeneficiaries() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await beneficiaryApi.getWithdrawalBeneficiary();
      if (res.success ?? false) {
        withdrawalBeneficiaries.value =
            appCache.cacheWithdrawalBeneficiaries.value;
        stopLoader();
        notifyListeners();
        return;
      } else {
        //update viewState
        stopLoader();
        //show error message if any
        showCustomToast(res.message ?? "");
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      //show error message if any
      showCustomToast(genericErrorMessage);
    }
  }

  getAccNo(String? v) async {
    print('this is the account number $v');
    if (v == null || v.isEmpty) {
      print("Account number is empty");
      return;
    }
    accountNumber = v!;
    print("✅ Entered Account Number: $accountNumber");
    if (accountNumber?.length == 10 && selectedBank.value?.bankCode != null) {
      await resolveAccount();
    } else {
      localBeneficiaryName.value = "";
      notifyListeners();
    }
  }

  bool _isQueryingUser = false;
  bool get isQueryingUser => _isQueryingUser;

  set isQueryingUser(bool value) {
    _isQueryingUser = value;
    notifyListeners();
  }

  searchBeneficiary(String v) {
    withdrawalBeneficiaries.value = [];

    if (v.isNotEmpty) {
      for (WithdrawalBeneficiary e
          in appCache.cacheWithdrawalBeneficiaries.value ?? []) {
        if (e.bankName != null &&
                e.bankName!.toLowerCase().contains(v.toLowerCase()) ||
            e.name != null && e.name!.toLowerCase().contains(v.toLowerCase()) ||
            e.accountNumber != null &&
                e.accountNumber!
                    .toString()
                    .toLowerCase()
                    .contains(v.toLowerCase())) {
          withdrawalBeneficiaries.value.add(e);
        }
      }
    } else {
      withdrawalBeneficiaries.value
          .addAll(appCache.cacheWithdrawalBeneficiaries.value);
    }
  }

  void setBeneficiary(WithdrawalBeneficiary result) {
    selectedBank.value = banksList.value
        ?.firstWhere((element) => element.bankCode == result.bankCode);
    localBeneficiaryName.value = result.name;
    accountNumber = result.accountNumber.toString();
    accountNo.text = accountNumber ?? "";
    notifyListeners();
  }

  search(String q) async {
    isLoading = true;
    queryResult.value = [];
    if (q.isNotEmpty) {
      userTag = q;
      searchName = q;
      debounceThis(() async {
        await getUserNames();
      });
    }
    isLoading = false;
  }

  getUserNames() async {
    dropKeyboard();
    isLoading = true;

    try {
      // Use the new direct method
      List<String> usernames =
          await transactionApi.searchUserName(name: searchName);

      debugPrint("🔍 Found usernames: $usernames");

      // Clear and populate results
      queryResult.value.clear();
      queryResult.value.addAll(usernames);

      isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
      isLoading = false;
      showCustomToast(genericErrorMessage);
    }
  }

  saveMXEBeneficiary() async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res = await beneficiaryApi.addWithdrawalBeneficiary(
          request: WithdrawalBeneficiaryReq(
              accountNumber: accountNumber,
              bankCode: selectedBank.value?.bankCode,
              userId: authenticationRepo.userId,
              bankName: selectedBank.value?.bankName,
              name: localBeneficiaryName.value));

      if (res.success ?? false) {
        stopLoader();
        return;
      } else {
        //update viewState
        stopLoader();
        //show error message if any
        showCustomToast(res.message ?? "");
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      //show error message if any
      showCustomToast(genericErrorMessage);
    }
  }

  deleteWithdrawalBeneficiary({String? id, bool pop = true}) async {
    dropKeyboard();
    startLoader();

    try {
      ResModel res =
          await beneficiaryApi.deleteWithdrawalBeneficiaryById(id: id);

      if (res.success ?? false) {
        await getBeneficiaries();
        stopLoader();
        if (pop) {
          navigationService.goBack();
        }
        showCustomToast("Beneficiary Deleted Successfully", success: true);
        return;
      } else {
        //update viewState
        stopLoader();
        //show error message if any
        showCustomToast(res.message ?? "");
      }
    } catch (e) {
      debugPrint(e.toString());
      stopLoader();
      //show error message if any
      showCustomToast(genericErrorMessage);
    }
  }
}
