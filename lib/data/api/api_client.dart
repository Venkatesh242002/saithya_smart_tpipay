// import 'dart:convert';
// import 'dart:developer';

// import 'package:flutter/foundation.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';

// import '../../services/constants.dart';
// import '../repositories/auth_repo.dart';
// import '../../views/screens/auth_screens/login_screen.dart';

// class ApiClient extends GetConnect implements GetxService {
//   final String appBaseUrl;

//   final SharedPreferences sharedPreferences;

//   String? token;
//   Map<String, String>? _mainHeaders;
//   String? currentLat;
//   String? currentLng;
//   String? currentPincode;

//   void updateLocationHeaders({String? lat, String? lng, String? pincode}) {
//     if (lat != null) currentLat = lat;
//     if (lng != null) currentLng = lng;
//     if (pincode != null) currentPincode = pincode;

//     _mainHeaders ??= {
//       'Accept': 'application/json',
//       'Authorization': 'Bearer $token',
//     };
//     if (currentLat != null && currentLat!.isNotEmpty) {
//       _mainHeaders!['lat'] = currentLat!;
//     }
//     if (currentLng != null && currentLng!.isNotEmpty) {
//       _mainHeaders!['long'] = currentLng!;
//     }
//     if (currentPincode != null && currentPincode!.isNotEmpty) {
//       _mainHeaders!['pincode'] = currentPincode!;
//     }
//   }

//   ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
//     try {
//       String url = appBaseUrl.trim();
//       if (!url.endsWith('/')) {
//         url = '$url/';
//       }
//       baseUrl = url;
//       timeout = const Duration(seconds: 30);
//       token = sharedPreferences.getString(AppConstants.token) ?? '';
//       currentLat = sharedPreferences.getString('user_current_lat');
//       currentLng = sharedPreferences.getString('user_current_lng');
//       currentPincode = sharedPreferences.getString('user_current_pincode');
//       if (kDebugMode) {
//         print('Token: $token');
//         print('BaseUrl: $baseUrl');
//       }
//       _mainHeaders = {
//         'Accept': 'application/json',
//         'Authorization': 'Bearer $token',
//       };
//       if (currentLat != null && currentLat!.isNotEmpty) {
//         _mainHeaders!['lat'] = currentLat!;
//       }
//       if (currentLng != null && currentLng!.isNotEmpty) {
//         _mainHeaders!['long'] = currentLng!;
//       }
//       if (currentPincode != null && currentPincode!.isNotEmpty) {
//         _mainHeaders!['pincode'] = currentPincode!;
//       }
//     } catch (e) {
//       log('******** ${e.toString()} ********+', name: "ERROR AT ApiClient()");
//     }
//   }

//   String _normalizeUri(String uri) {
//     if (uri.startsWith('http://') || uri.startsWith('https://')) {
//       return uri;
//     }
//     String base = baseUrl ?? '';
//     if (base.endsWith('/api/') || base.endsWith('/api')) {
//       if (uri.startsWith('/api/')) {
//         return uri.substring(5);
//       } else if (uri.startsWith('api/')) {
//         return uri.substring(4);
//       }
//     }
//     return uri;
//   }

//   void updateHeader(
//     String? token,
//   ) {
//     this.token = token ?? this.token;
//     _mainHeaders = {
//       'Accept': 'application/json',
//       'Authorization': 'Bearer $token',
//     };
//     if (currentLat != null && currentLat!.isNotEmpty) {
//       _mainHeaders!['lat'] = currentLat!;
//     }
//     if (currentLng != null && currentLng!.isNotEmpty) {
//       _mainHeaders!['long'] = currentLng!;
//     }
//     if (currentPincode != null && currentPincode!.isNotEmpty) {
//       _mainHeaders!['pincode'] = currentPincode!;
//     }
//   }

