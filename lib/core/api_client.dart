import 'package:dio/dio.dart';
import 'constants.dart';
import 'storage_service.dart';

/// استثناء موحّد لكل أخطاء الـ API
/// بيقرأ حقل "error" يلي الباك إند برجعه بكل رسائل الخطأ
/// مثال من authController: res.status(401).json({ error: 'البريد الإلكتروني أو كلمة المرور غير صحيحة' })
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// طبقة واحدة فوق Dio، كل الـ services التانية بتمرّ منها
/// - بترفق التوكن تلقائيًا بكل طلب (لو موجود)
/// - بتحوّل أي خطأ لـ ApiException برسالة عربية واضحة (نفس رسائل الباك إند)
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, {Object? data}) =>
      _request(() => _dio.post(path, data: data));

  Future<Map<String, dynamic>> patch(String path, {Object? data}) =>
      _request(() => _dio.patch(path, data: data));

  Future<Map<String, dynamic>> delete(String path) =>
      _request(() => _dio.delete(path));

  Future<Map<String, dynamic>> _request(
    Future<Response> Function() call,
  ) async {
    try {
      final response = await call();
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      return {'data': data};
    } on DioException catch (e) {
      throw ApiException(_extractMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      throw ApiException('حدث خطأ غير متوقع: $e');
    }
  }

  String _extractMessage(DioException e) {
    // الباك إند دايمًا برجّع { "error": "..." } برسايل عربية واضحة، منعرضها كما هي
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'تعذّر الاتصال بالسيرفر، تأكد من الاتصال وحاول مجددًا';
      case DioExceptionType.connectionError:
        return 'ما في اتصال بالسيرفر، تأكد إن الباك إند شغّال وعنوانه صحيح';
      default:
        return 'حدث خطأ غير متوقع، حاول لاحقًا';
    }
  }
}
