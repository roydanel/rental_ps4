import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(AppConstants.keyToken);
          
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Log or inspect responses if needed in debug
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          // Handle global HTTP errors
          if (e.response?.statusCode == 401) {
            // Token expired or invalid, clear cache
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove(AppConstants.keyToken);
            await prefs.remove(AppConstants.keyUserRole);
            await prefs.remove(AppConstants.keyUserData);
          }
          return handler.next(e);
        },
      ),
    );
  }
}
