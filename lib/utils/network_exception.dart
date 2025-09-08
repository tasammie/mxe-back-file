// import 'dart:convert';
// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:freezed_annotation/freezed_annotation.dart';

// part 'network_exception.freezed.dart';

// @freezed
// abstract class NetworkExceptions with _$NetworkExceptions {
//   const factory NetworkExceptions.requestCancelled() = RequestCancelled;

//   const factory NetworkExceptions.unauthorisedRequest() = UnauthorisedRequest;

//   const factory NetworkExceptions.badRequest() = BadRequest;

//   const factory NetworkExceptions.notFound(String reason) = NotFound;

//   const factory NetworkExceptions.methodNotAllowed() = MethodNotAllowed;

//   const factory NetworkExceptions.notAcceptable() = NotAcceptable;

//   const factory NetworkExceptions.requestTimeout() = RequestTimeout;

//   const factory NetworkExceptions.sendTimeout() = SendTimeout;

//   const factory NetworkExceptions.conflict() = Conflict;

//   const factory NetworkExceptions.internalServerError() = InternalServerError;

//   const factory NetworkExceptions.notImplemented() = NotImplemented;

//   const factory NetworkExceptions.serviceUnavailable() = ServiceUnavailable;

//   const factory NetworkExceptions.noInternetConnection() = NoInternetConnection;

//   const factory NetworkExceptions.formatException() = FormatException;

//   const factory NetworkExceptions.unableToProcess() = UnableToProcess;

//   const factory NetworkExceptions.defaultError(String error) = DefaultError;

//   const factory NetworkExceptions.unexpectedError() = UnexpectedError;

//   static NetworkExceptions getDioException(error) {
//     if (error is Exception) {
//       try {
//         NetworkExceptions networkExceptions;
//         if (error is DioError) {
//           switch (error.type) {
//             case DioErrorType.cancel:
//               networkExceptions = const NetworkExceptions.requestCancelled();
//               break;
//             case DioErrorType.connectTimeout:
//               networkExceptions = const NetworkExceptions.requestTimeout();
//               break;
//             case DioErrorType.other:
//               networkExceptions =
//                   const NetworkExceptions.noInternetConnection();
//               break;
//             case DioErrorType.receiveTimeout:
//               networkExceptions = const NetworkExceptions.sendTimeout();
//               break;
//             case DioErrorType.response:
//               switch (error.response?.statusCode) {
//                 case 400:
//                   networkExceptions =
//                       const NetworkExceptions.unauthorisedRequest();
//                   break;
//                 case 401:
//                   networkExceptions =
//                       const NetworkExceptions.unauthorisedRequest();
//                   break;
//                 case 403:
//                   networkExceptions =
//                       const NetworkExceptions.unauthorisedRequest();
//                   break;
//                 case 404:
//                   networkExceptions =
//                       const NetworkExceptions.notFound("Not found");
//                   break;
//                 case 409:
//                   networkExceptions = const NetworkExceptions.conflict();
//                   break;
//                 case 408:
//                   networkExceptions = const NetworkExceptions.requestTimeout();
//                   break;
//                 case 500:
//                   networkExceptions =
//                       const NetworkExceptions.internalServerError();
//                   break;
//                 case 503:
//                   networkExceptions =
//                       const NetworkExceptions.serviceUnavailable();
//                   break;
//                 default:
//                   var responseCode = error.response?.statusCode;
//                   networkExceptions = NetworkExceptions.defaultError(
//                     "Received invalid status code: $responseCode",
//                   );
//               }
//               break;
//             case DioErrorType.sendTimeout:
//               networkExceptions = const NetworkExceptions.sendTimeout();
//               break;
//           }
//         } else if (error is SocketException) {
//           networkExceptions = const NetworkExceptions.noInternetConnection();
//         } else {
//           networkExceptions = const NetworkExceptions.unexpectedError();
//         }
//         return networkExceptions;
//       } on FormatException catch (e) {
//         // Helper.printError(e.toString());
//         return const NetworkExceptions.formatException();
//       } catch (_) {
//         return const NetworkExceptions.unexpectedError();
//       }
//     } else {
//       if (error.toString().contains("is not a subtype of")) {
//         return const NetworkExceptions.unableToProcess();
//       } else {
//         return const NetworkExceptions.unexpectedError();
//       }
//     }
//   }

