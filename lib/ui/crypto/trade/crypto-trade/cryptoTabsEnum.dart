enum CryptoTabsEnum {
  all(
    code: 0,
    title: "All",
  ),
  watchlist(
    code: 1,
    title: "Watchlist",
    icon: "fav-outline-",
  ),
  topMovers(
    code: 2,
    title: "Top Movers",
  );

  final String? title;
  final num? code;
  final String? icon;
  const CryptoTabsEnum({this.title, this.code, this.icon});
}