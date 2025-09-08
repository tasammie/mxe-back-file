import 'package:get_it/get_it.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/services/AppSessionManager.dart';
import 'package:mxe_mobile/core/services/app-cache.dart';
import 'package:mxe_mobile/core/services/app-settings.dart';
import 'package:mxe_mobile/core/services/auth-repository.dart';
import 'package:mxe_mobile/core/services/bills-repository.dart';
import 'package:mxe_mobile/core/services/biometrics-service.dart';
import 'package:mxe_mobile/core/services/biometric-auth-controller.dart';
import 'package:mxe_mobile/core/services/crypto-repo.dart';
import 'package:mxe_mobile/core/services/encryption-service.dart';
import 'package:mxe_mobile/core/services/firebase-service.dart';
import 'package:mxe_mobile/core/services/firebase-social-service.dart';
import 'package:mxe_mobile/core/services/navigation_service.dart';
import 'package:mxe_mobile/core/services/storage-service.dart';
import 'package:mxe_mobile/core/services/transactionservice.dart';
import 'package:mxe_mobile/core/services/transfer-repository.dart';
import 'package:mxe_mobile/core/services/user.service.dart';
import 'package:mxe_mobile/core/services/web-services/auth.api.dart';
import 'package:mxe_mobile/core/services/web-services/beneficiary-api.dart';
import 'package:mxe_mobile/core/services/web-services/bills-services.dart';
import 'package:mxe_mobile/core/services/web-services/crypto-api-file.dart';
import 'package:mxe_mobile/core/services/web-services/transactions-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/transfer-api-service.dart';
import 'package:mxe_mobile/core/services/web-services/upload-api.dart';
import 'package:mxe_mobile/core/services/web-services/user-api-service.dart';
import 'package:mxe_mobile/ui/auth/create-pin/create-pin.vm.dart';
import 'package:mxe_mobile/ui/auth/login/login.vm.dart';
import 'package:mxe_mobile/ui/auth/signup/signup.vm.dart';
import 'package:mxe_mobile/ui/auth/verify-otp/verify-otp.vm.dart';
import 'package:mxe_mobile/ui/bills/airtime/airtime.vm.dart';
import 'package:mxe_mobile/ui/bills/bills-beneficiaries/bills-beneficiaries.vm.dart';
import 'package:mxe_mobile/ui/bills/bills.vm.dart';
import 'package:mxe_mobile/ui/bills/cable/cable.vm.dart';
import 'package:mxe_mobile/ui/bills/data/data.vm.dart';
import 'package:mxe_mobile/ui/bills/electricity/electricity.vm.dart';
import 'package:mxe_mobile/ui/cards/card.vm.dart';
import 'package:mxe_mobile/ui/crypto/Transactions/transaction_view_model.dart';
import 'package:mxe_mobile/ui/crypto/home/backup/backup.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/home-tab.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/home.vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/wallet.vm.dart';
import 'package:mxe_mobile/ui/crypto/intro/crypto-onboarding.vm.dart';
import 'package:mxe_mobile/ui/crypto/notifications/crypto-notifications.vm.dart';
import 'package:mxe_mobile/ui/crypto/recieve/receive-asset.vm.dart';
import 'package:mxe_mobile/ui/crypto/trade/crypto-trade/marketViewModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/currency/chartViewModel.dart';
import 'package:mxe_mobile/ui/crypto/trade/trade-tab.vm.dart';
import 'package:mxe_mobile/ui/home/deposit/add-card/card.vm.dart';
import 'package:mxe_mobile/ui/home/deposit/deposit.vm.dart';
import 'package:mxe_mobile/ui/home/finance/finance.vm.dart';
import 'package:mxe_mobile/ui/home/home-tab.vm.dart';
import 'package:mxe_mobile/ui/home/home.vm.dart';
import 'package:mxe_mobile/ui/home/insights/insights.vm.dart';
import 'package:mxe_mobile/ui/home/notification/notification.vm.dart';
import 'package:mxe_mobile/ui/home/request/request.vm.dart';
import 'package:mxe_mobile/ui/home/save-usd/save-usd.vm.dart';
import 'package:mxe_mobile/ui/home/send/send.vm.dart';
import 'package:mxe_mobile/ui/home/verification/verification.vm.dart';
import 'package:mxe_mobile/ui/onboarding/onboarding.vm.dart';
import 'package:mxe_mobile/ui/profile/beneficiaries/beneficiaries.vm.dart';
import 'package:mxe_mobile/ui/profile/change-pin/change-pin.vm.dart';
import 'package:mxe_mobile/ui/profile/notification/notification-vm.dart';
import 'package:mxe_mobile/ui/profile/profile.vm.dart';
import 'package:mxe_mobile/ui/profile/saved-cards/saved-card.vm.dart';
import 'package:mxe_mobile/ui/profile/schedule-payment/schedule-payment.vm.dart';
import 'package:mxe_mobile/ui/profile/statement/statement.vm.dart';
import 'package:mxe_mobile/utils/initializer.dart';
import 'package:mxe_mobile/widgets/theme-provider.dart';
import 'package:mxe_mobile/widgets/transaction-pin/transfer-pin.vm.dart';
import 'package:flutter/foundation.dart';