//   static String getErrorMessage(NetworkExceptions networkExceptions) {
//     var errorMessage = "";
//     networkExceptions.when(notImplemented: () {
//       errorMessage = "Not Implemented";
//     }, requestCancelled: () {
//       errorMessage = "Request Cancelled";
//     }, internalServerError: () {
//       errorMessage = "Internal Server Error";
//     }, notFound: (String reason) {
//       errorMessage = reason;
//     }, serviceUnavailable: () {
//       errorMessage = "Service unavailable";
//     }, methodNotAllowed: () {
//       errorMessage = "Method Allowed";
//     }, badRequest: () {
//       errorMessage = "Bad request";
//     }, unauthorisedRequest: () {
//       errorMessage = "Unauthorised request";
//     }, unexpectedError: () {
//       errorMessage = "Unexpected error occurred";
//     }, requestTimeout: () {
//       errorMessage = "Connection request timeout";
//     }, noInternetConnection: () {
//       errorMessage = "No Internet Connection";
//     }, conflict: () {
//       errorMessage = "Error due to a conflict";
//     }, sendTimeout: () {
//       errorMessage = "Send timeout in connection with API server";
//     }, unableToProcess: () {
//       errorMessage = "Unable to process the data";
//     }, defaultError: (String error) {
//       errorMessage = error;
//     }, formatException: () {
//       errorMessage = "Unexpected error occurred";
//     }, notAcceptable: () {
//       errorMessage = "Not acceptable";
//     });
//     return errorMessage;
//   }
// }

// class NetworkException implements Exception {}

// String getErrorFromDio(DioError error) {
//   return jsonEncode({
//     "message": NetworkExceptions.getErrorMessage(
//         NetworkExceptions.getDioException(error))
//   });
// }

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'network_exception.freezed.dart';

@freezed
abstract class NetworkExceptions with _$NetworkExceptions {
  const factory NetworkExceptions.requestCancelled() = RequestCancelled;

  const factory NetworkExceptions.unauthorisedRequest() = UnauthorisedRequest;

  const factory NetworkExceptions.badRequest() = BadRequest;

  const factory NetworkExceptions.notFound(String reason) = NotFound;

  const factory NetworkExceptions.methodNotAllowed() = MethodNotAllowed;

  const factory NetworkExceptions.notAcceptable() = NotAcceptable;

  const factory NetworkExceptions.requestTimeout() = RequestTimeout;

  const factory NetworkExceptions.sendTimeout() = SendTimeout;

  const factory NetworkExceptions.conflict() = Conflict;

  const factory NetworkExceptions.internalServerError() = InternalServerError;

  const factory NetworkExceptions.notImplemented() = NotImplemented;

  const factory NetworkExceptions.serviceUnavailable() = ServiceUnavailable;

  const factory NetworkExceptions.noInternetConnection() = NoInternetConnection;

  const factory NetworkExceptions.formatException() = FormatException;

  const factory NetworkExceptions.unableToProcess() = UnableToProcess;

  const factory NetworkExceptions.defaultError(String error) = DefaultError;

  const factory NetworkExceptions.unexpectedError() = UnexpectedError;

