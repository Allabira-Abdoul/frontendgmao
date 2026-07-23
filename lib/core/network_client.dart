import 'dart:convert';
import 'package:http/http.dart' as http;
import 'services/secure_storage_service.dart';

class _AuthInterceptorClient extends http.BaseClient {
  final String baseUrl;
  final http.Client _inner = http.Client();
  final SecureStorageService secureStorage;
  final void Function()? onLogout;

  _AuthInterceptorClient({
    required this.baseUrl,
    required this.secureStorage,
    this.onLogout,
  });

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await secureStorage.getAccessToken();
    
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    if (request is http.Request && request.method != 'GET') {
      final hasContentType = request.headers.keys.any((k) => k.toLowerCase() == 'content-type');
      if (!hasContentType) {
        request.headers['Content-Type'] = 'application/json';
      }
    }

    var response = await _inner.send(request);

    if (response.statusCode == 401) {
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final success = await _attemptTokenRefresh(refreshToken);
        if (success) {
          final newToken = await secureStorage.getAccessToken();
          if (request is http.MultipartRequest) {
            // Cannot clone a finalized MultipartRequest.
            // Return the 401 response. The UI will catch it and the user can simply retry the action manually.
            return response;
          }
          final retryRequest = _cloneRequest(request, newToken);
          response = await _inner.send(retryRequest);
        } else {
          onLogout?.call();
        }
      } else {
        onLogout?.call();
      }
    }

    return response;
  }

  Future<bool> _attemptTokenRefresh(String refreshToken) async {
    try {
      final response = await _inner.post(
        Uri.parse('$baseUrl/auth/sessions/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newAccess = data['access_token'];
        final newRefresh = data['refresh_token'];
        if (newAccess != null && newRefresh != null) {
          await secureStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  http.BaseRequest _cloneRequest(http.BaseRequest request, String? newToken) {
    if (request is http.Request) {
      final cloned = http.Request(request.method, request.url)
        ..encoding = request.encoding
        ..bodyBytes = request.bodyBytes;
      cloned.headers.addAll(request.headers);
      if (newToken != null) {
        cloned.headers['Authorization'] = 'Bearer $newToken';
      }
      return cloned;
    } else if (request is http.MultipartRequest) {
      final cloned = http.MultipartRequest(request.method, request.url)
        ..fields.addAll(request.fields)
        ..files.addAll(request.files);
      cloned.headers.addAll(request.headers);
      if (newToken != null) {
        cloned.headers['Authorization'] = 'Bearer $newToken';
      }
      return cloned;
    }
    return request;
  }
}

class NetworkClient {
  final String baseUrl;
  final _AuthInterceptorClient _client;

  NetworkClient({
    required this.baseUrl,
    required SecureStorageService secureStorage,
    void Function()? onLogout,
  }) : _client = _AuthInterceptorClient(
         baseUrl: baseUrl,
         secureStorage: secureStorage,
         onLogout: onLogout,
       );

  Future<http.Response> post(String path, {Map<String, dynamic>? data}) async {
    final url = Uri.parse('$baseUrl$path');
    return await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: data != null ? json.encode(data) : null,
    );
  }

  Future<http.Response> get(String path) async {
    final url = Uri.parse('$baseUrl$path');
    return await _client.get(url);
  }

  Future<http.Response> put(String path, {Map<String, dynamic>? data}) async {
    final url = Uri.parse('$baseUrl$path');
    return await _client.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: data != null ? json.encode(data) : null,
    );
  }

  Future<http.Response> delete(String path) async {
    final url = Uri.parse('$baseUrl$path');
    return await _client.delete(url);
  }

  Future<http.StreamedResponse> sendMultipart(http.MultipartRequest request) async {
    request.url.replace(scheme: Uri.parse(baseUrl).scheme, host: Uri.parse(baseUrl).host, port: Uri.parse(baseUrl).port);
    final url = Uri.parse('$baseUrl${request.url.path}');
    final newRequest = http.MultipartRequest(request.method, url)
      ..fields.addAll(request.fields)
      ..files.addAll(request.files);
    return await _client.send(newRequest);
  }
}
