
enum CryptoTimeTabsEnum {
  oneMinute(title: "1m", apiParam: "1"),
  fiveMinutes(title: "5m", apiParam: "5"),
  fifteenMinutes(title: "15m", apiParam: "15"),
  thirtyMinutes(title: "30m", apiParam: "30"),
  oneHour(title: "1h", apiParam: "60"),
  twoHours(title: "2h", apiParam: "120"),
  fourHours(title: "4h", apiParam: "240"),
  oneDay(title: "1D", apiParam: "1440"),
  oneWeek(title: "1W", apiParam: "10080");
  
  final String title;
  final String apiParam;
  const CryptoTimeTabsEnum({required this.title, required this.apiParam});
}