//   Future<Response> getData(
//     String uri,
//     String name, {
//     Map<String, dynamic>? query,
//     String? contentType,
//     Map<String, String>? headers,
//     Function(dynamic)? decoder,
//   }) async {
//     try {
//       final reqUri = _normalizeUri(uri);
//       if (kDebugMode) {
//         log('====> GetX Call: $reqUri (original: $uri)\nToken: $token');
//       }
//       Response response = await get(
//         reqUri,
//         contentType: contentType,
//         query: query,
//         headers: headers ?? _mainHeaders,
//         decoder: decoder,
//       );
//       log("====> API Header: ${headers ?? _mainHeaders}", name: "apiHeaders");
//       // log('aasdas'+response.bodyString!+'aasdas',name: '$uri');

//       log('====> GetX Response: [${response.statusCode}] $uri', name: name);
//       log('${response.bodyString}', name: name);
//       response = handleResponse(response);
//       if (kDebugMode) {
//         // log('====> GetX Response: [${response.statusCode}] $u ri\n${uri.contains('astros') || uri.contains('shop') || uri.contains('shop') ? response.body[0] : response.body}');
//       }
//       return response;
//     } catch (e) {
//       // log("$e",name: 'ERROR $uri');
//       return Response(statusCode: 1, statusText: e.toString());
//     }
//   }

//   Future<Response> postData(
//     String uri,
//     String name,
//     dynamic body, {
//     Map<String, dynamic>? query,
//     String? contentType,
//     Map<String, String>? headers,
//     Function(dynamic)? decoder,
//     Function(double)? uploadProgress,
//   }) async {
//     try {
//       final reqUri = _normalizeUri(uri);
//       if (kDebugMode) {
//         log('====> GetX Call: $reqUri (original: $uri)\nToken: $token');
//         log('====> GetX Body: ${body is FormData ? body.fields : body}',
//             name: uri);
//       }
//       Response response = await post(
//         reqUri,
//         body,
//         query: query,
//         contentType: contentType,
//         headers: headers ?? _mainHeaders,
//         decoder: decoder,
//         uploadProgress: uploadProgress,
//       );
//       log('====> GetX Response: [${response.statusCode}] $uri\n${response.bodyString}',
//           name: name);
//       response = handleResponse(response, uri);
//       log('====> GetX Response: [${response.statusCode}] $uri');
//       if (kDebugMode) {
//         // print('====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
//       }
//       return response;
//     } catch (e) {
//       log('$e', name: 'ERROR AT POST');
//       return Response(statusCode: 1, statusText: e.toString());
//     }
//   }

//   Future<Response> putData(
//     String uri,
//     String name,
//     dynamic body, {
//     Map<String, dynamic>? query,
//     String? contentType,
//     Map<String, String>? headers,
//     Function(dynamic)? decoder,
//     Function(double)? uploadProgress,
//   }) async {
//     try {
//       final reqUri = _normalizeUri(uri);
//       if (kDebugMode) {
//         print('====> GetX Call: $reqUri (original: $uri)\nToken: $token');
//         print('====> GetX Body: $body');
//       }
//       Response response = await put(
//         reqUri,
//         body,
//         query: query,
//         contentType: contentType,
//         headers: headers ?? _mainHeaders,
//         decoder: decoder,
//         uploadProgress: uploadProgress,
//       );
//       response = handleResponse(response);
//       log('====> GetX Response: [${response.statusCode}] $uri\n${response.bodyString}');
//       if (kDebugMode) {
//         // print('====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
//       }
//       return response;
//     } catch (e) {
//       return Response(statusCode: 1, statusText: e.toString());
//     }
//   }

//   Future<Response> patchData(
//     String uri,
//     String name,
//     dynamic body, {
//     Map<String, dynamic>? query,
//     String? contentType,
//     Map<String, String>? headers,
//     Function(dynamic)? decoder,
//     Function(double)? uploadProgress,
//   }) async {
//     try {
//       final reqUri = _normalizeUri(uri);
//       if (kDebugMode) {
//         print('====> GetX Call: $reqUri (original: $uri)\nToken: $token');
//         print('====> GetX Body: $body');
//       }
//       Response response = await patch(
//         reqUri,
//         body,
//         query: query,
//         contentType: contentType,
//         headers: headers ?? _mainHeaders,
//         decoder: decoder,
//         uploadProgress: uploadProgress,
//       );
//       response = handleResponse(response);
//       log('====> GetX Response: [${response.statusCode}] $uri\n${response.bodyString}');
//       if (kDebugMode) {
//         // print('====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
//       }
//       return response;
//     } catch (e) {
//       return Response(statusCode: 1, statusText: e.toString());
//     }
//   }

