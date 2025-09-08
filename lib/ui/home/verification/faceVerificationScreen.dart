import 'package:flutter/material.dart';
import 'package:mxe_mobile/routes/routes.dart';
import 'package:smile_id/products/biometric/smile_id_biometric_kyc.dart';
import 'package:mxe_mobile/locator.dart';
import 'package:mxe_mobile/ui/home/verification/verification.vm.dart';

class FaceVerificationScreen extends StatelessWidget {
  const FaceVerificationScreen({super.key});

  String getMappedIdType(String label) {
    debugPrint("[FaceVerification] Mapping ID type: '$label'");

    switch (label.toLowerCase().trim()) {
      case "national identity card":
      case "nin":
        return "NIN_V2";
      case "passport":
        return "PASSPORT";
      case "driver's license":
      case "drivers license":
      case "driving license":
        return "DRIVERS_LICENSE";
      case "voter's card":
      case "voter card":
        return "VOTER_ID";
      default:
        debugPrint("[FaceVerification] ⚠️ Unrecognized ID type: '$label'");
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get data from route arguments or ViewModel as fallback
    final args = ModalRoute.of(context)?.settings.arguments;
    final model = getIt<VerificationViewModel>();

    // Try to get from arguments first, fallback to ViewModel
    String rawIdType = '';
    String idNumber = '';

    if (args is Map<String, dynamic>) {
      rawIdType = args['idType'] ?? '';
      idNumber = args['idNumber'] ?? '';
      debugPrint(
          "[FaceVerification] Received Map - IdType: '$rawIdType', IdNumber: '$idNumber'");
    } else if (args is String) {
      rawIdType = args;
      idNumber = model.idNumber; // Fallback to ViewModel
      debugPrint(
          "[FaceVerification] Received String - IdType: '$rawIdType', IdNumber: '$idNumber'");
    } else {
      // Complete fallback to ViewModel
      rawIdType = model.idType;
      idNumber = model.idNumber;
      debugPrint(
          "[FaceVerification] Using ViewModel - IdType: '$rawIdType', IdNumber: '$idNumber'");
    }

    return Scaffold(
      appBar: AppBar(title: const Text("SmileID Face Verification")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              final idType = getMappedIdType(rawIdType);
              const country = 'NG'; // Default country

              debugPrint(
                  "[SmileID] Params → ID Type: $idType | ID Number: $idNumber | Country: $country");

              if (idType.isEmpty || idNumber.isEmpty) {
                debugPrint("[SmileID] ❌ Invalid ID Type or Number.");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Unsupported or missing ID Type/Number."),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              debugPrint("[SmileID] Launching biometric KYC screen...");

              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => SmileIDBiometricKYC(
                    country: country,
                    idType: idType,
                    idNumber: idNumber,
                    showInstructions: true,
                    useStrictMode: true,
                    consentGrantedDate: DateTime.now().toIso8601String(),
                    personalDetailsConsentGranted: true,
                    contactInformationConsentGranted: true,
                    documentInformationConsentGranted: true,
                    onSuccess: (String? result) {
                      Navigator.pushReplacementNamed(
                        context,
                        Routes.verificationCompleteRoute,
                      );
                    },
                    onError: (String errorMessage) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Verification failed")),
                      );
                    },
                  ),
                ),
              );
            } catch (e, stacktrace) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text("Something went wrong launching face verification."),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: const Text("Start Face Biometric Verification"),
        ),
      ),
    );
  }
}
