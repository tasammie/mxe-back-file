import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/model/res_model.dart';

class ResModelParser {
  final dynamic responseData;
  
  ResModelParser(this.responseData);
  
  Future<ResModel> parseInBackground() async {
    // Use compute for better performance in Flutter
    return await compute(_parseResModel, responseData);
  }
}

ResModel _parseResModel(dynamic responseData) {
  try {
    // debugPrint('_parseResModel input type: ${responseData.runtimeType}');
    // debugPrint('_parseResModel input: $responseData');
    
    Map<String, dynamic> jsonData;
    
    // Handle different types of input
    if (responseData is Map<String, dynamic>) {
      jsonData = responseData;
    } else if (responseData is String) {
      jsonData = jsonDecode(responseData);
    } else {
      throw Exception('Unexpected responseData type: ${responseData.runtimeType}');
    }
    
    // debugPrint('Parsed JSON data: $jsonData');
    
    // Create ResModel from parsed JSON
    final resModel = ResModel.fromJson(jsonData);
    debugPrint('Created ResModel: $resModel');
    
    return resModel;
  } catch (e) {
    debugPrint('Error in _parseResModel: $e');
    debugPrint('Input data: $responseData');
    
    return ResModel(
      success: false,
      message: "Parse error: $e",
      statusCode: 500,
    );
  }
}


// class ResModelParser {
//   ResModelParser(this.encodedJson);
//   final String encodedJson;

//   Future<ResModel> parseInBackground() async {
//     final p = ReceivePort();
//     await Isolate.spawn(_decodeAndParseJson, p.sendPort);
//     return await p.first;
//   }

//   Future<void> _decodeAndParseJson(SendPort p) async {
//     final jsonData = jsonDecode(encodedJson);
//     final result = ResModel.fromJson(jsonData);
//     Isolate.exit(p, result);
//   }
// }

class BankResModelParser {
  BankResModelParser(this.encodedJson);
  final String encodedJson;

  Future<BankResModel> parseInBackground() async {
    final p = ReceivePort();
    await Isolate.spawn(_decodeAndParseJson, p.sendPort);
    return await p.first;
  }

  Future<void> _decodeAndParseJson(SendPort p) async {
    final jsonData = jsonDecode(encodedJson);
    final result = BankResModel.fromJson(jsonData);
    Isolate.exit(p, result);
  }
}