GetIt getIt = GetIt.I;

dependenciesInjectorSetup() {
  debugPrint("🔧 Setting up dependency injection...");

  // ✅ Register only essential services first (lightweight)
  _registerEssentialServices();

  // ✅ Register ViewModels (lightweight - just class registration)
  _registerViewModels();

  // ✅ Register remaining services (lightweight)
  _registerRemainingServices();

  debugPrint("✅ Dependency injection setup completed");
}

// ✅ Register only essential services
void _registerEssentialServices() {
  // Services that are absolutely required for app startup
  getIt.registerLazySingleton<NavigationService>(() => NavigationService());
  getIt.registerLazySingleton<StorageService>(() => StorageService());
  getIt.registerLazySingleton<AppCache>(() => AppCache());
  getIt.registerLazySingleton<AppSessionManager>(() => AppSessionManager());
}

// ✅ Register ViewModels (just class registration - no instantiation)
void _registerViewModels() {
  // Auth ViewModels
  getIt.registerFactory<OnBoardingViewModel>(() => OnBoardingViewModel());
  getIt.registerFactory<LoginViewModel>(() => LoginViewModel());
  getIt.registerFactory<SignupViewModel>(() => SignupViewModel());
  getIt.registerFactory<HomeViewModel>(() => HomeViewModel());
  getIt.registerFactory<HomeTabViewModel>(() => HomeTabViewModel());
  getIt.registerFactory<InsightsViewModel>(() => InsightsViewModel());
  getIt.registerFactory<NotificationsViewModel>(() => NotificationsViewModel());
  getIt.registerFactory<DepositViewModel>(() => DepositViewModel());
  getIt.registerFactory<AddCardViewModel>(() => AddCardViewModel());
  getIt.registerLazySingleton<VerificationViewModel>(
      () => VerificationViewModel());
  getIt.registerFactory<BillsViewModel>(() => BillsViewModel());
  getIt.registerFactory<BuyAirtimeViewModel>(() => BuyAirtimeViewModel());
  getIt.registerFactory<BillsBeneficiariesViewModel>(
      () => BillsBeneficiariesViewModel());
  getIt.registerFactory<BuyDataViewModel>(() => BuyDataViewModel());
  getIt.registerFactory<BuyElectricityViewModel>(
      () => BuyElectricityViewModel());
  getIt.registerFactory<PayCableViewModel>(() => PayCableViewModel());
  getIt.registerFactory<CardViewModel>(() => CardViewModel());
  getIt.registerFactory<SendFundsViewModel>(() => SendFundsViewModel());
  getIt.registerFactory<ProfileViewModel>(() => ProfileViewModel());
  getIt.registerFactory<RequestViewModel>(() => RequestViewModel());
  getIt.registerFactory<BeneficiariesViewModel>(() => BeneficiariesViewModel());
  getIt.registerFactory<ChangePinViewModel>(() => ChangePinViewModel());
  getIt.registerFactory<SavedCardViewModel>(() => SavedCardViewModel());
  getIt.registerFactory<FinanceViewModel>(() => FinanceViewModel());
  getIt.registerFactory<AccountStatementViewModel>(
      () => AccountStatementViewModel());
  getIt.registerFactory<SchedulePaymentViewModel>(
      () => SchedulePaymentViewModel());
  getIt.registerFactory<SaveInUsdViewModel>(() => SaveInUsdViewModel());
  getIt.registerFactory<OtpVerificationViewModel>(
      () => OtpVerificationViewModel());
  getIt.registerFactory<TransferPinViewModel>(() => TransferPinViewModel());
  getIt.registerFactory<NotificationViewModel>(() => NotificationViewModel());
  getIt.registerFactory<CryptoHomeViewModel>(() => CryptoHomeViewModel());
  getIt.registerFactory<CryptoHomeTabViewModel>(() => CryptoHomeTabViewModel());
  getIt.registerFactory<CryptoNotificationsViewModel>(
      () => CryptoNotificationsViewModel());
  getIt.registerFactory<SwapViewModel>(() => SwapViewModel());
  getIt.registerFactory<BackUpCryptoViewModel>(() => BackUpCryptoViewModel());
  getIt.registerFactory<TradeHomeViewModel>(() => TradeHomeViewModel());
  getIt.registerFactory<TransactionViewModel>(() => TransactionViewModel());
  getIt.registerFactory<ReceiveAssetsViewModel>(() => ReceiveAssetsViewModel());
  getIt.registerFactory<CreatePinViewModel>(() => CreatePinViewModel());
}

