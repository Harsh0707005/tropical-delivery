import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get_connect/http/src/request/request.dart';
import 'package:sixam_mart/api/api_checker.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/common/models/error_response.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ApiClient extends GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;
  static final String noInternetMessage = 'connection_to_api_server_failed'.tr;
  final int timeoutInSeconds = 40;

  String? token;
  late Map<String, String> _mainHeaders;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    token = sharedPreferences.getString(AppConstants.token);
    if (kDebugMode) {
      print('Token: $token');
    }
    AddressModel? addressModel;
    try {
      addressModel = AddressModel.fromJson(jsonDecode(sharedPreferences.getString(AppConstants.userAddress)!));
    }catch(_) {}
    int? moduleID;
    if(GetPlatform.isWeb && sharedPreferences.containsKey(AppConstants.moduleId)) {
      try {
        moduleID = ModuleModel.fromJson(jsonDecode(sharedPreferences.getString(AppConstants.moduleId)!)).id;
      }catch(_) {}
    }
    updateHeader(
      token, addressModel?.zoneIds, addressModel?.areaIds,
      sharedPreferences.getString(AppConstants.languageCode), moduleID, addressModel?.latitude,
        addressModel?.longitude
    );
  }

  // Static method to validate and clear invalid tokens during app initialization
  static void validateAndClearInvalidTokens(SharedPreferences sharedPreferences) {
    String? storedToken = sharedPreferences.getString(AppConstants.token);
    if (storedToken != null && storedToken.isNotEmpty) {
      // Check if token has the basic JWT structure (3 parts separated by dots)
      List<String> parts = storedToken.split('.');
      if (parts.length != 3) {
        if (kDebugMode) {
          print('====> App Init: Clearing invalid token - wrong number of parts: ${parts.length}');
        }
        sharedPreferences.remove(AppConstants.token);
      } else {
        // Check if all parts are not empty
        for (int i = 0; i < parts.length; i++) {
          if (parts[i].isEmpty) {
            if (kDebugMode) {
              print('====> App Init: Clearing invalid token - empty part at index $i');
            }
            sharedPreferences.remove(AppConstants.token);
            break;
          }
        }
      }
    }
  }

  Map<String, String> updateHeader(String? token, List<int>? zoneIDs, List<int>? operationIds, String? languageCode, int? moduleID, String? latitude, String? longitude, {bool setHeader = true}) {
    Map<String, String> header = {};

    if(moduleID != null || sharedPreferences.getString(AppConstants.cacheModuleId) != null) {
      header.addAll({AppConstants.moduleId: '${moduleID ?? ModuleModel.fromJson(jsonDecode(sharedPreferences.getString(AppConstants.cacheModuleId)!)).id}'});
    }
    header.addAll({
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.zoneId: zoneIDs != null ? jsonEncode(zoneIDs) : '',
      ///this will add in ride module
      // AppConstants.operationAreaId: operationIds != null ? jsonEncode(operationIds) : '',
      AppConstants.localizationKey: languageCode ?? AppConstants.languages[0].languageCode!,
      AppConstants.latitude: latitude != null ? jsonEncode(latitude) : '',
      AppConstants.longitude: longitude != null ? jsonEncode(longitude) : '',
    });
    
    // Only add Authorization header if token is not null, not empty, and appears to be a valid JWT
    if (token != null && token.isNotEmpty && _isValidJWTFormat(token)) {
      header.addAll({'Authorization': 'Bearer $token'});
      if (kDebugMode) {
        print('====> Adding Authorization header with token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
      }
    } else {
      if (kDebugMode) {
        print('====> Skipping Authorization header - token is null, empty, or invalid format');
        if (token != null && token.isNotEmpty) {
          print('====> Token format appears invalid: ${token.substring(0, token.length > 50 ? 50 : token.length)}...');
        }
      }
      // Clear invalid token from storage
      if (token != null && token.isNotEmpty && !_isValidJWTFormat(token)) {
        _clearInvalidToken();
      }
    }
    
    if(setHeader) {
      _mainHeaders = header;
    }
    return header;
  }

  // Helper method to validate JWT format (basic check for 3 parts separated by dots)
  bool _isValidJWTFormat(String token) {
    if (token.isEmpty) return false;
    
    // Check if token has the basic JWT structure (3 parts separated by dots)
    List<String> parts = token.split('.');
    if (parts.length != 3) return false;
    
    // Check if all parts are not empty
    for (String part in parts) {
      if (part.isEmpty) return false;
    }
    
    return true;
  }

  // Helper method to clear invalid token from storage
  void _clearInvalidToken() {
    if (kDebugMode) {
      print('====> Clearing invalid token from storage');
    }
    sharedPreferences.remove(AppConstants.token);
    token = null;
  }

  Map<String, String> getHeader() => _mainHeaders;

  Future<Response> getData(String uri, {Map<String, dynamic>? query, Map<String, String>? headers, bool handleError = true}) async {
    try {
      if (kDebugMode) {
        print('====> API Call: $uri');
        print('====> Headers: ${headers ?? _mainHeaders}');
        if (headers != null && headers.containsKey('Authorization')) {
          String authHeader = headers['Authorization']!;
          if (authHeader.startsWith('Bearer ')) {
            String token = authHeader.substring(7);
            print('====> Authorization token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
          }
        } else if (_mainHeaders.containsKey('Authorization')) {
          String authHeader = _mainHeaders['Authorization']!;
          if (authHeader.startsWith('Bearer ')) {
            String token = authHeader.substring(7);
            print('====> Authorization token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
          }
        }
      }
      http.Response response = await http.get(
        Uri.parse(appBaseUrl+uri),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri, handleError);
    } catch (e) {
      if (kDebugMode) {
        print('------------${e.toString()}');
      }
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postData(String uri, dynamic body, {Map<String, String>? headers, int? timeout, bool handleError = true}) async {
    try {
      if(kDebugMode) {
        print('====> API Call: $uri');
        print('====> Headers: ${headers ?? _mainHeaders}');
        print('====> Body: $body');
        if (headers != null && headers.containsKey('Authorization')) {
          String authHeader = headers['Authorization']!;
          if (authHeader.startsWith('Bearer ')) {
            String token = authHeader.substring(7);
            print('====> Authorization token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
          }
        } else if (_mainHeaders.containsKey('Authorization')) {
          String authHeader = _mainHeaders['Authorization']!;
          if (authHeader.startsWith('Bearer ')) {
            String token = authHeader.substring(7);
            print('====> Authorization token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
          }
        }
      }
      http.Response response = await http.post(
        Uri.parse(appBaseUrl+uri),
        body: jsonEncode(body),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeout ?? timeoutInSeconds));
      return handleResponse(response, uri, handleError);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postMultipartData(String uri, Map<String, String> body, List<MultipartBody> multipartBody, {Map<String, String>? headers, bool handleError = true}) async {
    try {
      if(kDebugMode) {
        print('====> API Call: $uri\nHeader: ${headers ?? _mainHeaders}');
        print('====> API Body: $body with ${multipartBody.length} picture');
      }
      http.MultipartRequest request = http.MultipartRequest('POST', Uri.parse(appBaseUrl+uri));
      request.headers.addAll(headers ?? _mainHeaders);
      for(MultipartBody multipart in multipartBody) {
        if(multipart.file != null) {
          Uint8List list = await multipart.file!.readAsBytes();
          request.files.add(http.MultipartFile(
            multipart.key, multipart.file!.readAsBytes().asStream(), list.length,
            filename: '${DateTime.now().toString()}.png',
          ));
        }
      }
      Map<String, String> newBody = {};
      body.forEach((s, i) {
        if(i.isNotEmpty) {
          newBody.addAll({s: i});
        }
      });
      request.fields.addAll(newBody);
      http.Response response = await http.Response.fromStream(await request.send());
      return handleResponse(response, uri, handleError);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> putData(String uri, dynamic body, {Map<String, String>? headers, bool handleError = true}) async {
    try {
      if(kDebugMode) {
        print('====> API Call: $uri\nHeader: ${headers ?? _mainHeaders}');
        print('====> API Body: $body');
      }
      http.Response response = await http.put(
        Uri.parse(appBaseUrl+uri),
        body: jsonEncode(body),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri, handleError);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> deleteData(String uri, {Map<String, String>? headers, bool handleError = true}) async {
    try {
      if(kDebugMode) {
        print('====> API Call: $uri\nHeader: ${headers ?? _mainHeaders}');
      }
      http.Response response = await http.delete(
        Uri.parse(appBaseUrl+uri),
        headers: headers ?? _mainHeaders,
      ).timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri, handleError);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Response handleResponse(http.Response response, String uri, bool handleError) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    }catch(_) {}
    Response response0 = Response(
      body: body ?? response.body, bodyString: response.body.toString(),
      request: Request(headers: response.request!.headers, method: response.request!.method, url: response.request!.url),
      headers: response.headers, statusCode: response.statusCode, statusText: response.reasonPhrase,
    );
    if(response0.statusCode != 200 && response0.body != null && response0.body is !String) {
      if(response0.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
        response0 = Response(statusCode: response0.statusCode, body: response0.body, statusText: errorResponse.errors![0].message);
      }else if(response0.body.toString().startsWith('{message')) {
        response0 = Response(statusCode: response0.statusCode, body: response0.body, statusText: response0.body['message']);
      }
    }else if(response0.statusCode != 200 && response0.body == null) {
      response0 = Response(statusCode: 0, statusText: noInternetMessage);
    }
    if(kDebugMode) {
      print('====> API Response: [${response0.statusCode}] $uri');
      if(!ResponsiveHelper.isWeb() || response.statusCode != 500){
        print('${response0.body}');
      }
    }
    if(handleError) {
      if(response0.statusCode == 200) {
        return response0;
      } else {
        ApiChecker.checkApi(response0);
        return const Response();
      }
    } else {
      return response0;
    }
  }
}

class MultipartBody {
  String key;
  XFile? file;

  MultipartBody(this.key, this.file);
}