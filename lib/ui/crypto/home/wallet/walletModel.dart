class Wallet {
  final String id;
  final String name;
  final String currency;
  final double balance;
  final bool isCrypto;
  final String? imageUrl;

  Wallet({
    required this.id,
    required this.name,
    required this.currency,
    required this.balance,
    required this.isCrypto,
     required this.imageUrl, required image,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unnamed',
      currency: json['currency']?.toUpperCase() ?? 'N/A',
      balance: double.tryParse(json['balance']?.toString() ?? '0') ?? 0.0,
      isCrypto: json['is_crypto'] ?? true,
      imageUrl: json['image'], image: null,
    );
  }
}