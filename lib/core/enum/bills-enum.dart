import 'dart:ui';

import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:flutter_svg/svg.dart';

enum BillsEnum {
  airtime(
    title: "Airtime",
    image: "airtime",
    sub: "1.5% cash back",
    code: 'airtime',
    identifier: "AIRTIME",
  ),
  data(
    title: "Data",
    image: "data",
    sub: "0.75% cash back",
    code: 'data',
    identifier: "DATA",
  ),
  electricity(
    title: "Electricity",
    sub: "1.5% cash back",
    image: 'electricity',
    code: 'electricity',
    identifier: "UTILITY",
  ),
  cable(
    title: "Cable/TV",
    image: 'cable',
    sub: "1.5% cash back",
    code: 'cable',
    identifier: "CABLETV",
  );
  // games(
  //   title: "Games",
  //   image: 'games',
  //   sub: '1.5% cash back',
  //   code: 'betting',
  //   identifier: "GAMES", // or whatever it may be in future
  // );

  final String? title;
  final String? sub;
  final String? image;
  final String? code;
  final String identifier;

  const BillsEnum({
    this.title,
    this.image,
    this.sub,
    this.code,
    required this.identifier,
  });
}

enum NetworkProviderEnum {
  none(),
  mtn(title: "Mtn", image: "mtn", color: Color(0xffF8C000)),
  airtel(title: "Airtel", image: "airtel", color: Color(0xffE20010)),
  glo(title: "Glo", image: 'glo', color: Color(0xff50B651)),
  etisalat(title: "Etisalat", image: 'etisalat', color: Color(0xff006E53));

  final String? title;
  final String? image;
  final Color? color;

  const NetworkProviderEnum({this.title, this.image, this.color});
}

class NetworkProvider {
  final String name;
  final String code;
  final String displayName;
  final String? image;

  NetworkProvider({
    required this.name,
    required this.code,
    required this.displayName,
    required this.image,
  });

  factory NetworkProvider.fromJson(Map<String, dynamic> json) {
    return NetworkProvider(
      name: json['name'],
      code: json['code'],
      displayName: json['displayName'],
      image: json['image'],
    );
  }
}

class NetworkMeta {
  final String key;
  final String image;
  final Color color;

  const NetworkMeta(
      {required this.key, required this.image, required this.color});
}

const List<NetworkMeta> networkMetas = [
  NetworkMeta(key: "GLO", image: "glo", color: Color(0xff50B651)),
  NetworkMeta(key: "MTN", image: "mtn", color: Color(0xffF8C000)),
  NetworkMeta(key: "AIRTEL", image: "airtel", color: Color(0xffE20010)),
  NetworkMeta(key: "9MOBILE", image: "etisalat", color: Color(0xff006E53)),
  // Add this line to handle "DATA" providers
  NetworkMeta(
      key: "DATA",
      image: "data",
      color: Color(0xff2196F3)), // Blue color for generic data
];

// const List<NetworkMeta> networkMetas = [
//   NetworkMeta(key: "MTN", image: "mtn", color: Color(0xffF8C000)),
//   NetworkMeta(key: "GLO", image: "glo", color: Color(0xff50B651)),
//   NetworkMeta(key: "AIRTEL", image: "airtel", color: Color(0xffE20010)),
//   NetworkMeta(key: "9MOBILE", image: "etisalat", color: Color(0xff006E53)),
// ];

enum ElectricityProviderEnum {
  ikedc(
    title: "Ikeja Electricity (IKEDC)",
    image: "ikedc",
  ),
  ekedc(
    title: "Eko Electric",
    image: "ekedc",
  ),
  ibedc(
    title: "Ibadan Electricity (IBEDC)",
    image: "ikedc",
  ),
  aedc(
    title: "Abuja Electricity (AEDC)",
    image: "aedc",
  ),
  jedc(
    title: "Jos Electricity (JED)",
    image: "jedc",
  ),
  phedc(
    title: "Port Harcourt Electricity (PHED)",
    image: "phedc",
  ),
  abaelectric(
    title: "Aba Electric",
    image: "abaelectric",
  ),
  bedc(
    title: "Benin Electricity (BEDC)",
    image: "bedc",
  ),
  enugudisco(
    title: "Enugu Disco",
    image: "enugudisco",
  ),
  kadunaelectric(
    title: "Kaduna Electric",
    image: "kadunaelectric",
  ),
  kedco(
    title: "KEDCO",
    image: "kedco",
  ),
  yedc(
    title: "Yola Electricity Distribution Company(YEDC)",
    image: "yedc",
  );

  final String? title;
  final String? image;

  const ElectricityProviderEnum({
    this.title,
    this.image,
  });
}

// enum CableProviderEnum {
//   dstv(title: "DSTV", image: "dstv", color: Color(0xff019ADD)),
//   gotv(title: "GOTV", image: "gotv", color: Color(0xff192939)),
//   startimes(title: "Startimes", image: 'startimes', color: Color(0xffF39205));

//   final String? title;
//   final String? image;
//   final Color? color;

//   const CableProviderEnum({this.title, this.image, this.color});
// }

// Add this to your existing bills-enum.dart file

class CableMeta {
  final String key;
  final String image;
  final Color color;

  const CableMeta(
      {required this.key, required this.image, required this.color});
}

const List<CableMeta> cableMetas = [
  CableMeta(key: "DSTV", image: "dstv", color: Color(0xff019ADD)),
  CableMeta(key: "GOTV", image: "gotv", color: Color(0xff192939)),
  CableMeta(key: "STARTIMES", image: "startimes", color: Color(0xffF39205)),
  CableMeta(
      key: "STARTIME",
      image: "startimes",
      color: Color(0xffF39205)), // Alternative spelling
];

// enum BettingProviderEnum {
//   bet9ja(title: "Bet9ja", image: "bet9ja", color: Color(0xffF7F9FC)),
//   sportybet(title: "SportyBet", image: "sportybet", color: Color(0xffFF5226)),
//   nairabet(title: "Nairabet", image: "nairabet", color: Color(0xffF7F9FC)),
//   betway(title: "Betway", image: 'betway', color: Color(0xff272726));

//   final String? title;
//   final String? image;
//   final Color? color;

//   const BettingProviderEnum({this.title, this.image, this.color});
// }