//   Future<Response> deleteData(
//     String uri,
//     String name, {
//     Map<String, dynamic>? query,
//     String? contentType,
//     Map<String, String>? headers,
//     Function(dynamic)? decoder,
//   }) async {
//     try {
//       final reqUri = _normalizeUri(uri);
//       if (kDebugMode) {
//         print('====> GetX Call: $reqUri (original: $uri)\nToken: $token');
//       }
//       Response response = await delete(
//         reqUri,
//         headers: headers ?? _mainHeaders,
//         contentType: contentType,
//         query: query,
//         decoder: decoder,
//       );
//       response = handleResponse(response);
//       log('====> GetX Response: [${response.statusCode}] $uri\n${response.bodyString}');
//       if (kDebugMode) {
//         // print('====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
//       }
//       return response;
//     } catch (e) {
//       return Response(statusCode: 1, statusText: e.toString());
//     }
//   }

//   void checkForUnauthorized(Response response, [String? requestUri]) async {
//     if (response.statusCode == 401) {
//       if (requestUri != null &&
//           (requestUri.contains('login') ||
//               requestUri.contains('register') ||
//               requestUri.contains('send-otp') ||
//               requestUri.contains('verify-otp') ||
//               requestUri.contains('password'))) {
//         return;
//       }
//       if (token == null || token!.trim().isEmpty) {
//         return;
//       }
//       try {
//         if (Get.isRegistered<AuthRepo>()) {
//           Get.find<AuthRepo>().clearSharedData();
//         }
//         Get.offAll(() => const LoginScreen());
//         showToast(
//           message:
//               'Session expired or logged in from another device. Please login again.',
//           typeCheck: false,
//         );
//       } catch (e) {
//         log('Error during 401 session expiry handling: $e');
//       }
//     }
//   }

//   Response handleResponse(Response response, [String? uri]) {
//     Response _response = response;

//     // Single active device session enforcement
//     if (_response.statusCode == 401) {
//       checkForUnauthorized(_response, uri);
//     }

//     if (_response.hasError) {
//       String? extractedMsg;
//       if (_response.body != null) {
//         if (_response.body is Map) {
//           final map = _response.body as Map;
//           if (map['message'] != null && map['message'].toString().isNotEmpty) {
//             extractedMsg = map['message'].toString();
//           } else if (map['error'] != null &&
//               map['error'].toString().isNotEmpty) {
//             extractedMsg = map['error'].toString();
//           } else if (map['errors'] != null) {
//             final errs = map['errors'];
//             if (errs is Map && errs.isNotEmpty) {
//               final firstVal = errs.values.first;
//               extractedMsg = firstVal is List && firstVal.isNotEmpty
//                   ? firstVal.first.toString()
//                   : firstVal.toString();
//             } else if (errs is List && errs.isNotEmpty) {
//               extractedMsg = errs.first is Map && errs.first['message'] != null
//                   ? errs.first['message'].toString()
//                   : errs.first.toString();
//             }
//           }
//         } else if (_response.body is String) {
//           try {
//             final decoded = jsonDecode(_response.body as String);
//             if (decoded is Map) {
//               extractedMsg = decoded['message']?.toString() ??
//                   decoded['error']?.toString();
//             }
//           } catch (_) {}
//         }
//       }

//       if (extractedMsg != null && extractedMsg.isNotEmpty) {
//         _response = Response(
//           statusCode: _response.statusCode,
//           body: _response.body,
//           statusText: extractedMsg,
//         );
//       } else if (_response.body == null || _response.statusText == null) {
//         log(_response.statusCode.toString(), name: "STATUS CODE");
//         _response = Response(
//           statusCode: _response.statusCode,
//           body: _response.body,
//           statusText:
//               'Connection to API server failed due to internet connection',
//         );
//       }
//     }
//     return _response;
//   }