  static NetworkExceptions getDioException(error) {
    if (error is Exception) {
      try {
        NetworkExceptions networkExceptions = const NetworkExceptions.unexpectedError();
        
        // ✅ Universal handler - works with any Dio version
        if (error is DioException || error is DioError) {
          final errorType = error.type;
          final statusCode = error.response?.statusCode;
          
          // Handle by string comparison to avoid enum constant issues
          switch (errorType.toString()) {
            case 'DioExceptionType.cancel':
            case 'DioErrorType.cancel':
              networkExceptions = const NetworkExceptions.requestCancelled();
              break;
              
            case 'DioExceptionType.connectionTimeout':
            case 'DioErrorType.connectionTimeout':
            case 'DioErrorType.connectTimeout': // Legacy name
              networkExceptions = const NetworkExceptions.requestTimeout();
              break;
              
            case 'DioExceptionType.sendTimeout':
            case 'DioErrorType.sendTimeout':
              networkExceptions = const NetworkExceptions.sendTimeout();
              break;
              
            case 'DioExceptionType.receiveTimeout':
            case 'DioErrorType.receiveTimeout':
              networkExceptions = const NetworkExceptions.requestTimeout();
              break;
              
            case 'DioExceptionType.badResponse':
            case 'DioErrorType.badResponse':
            case 'DioErrorType.response': // Legacy name
              networkExceptions = _handleHttpStatusCode(statusCode);
              break;
              
            case 'DioExceptionType.connectionError':
            case 'DioErrorType.connectionError':
            case 'DioErrorType.other': // Legacy name
              networkExceptions = const NetworkExceptions.noInternetConnection();
              break;
              
            case 'DioExceptionType.badCertificate':
            case 'DioErrorType.badCertificate':
              networkExceptions = const NetworkExceptions.defaultError(
                "Bad certificate - SSL/TLS error"
              );
              break;
              
            case 'DioExceptionType.unknown':
            case 'DioErrorType.unknown':
            default:
              // If it's a response error but we couldn't match the type
              if (statusCode != null) {
                networkExceptions = _handleHttpStatusCode(statusCode);
              } else {
                networkExceptions = const NetworkExceptions.unexpectedError();
              }
              break;
          }
        } 
        else if (error is SocketException) {
          networkExceptions = const NetworkExceptions.noInternetConnection();
        } else {
          networkExceptions = const NetworkExceptions.unexpectedError();
        }
        return networkExceptions;
      } on FormatException catch (e) {
        return const NetworkExceptions.formatException();
      } catch (_) {
        return const NetworkExceptions.unexpectedError();
      }
    } else {
      if (error.toString().contains("is not a subtype of")) {
        return const NetworkExceptions.unableToProcess();
      } else {
        return const NetworkExceptions.unexpectedError();
      }
    }
  }

  // ✅ Extracted HTTP status code handling for reusability
  static NetworkExceptions _handleHttpStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return const NetworkExceptions.badRequest();
      case 401:
        return const NetworkExceptions.unauthorisedRequest();
      case 403:
        return const NetworkExceptions.unauthorisedRequest();
      case 404:
        return const NetworkExceptions.notFound("Not found");
      case 405:
        return const NetworkExceptions.methodNotAllowed();
      case 406:
        return const NetworkExceptions.notAcceptable();
      case 408:
        return const NetworkExceptions.requestTimeout();
      case 409:
        return const NetworkExceptions.conflict();
      case 422:
        return const NetworkExceptions.unableToProcess();
      case 500:
        return const NetworkExceptions.internalServerError();
      case 501:
        return const NetworkExceptions.notImplemented();
      case 503:
        return const NetworkExceptions.serviceUnavailable();
      default:
        return NetworkExceptions.defaultError(
          "Received invalid status code: $statusCode",
        );
    }
  }

  static String getErrorMessage(NetworkExceptions networkExceptions) {
    var errorMessage = "";
    networkExceptions.when(
      notImplemented: () {
        errorMessage = "Not Implemented";
      }, 
      requestCancelled: () {
        errorMessage = "Request Cancelled";
      }, 
      internalServerError: () {
        errorMessage = "Internal Server Error";
      }, 
      notFound: (String reason) {
        errorMessage = reason;
      }, 
      serviceUnavailable: () {
        errorMessage = "Service unavailable";
      }, 
      methodNotAllowed: () {
        errorMessage = "Method Not Allowed";
      }, 
      badRequest: () {
        errorMessage = "Bad request";
      }, 
      unauthorisedRequest: () {
        errorMessage = "Unauthorised request";
      }, 
      unexpectedError: () {
        errorMessage = "Unexpected error occurred";
      }, 
      requestTimeout: () {
        errorMessage = "Connection request timeout";
      }, 
      noInternetConnection: () {
        errorMessage = "No Internet Connection";
      }, 
      conflict: () {
        errorMessage = "Error due to a conflict";
      }, 
      sendTimeout: () {
        errorMessage = "Send timeout in connection with API server";
      }, 
      unableToProcess: () {
        errorMessage = "Unable to process the data";
      }, 
      defaultError: (String error) {
        errorMessage = error;
      }, 
      formatException: () {
        errorMessage = "Unexpected error occurred";
      }, 
      notAcceptable: () {
        errorMessage = "Not acceptable";
      }
    );
    return errorMessage;
  }
}

class NetworkException implements Exception {}

// ✅ Updated: Handle both DioError and DioException
String getErrorFromDio(dynamic error) {
  return jsonEncode({
    "message": NetworkExceptions.getErrorMessage(
        NetworkExceptions.getDioException(error))
  });
}