// ✅ Register remaining services
void _registerRemainingServices() {
  // Services that can be initialized later
  getIt.registerLazySingleton(() => Initializer());
  getIt.registerLazySingleton(() => UserService());
  getIt.registerLazySingleton(() => TransferRepository());
  getIt.registerLazySingleton<TransactionService>(() => TransactionService());
  getIt.registerLazySingleton(() => EncryptionService());
  getIt.registerLazySingleton(() => BioMetricsService());
  getIt.registerLazySingleton(() => BiometricAuthController());
  getIt.registerLazySingleton(() => AppSettings());
  getIt.registerLazySingleton<AuthenticationApiService>(() =>
      AuthenticationApiService(
          getIt<StorageService>(), getIt<AuthenticationRepository>()));
  getIt.registerLazySingleton<UploadApiService>(() => UploadApiService(
      authenticationRepository: getIt<AuthenticationRepository>(),
      userService: getIt<UserService>(),
      cache: getIt<AppCache>()));
  getIt.registerLazySingleton<TransactionsApiService>(() =>
      TransactionsApiService(
          authenticationRepository: getIt<AuthenticationRepository>()));
  getIt.registerLazySingleton<BeneficiaryApiService>(
      () => BeneficiaryApiService());
  getIt.registerLazySingleton<UserApiService>(() => UserApiService(
      authenticationRepository: getIt<AuthenticationRepository>()));
  getIt.registerLazySingleton<AuthenticationRepository>(
      () => AuthenticationRepository(getIt<StorageService>()));
  getIt.registerLazySingleton<TransferApiService>(() => TransferApiService(
      authenticationRepository: getIt<AuthenticationRepository>()));
  getIt.registerLazySingleton<BillsRepository>(() => BillsRepository());
  getIt.registerLazySingleton<BillsApiService>(() => BillsApiService(
      authenticationRepository: getIt<AuthenticationRepository>()));

  // Crypto services
  getIt.registerLazySingleton<FirebaseService>(() => FirebaseService());

  // Social Auth Service - register with Firebase dependency check
  getIt.registerLazySingleton<SocialAuthService>(() {
    // Ensure Firebase is initialized before creating SocialAuthService
    try {
      // This will throw if Firebase is not initialized
      Firebase.app();
      return SocialAuthService();
    } catch (e) {
      debugPrint(
          '⚠️ Firebase not ready for SocialAuthService, creating with lazy initialization');
      return SocialAuthService();
    }
  });
  getIt.registerLazySingleton<CryptoWalletViewModel>(() =>
      CryptoWalletViewModel(getIt<UserApiService>(),
          getIt<CryptoMarketApiService>(), getIt<AppCache>()));
  getIt.registerLazySingleton<CryptoMarketApiService>(
      () => CryptoMarketApiService());
  getIt.registerLazySingleton<CryptoDataService>(() =>
      CryptoDataService(getIt<CryptoMarketApiService>(), getIt<AppCache>()));
  getIt.registerFactory<CryptoMarketViewModel>(() =>
      CryptoMarketViewModel(getIt<CryptoDataService>(), getIt<AppCache>()));
  getIt.registerLazySingleton<CryptoTradeViewModel>(
      () => CryptoTradeViewModel(getIt<CryptoDataService>()));

  // Theme
  getIt.registerLazySingleton<ThemeProvider>(() => ThemeProvider());
}