//   Future<dynamic> commonApiCall(String urlR, Map<String, dynamic> body) async {
//     String targetUrl = urlR;
//     if (!targetUrl.startsWith('http')) {
//       String base = baseUrl ?? AppConstants.baseUrl;
//       if (!base.endsWith('/')) base = '$base/';
//       targetUrl = base + _normalizeUri(targetUrl);
//     }
//     var postUri = Uri.parse(targetUrl);
//     log(urlR);
//     log(body.toString());
//     late http.Response response;
//     try {
//       response = await http.post(
//         postUri,
//         body: body,
//         headers: _mainHeaders,
//       );
//       log('response.bodyresponse.body');
//       log(response.body);
//       // log(response.body.length.toString());
//       // log(response.body.substring(0,response.body.length));
//       log("/${response.request!.url.path.split('/').last} ============ ${response.statusCode}\n",
//           name: "API SUCCESS PATH CAC");

//       return response;
//     } catch (e) {
//       log("/${postUri.path.split('/').last} ============ " /*+ getResponseStatus(response)*/,
//           name: "API FAILURE PATH CAC");
//       log('+++++++ ${e.toString().replaceAll('\n', ' ')} +++++++\n',
//           name:
//               "API ERROR CAC(/${"${postUri.path.split('/').last} ============ " /*+ getResponseStatus(response)*/})",
//           level: 1);
//       return null;
//     }
//   }

//   Future<dynamic> commonApiCallGet(String url) async {
//     String targetUrl = url;
//     if (!targetUrl.startsWith('http')) {
//       String base = baseUrl ?? AppConstants.baseUrl;
//       if (!base.endsWith('/')) base = '$base/';
//       targetUrl = base + _normalizeUri(targetUrl);
//     }
//     var postUri = Uri.parse(targetUrl);
//     // log(urlR);
//     // log(body.toString());
//     late http.Response response;
//     try {
//       response = await http.get(
//         postUri,
//         headers: _mainHeaders,
//       );
//       log('response.bodyresponse.body');
//       log(response.body);
//       // log(response.body.length.toString());
//       // log(response.body.substring(0,response.body.length));
//       log("/${response.request!.url.path.split('/').last} ============ ${response.statusCode}\n",
//           name: "API SUCCESS PATH CAC");

//       return response;
//     } catch (e) {
//       log("/${postUri.path.split('/').last} ============ " /*+ getResponseStatus(response)*/,
//           name: "API FAILURE PATH CAC");
//       log('+++++++ ${e.toString().replaceAll('\n', ' ')} +++++++\n',
//           name:
//               "API ERROR CAC(/${"${postUri.path.split('/').last} ============ " /*+ getResponseStatus(response)*/})",
//           level: 1);
//       return null;
//     }
//   }
// }

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/constants.dart';
import '../repositories/auth_repo.dart';
import '../../views/screens/auth_screens/login_screen.dart';

