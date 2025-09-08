class ApiRoutes {
  static const String registerPhoneNumber = "auth/UserSignup";
  static const String verifyCode =
      "auth/userification/verify-signup-or-login-code";
  static String resendOtpCode(String id) => "users/userResend-otp-code/$id";
  static String updateUser(String? id) => "users/user/$id";
  static const String loginRoute = "auth/Userlogin";
  static const String savedLoginRoute = "auth/SavedUserLogin";
  static const String generateRandomMxeTags = "users/generate-random-mxe-tags";
  static const String addPasswordAfterLogin =
      "users/add-password/add-password-after-signup";
  static const String verificationPin = "/users/verify-transaction-pin";
  static const String changePin = "users/verification/change-password";
  static const String verifyEmailOTP = 'otp/verify-email-otp';
  static String getUser(String id) => 'users/user-details/$id';
  static String requestForgotPasswordOTP(String phone) =>
      'users/verification/initiate-forgot-password-flow/$phone';
  static String verifyForgotPasswordOTP(String code) =>
      'users/verification/finalize-forgot-password-flow/$code';
  static const String resetPasswordRoute = "users/verification/change-password";
  static const String updateForgotPassword = 'auth/update-password';
  static const String requestEmailOTP = 'otp/create-email-otp';
  static const String requestPasswordReset = 'auth/request/reset';
  static const String requestPasswordResetOTP = 'auth/request/reset-otp';
  static const String validatePasswordResetOTP = "auth/verify/reset-otp";
  static const String resetPassword = 'auth/reset';
  static const String verifyEmail = 'auth/verify/email';
  static const String socialSignIn = '/auth/third-party-login-signup';
  static const String deleteUser = '/users/delete-by-phone';

  ///Beneficiary
  static const String createAirtimeAndDataBeneficiary =
      "beneficiaries/create-airtime-and-data-beneficiary";
  static String getAirtimeAndDataBeneficiary(String id) =>
      "beneficiaries/beneficiaries/airtime-and-data/$id";
  static String deleteAirtimeAndDataBeneficiary(String id) =>
      "/beneficiaries/airtime-and-data-beneficiary/$id";
  static const String createWithdrawalBeneficiary =
      "beneficiaries/create-withdrawal-beneficiary";
  static String getWithdrawalBeneficiary(String id) =>
      "beneficiaries/beneficiaries/withdrawal/$id";
  static String deleteWithdrawalBeneficiary(String id) =>
      "beneficiaries/withdrawal-beneficiary/$id";

  // static const String signUpRoute = "auth/sign-up";
  static const String addMxeTag = "users/add-mxe-tag/add-user-mxe-tag";
  static const String getNotifications = "/notification";
  static String getNotificationById(String id) => "notification/$id";
  static const String getInflowAndOutFlow =
      "dashboardandinsights/get-user-inflow-and-outflow";
  static const String getUserStatisticsAndInsights =
      "dashboardandinsights/get-user-statistisc-insights";
  static String transactionHistory(String id) =>
      "/transaction/user/transaction-history/$id";
  static String getUserTransactions(String id) => "transaction/export-soa/$id";
  static String getTransactionReceipt(String id) =>
      "transaction/download-receipt/$id";
  static String getTransactionSoa(String id) => "transaction/download-soa/$id";

  // mxe request
  static const String searchUserName =
      "/requestsfund/search-for-user-tag/search";
  // static const String searchUserName =
  //     "requestsfund/search-for-user-tag/search";
  static const String requestFunds = "/requestsfund";
  static String requestFundById(String id) => "/requestsfund/$id";
  static const String postFundRequest = "/requestsfund/respond";

  static const String uploadFiles = "upload-files/";
  //  VIRTUAL CARD ENDPOINT
  static String createCard(String userId) => "/virtualcard/issue/$userId";
  static String getCardDetails(String cardId, bool includeTransactions) =>
      "/virtualcard/details/$cardId/$includeTransactions";
  static String getCard(String id) => "virtual-card/$id";
  static const String freezeCard =
      "/virtualcard/deactivate/activate/activate-deactivate";
  static const String topUpCard = "/virtualcard/card/topup";
  static const String withdrawFromCard = "/virtualcard/card/withdrawal";
  static const String cardTranscationHistory =
      "/virtualcard/get-card/transactions";
  static String terminateCard(String cardId) =>
      "/virtualcard/terminate/$cardId";

  ///Bills Route
  static const String getAllAirtimeProviders = "/bill/airtime-providers";
  static String getDataPlans(String providerId) =>
      "/bill/data-purchase/find-plans/$providerId";
  static const String purchaseAirtime = "/bill/airtime-purchase";
  static const String dataPurchase = "bill/data-purchase";

  static const String cablePurchase = "bill/cable-purchase";
  static const String getCableProviders = "/bill/cable-providers";
  static String getCablePlans(String merchantPublicId) =>
      "/bill/merchants/find-plans/$merchantPublicId";

  static const String getElectricityProviders = "/bill/electricity-providers";
  static const String verifyElectricityMeter =
      "/bill/electricity-unit-purchase/verify";
  static String getElectricityPlans(String merchantPublicId) =>
      "/bill/merchants/find-plans/$merchantPublicId";
  static const String electricityPurchase = "/bill/electricity-unit-purchase";

  static const String getInternetProviders =
      "bill/get-all-providers/internet-providers";
  static String findDataPlansByProvider(String provider) =>
      "bill/data-purchase/find-plans/$provider";

  static String verifyCableId(String provider, String deviceId) =>
      "bill/verify-cable-id/$provider/$deviceId";

  /// Bank route

  ///Withdrawals and Transfers
  static const String getBanks = "/wallet/list-of-banks";
  static const String resolveAccount =
      "/wallet/verify-account/verify-user-bank";
  static const String withdrawal = "withdrawal/";
  static const String withdrawalFee = "/withdrawal/get-withdrawal-fee";
  // static const String withdrawal = "withdrawal/make-withdrawal-with-safeheven";
  static const String withdrawWithMxeTag = "/withdrawal/mxe-tag/send-funds";
  // static const String withdrawWithMxeTag =
  //     "withdrawal/make-withdrawal-with-mxe-tag";

  // crypto endpoint
  static const String getMarketPrice =
      "/crypto/all/prices/get-all-markets/prices/markets";
  static const topMovers =
      "/crypto/top-movers/prices/get-all-markets/prices/markets";
  static String getUserWallet(String userId) => '/crypto/$userId/wallets';
  static String allTranscation(String userId) =>
      '/crypto/users/$userId/transactions';
  static String cryptoGraphs(String market) =>
      '/crypto/crypto-graphs/markets/$market';
  static String getTicker(String currency) => '/crypto/tickers/$currency';
  static String coinSymbol(String symbol) => '/crypto/details/$symbol';
  static const String swapCrypto = '/crypto/swap-crypto/user-swap-crypto';
  static String transactionStatus(String userId) =>
      '/crypto/users/$userId/transactions';
  static String getWatchlist = '/crypto/watchlist/all';
  static String addToWatchlist = '/crypto/crypto-watchlist/watchlist/add';
  static String removeFromWatchlist = '/crypto/watchlist/remove';
  static String getCryptoNotification = '/notification/by-user-and-type';

  // Schedule payment
  static const String schedulePayment = "/scheduled-payment";
  static String getScheduledPayment(String userId) =>
      "/scheduled-payment/$userId";
  static String deleteSchedulePayment(String id) =>
      "/scheduled-payment/$id/stop";
  static String getIndividualSchedulePaymentById(String scheduleId) =>
      "/scheduled-payment/by-id/$scheduleId";
  static String scheduleReminder(String scheduleId) =>
      "/scheduled-payment/$scheduleId/reminder-settings";
}
