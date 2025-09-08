class CreateCardReq {
  String? userId;
  String? nameOnCard;
  String? cardColor;
  String? design;

  CreateCardReq({
    this.userId,
    this.nameOnCard,
    this.cardColor,
    this.design,
  });

  factory CreateCardReq.fromJson(Map<String, dynamic> json) {
    return CreateCardReq(
      userId: json['userId'],
      nameOnCard: json['NameOnCard'],
      cardColor: json['CardColor'],
      design: json['Design'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cardName': nameOnCard,
      'cardColor': _getColorName(cardColor),
    };
  }

  String _getColorName(String? colorValue) {
    if (colorValue == null) return 'Black';

    final colorInt = int.tryParse(colorValue) ?? 0;
    switch (colorInt) {
      case 0xff0D0D0D:
        return 'Black';
      case 0xff7257FF:
        return 'Purple';
      case 0xffF82B60:
        return 'Pink';
      case 0xffFF08C2:
        return 'Magenta';
      case 0xff7752C4:
        return 'Violet';
      case 0xff0680EE:
        return 'Blue';
      case 0xffE6BF00:
        return 'Yellow';
      case 0xff2C4866:
        return 'Navy';
      case 0xff30B651:
        return 'Green';
      default:
        return 'Black';
    }
  }

  CreateCardReq copyWith({
    String? userId,
    String? nameOnCard,
    String? cardColor,
    String? design,
  }) {
    return CreateCardReq(
      userId: userId ?? this.userId,
      nameOnCard: nameOnCard ?? this.nameOnCard,
      cardColor: cardColor ?? this.cardColor,
      design: design ?? this.design,
    );
  }

  @override
  String toString() {
    return 'CreditCard{userId: $userId, nameOnCard: $nameOnCard, cardColor: $cardColor, design: $design}';
  }
}