class ApiClient extends GetConnect implements GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  String? token;
  Map<String, String>? _mainHeaders;
  String? currentLat;
  String? currentLng;
  String? currentPincode;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    try {
      var configuredBaseUrl = appBaseUrl.trim();
      if (!configuredBaseUrl.endsWith('/')) {
        configuredBaseUrl = '$configuredBaseUrl/';
      }

      baseUrl = configuredBaseUrl;
      timeout = const Duration(seconds: 30);

      token = sharedPreferences.getString(AppConstants.token) ?? '';
      currentLat = sharedPreferences.getString('user_current_lat');
      currentLng = sharedPreferences.getString('user_current_lng');
      currentPincode = sharedPreferences.getString('user_current_pincode');

      _mainHeaders = {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${token ?? ''}',
      };
      _addLocationHeaders();

      if (kDebugMode) {
        log('API Base URL: $baseUrl', name: 'ApiClient');
        // Do not print the Authorization token here.
      }
    } catch (e) {
      log('ApiClient initialization error: $e', name: 'ApiClient');
    }
  }

  // ---------------------------------------------------------------------------
  // URL + HEADER HELPERS
  // ---------------------------------------------------------------------------

  void _addLocationHeaders() {
    _mainHeaders ??= {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };

    if (currentLat != null && currentLat!.isNotEmpty) {
      _mainHeaders!['lat'] = currentLat!;
    }
    if (currentLng != null && currentLng!.isNotEmpty) {
      _mainHeaders!['long'] = currentLng!;
    }
    if (currentPincode != null && currentPincode!.isNotEmpty) {
      _mainHeaders!['pincode'] = currentPincode!;
    }
  }

  void updateLocationHeaders({String? lat, String? lng, String? pincode}) {
    if (lat != null) currentLat = lat;
    if (lng != null) currentLng = lng;
    if (pincode != null) currentPincode = pincode;
    _addLocationHeaders();
  }

  /// Removes a duplicated `api/` segment when baseUrl already ends in `/api/`.
  String _normalizeUri(String uri) {
    final trimmedUri = uri.trim();

    if (trimmedUri.startsWith('http://') || trimmedUri.startsWith('https://')) {
      return trimmedUri;
    }

    final configuredBaseUrl = (baseUrl ?? appBaseUrl).trim();
    final basePath = Uri.tryParse(configuredBaseUrl)?.path ?? '';
    final baseEndsWithApi =
        basePath.replaceAll(RegExp(r'/+$'), '').endsWith('/api');

    if (baseEndsWithApi) {
      if (trimmedUri.startsWith('/api/')) {
        return trimmedUri.substring('/api/'.length);
      }
      if (trimmedUri.startsWith('api/')) {
        return trimmedUri.substring('api/'.length);
      }
    }

    return trimmedUri;
  }

  /// Builds the complete URL for logging and for the direct `http` methods.
  /// It uses the same base URL and URI normalization as the GetConnect calls.
  Uri _buildFullUri(String uri, {Map<String, dynamic>? query}) {
    final normalizedUri = _normalizeUri(uri);
    late Uri fullUri;

    if (normalizedUri.startsWith('http://') ||
        normalizedUri.startsWith('https://')) {
      fullUri = Uri.parse(normalizedUri);
    } else {
      var configuredBaseUrl = (baseUrl ?? appBaseUrl).trim();
      if (!configuredBaseUrl.endsWith('/')) {
        configuredBaseUrl = '$configuredBaseUrl/';
      }

      var relativePath = normalizedUri;
      while (relativePath.startsWith('/')) {
        relativePath = relativePath.substring(1);
      }

      fullUri = Uri.parse(configuredBaseUrl).resolve(relativePath);
    }

    if (query == null || query.isEmpty) return fullUri;

    final queryParameters = <String, String>{
      ...fullUri.queryParameters,
    };

    query.forEach((key, value) {
      if (value != null) {
        queryParameters[key] = value.toString();
      }
    });

    return fullUri.replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
  }

  void _logRequest(
    String method,
    String uri,
    String name, {
    Map<String, dynamic>? query,
    dynamic body,
  }) {
    if (!kDebugMode) return;

    final fullUrl = _buildFullUri(uri, query: query).toString();
    final requestBody = body is FormData ? body.fields : body;

    log('========== API REQUEST ==========', name: name);
    log('Method: $method', name: name);
    log('Full URL: $fullUrl', name: name);
    if (query != null && query.isNotEmpty) {
      log('Query: $query', name: name);
    }
    if (body != null) {
      log('Body: $requestBody', name: name);
    }
    log('=================================', name: name);
  }

  void _logResponse(
    String method,
    String uri,
    String name,
    Response response, {
    Map<String, dynamic>? query,
  }) {
    if (!kDebugMode) return;

    log(
      '========== API RESPONSE ==========\n'
      'Method: $method\n'
      'URL: ${_buildFullUri(uri, query: query).toString()}\n'
      'Status: ${response.statusCode}\n'
      'Body: ${response.bodyString}\n'
      '=================================',
      name: name,
    );
  }

  void updateHeader(String? newToken) {
    token = newToken ?? token ?? '';
    _mainHeaders = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    _addLocationHeaders();
  }

  // ---------------------------------------------------------------------------
  // GET
  // ---------------------------------------------------------------------------

  Future<Response> getData(
    String uri,
    String name, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      final requestUri = _normalizeUri(uri);
      _logRequest('GET', uri, name, query: query);

      var response = await get(
        requestUri,
        contentType: contentType,
        query: query,
        headers: headers ?? _mainHeaders,
        decoder: decoder,
      );

      _logResponse('GET', uri, name, response, query: query);
      response = handleResponse(response, uri);
      return response;
    } catch (e, stackTrace) {
      log('GET request failed: $e', name: name, stackTrace: stackTrace);
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // POST
  // ---------------------------------------------------------------------------

  Future<Response> postData(
    String uri,
    String name,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      final requestUri = _normalizeUri(uri);
      final effectiveHeaders = headers ?? _mainHeaders;

      _logRequest('POST', uri, name, query: query, body: body);
      log('Headers: $effectiveHeaders', name: name);
      log('Authorization: ${effectiveHeaders?['Authorization']}', name: name);

      var response = await post(
        requestUri,
        body,
        query: query,
        contentType: contentType,
        headers: effectiveHeaders,
        decoder: decoder,
        uploadProgress: uploadProgress,
      );

      _logResponse('POST', uri, name, response, query: query);
      response = handleResponse(response, uri);
      return response;
    } catch (e, stackTrace) {
      log('POST request failed: $e', name: name, stackTrace: stackTrace);
      return Response(statusCode: 1, statusText: e.toString());
    }
  }
  // ---------------------------------------------------------------------------
  // PUT
  // ---------------------------------------------------------------------------

  Future<Response> putData(
    String uri,
    String name,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      final requestUri = _normalizeUri(uri);
      _logRequest('PUT', uri, name, query: query, body: body);

      var response = await put(
        requestUri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? _mainHeaders,
        decoder: decoder,
        uploadProgress: uploadProgress,
      );

      _logResponse('PUT', uri, name, response, query: query);
      response = handleResponse(response, uri);
      return response;
    } catch (e, stackTrace) {
      log('PUT request failed: $e', name: name, stackTrace: stackTrace);
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // PATCH
  // ---------------------------------------------------------------------------

  Future<Response> patchData(
    String uri,
    String name,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      final requestUri = _normalizeUri(uri);
      _logRequest('PATCH', uri, name, query: query, body: body);

      var response = await patch(
        requestUri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? _mainHeaders,
        decoder: decoder,
        uploadProgress: uploadProgress,
      );

      _logResponse('PATCH', uri, name, response, query: query);
      response = handleResponse(response, uri);
      return response;
    } catch (e, stackTrace) {
      log('PATCH request failed: $e', name: name, stackTrace: stackTrace);
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  Future<Response> deleteData(
    String uri,
    String name, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      final requestUri = _normalizeUri(uri);
      _logRequest('DELETE', uri, name, query: query);

      var response = await delete(
        requestUri,
        headers: headers ?? _mainHeaders,
        contentType: contentType,
        query: query,
        decoder: decoder,
      );

      _logResponse('DELETE', uri, name, response, query: query);
      response = handleResponse(response, uri);
      return response;
    } catch (e, stackTrace) {
      log('DELETE request failed: $e', name: name, stackTrace: stackTrace);
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // AUTH / RESPONSE HANDLING
  // ---------------------------------------------------------------------------

  void checkForUnauthorized(Response response, [String? requestUri]) async {
    if (response.statusCode != 401) return;

    if (requestUri != null &&
        (requestUri.contains('login') ||
            requestUri.contains('register') ||
            requestUri.contains('send-otp') ||
            requestUri.contains('verify-otp') ||
            requestUri.contains('password'))) {
      return;
    }

    if (token == null || token!.trim().isEmpty) return;

    try {
      if (Get.isRegistered<AuthRepo>()) {
        Get.find<AuthRepo>().clearSharedData();
      }

      Get.offAll(() => const LoginScreen());
      showToast(
        message:
            'Session expired or logged in from another device. Please login again.',
        typeCheck: false,
      );
    } catch (e) {
      log('Error during 401 session expiry handling: $e');
    }
  }

  Response handleResponse(Response response, [String? uri]) {
    var result = response;

    if (result.statusCode == 401) {
      checkForUnauthorized(result, uri);
    }

    if (result.hasError) {
      String? extractedMessage;
      final responseBody = result.body;

      if (responseBody is Map) {
        if (responseBody['message'] != null &&
            responseBody['message'].toString().isNotEmpty) {
          extractedMessage = responseBody['message'].toString();
        } else if (responseBody['error'] != null &&
            responseBody['error'].toString().isNotEmpty) {
          extractedMessage = responseBody['error'].toString();
        } else if (responseBody['errors'] != null) {
          final errors = responseBody['errors'];
          if (errors is Map && errors.isNotEmpty) {
            final firstValue = errors.values.first;
            extractedMessage = firstValue is List && firstValue.isNotEmpty
                ? firstValue.first.toString()
                : firstValue.toString();
          } else if (errors is List && errors.isNotEmpty) {
            final firstError = errors.first;
            if (firstError is Map && firstError['message'] != null) {
              extractedMessage = firstError['message'].toString();
            } else {
              extractedMessage = firstError.toString();
            }
          }
        }
      } else if (responseBody is String) {
        try {
          final decoded = jsonDecode(responseBody);
          if (decoded is Map) {
            extractedMessage =
                decoded['message']?.toString() ?? decoded['error']?.toString();
          }
        } catch (_) {
          // Keep the original GetConnect status text when the body is not JSON.
        }
      }

      if (extractedMessage != null && extractedMessage.isNotEmpty) {
        result = Response(
          statusCode: result.statusCode,
          body: result.body,
          statusText: extractedMessage,
        );
      } else if (result.body == null || result.statusText == null) {
        result = Response(
          statusCode: result.statusCode,
          body: result.body,
          statusText:
              'Connection to API server failed due to internet connection',
        );
      }
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // DIRECT HTTP HELPERS
  // ---------------------------------------------------------------------------

  Future<dynamic> commonApiCall(
    String urlR,
    Map<String, dynamic> body,
  ) async {
    final requestUri = _buildFullUri(urlR);

    try {
      if (kDebugMode) {
        log('========== API REQUEST ==========');
        log('Method: POST');
        log('Full URL: $requestUri');
        log('Body: $body');
        log('=================================');
      }

      final response = await http.post(
        requestUri,
        body: body,
        headers: _mainHeaders,
      );

      if (kDebugMode) {
        log(
          '========== API RESPONSE ==========\n'
          'Method: POST\n'
          'URL: $requestUri\n'
          'Status: ${response.statusCode}\n'
          'Body: ${response.body}\n'
          '=================================',
          name: 'commonApiCall',
        );
      }

      return response;
    } catch (e, stackTrace) {
      log(
        'POST request failed for $requestUri: $e',
        name: 'commonApiCall',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<dynamic> commonApiCallGet(String url) async {
    final requestUri = _buildFullUri(url);

    try {
      if (kDebugMode) {
        log('========== API REQUEST ==========');
        log('Method: GET');
        log('Full URL: $requestUri');
        log('=================================');
      }

      final response = await http.get(
        requestUri,
        headers: _mainHeaders,
      );

      if (kDebugMode) {
        log(
          '========== API RESPONSE ==========\n'
          'Method: GET\n'
          'URL: $requestUri\n'
          'Status: ${response.statusCode}\n'
          'Body: ${response.body}\n'
          '=================================',
          name: 'commonApiCallGet',
        );
      }

      return response;
    } catch (e, stackTrace) {
      log(
        'GET request failed for $requestUri: $e',
        name: 'commonApiCallGet',
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
