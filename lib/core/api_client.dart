import 'package:dio/dio.dart';

/// 全局网络客户端
///
/// 统一管理 baseUrl、超时时间与公共请求头，
/// 后续接入真实后端时只需要改 [defaultBaseUrl]，
/// 需要鉴权的接口在 onRequest 里补充 token 即可。
class ApiClient {
  ApiClient({String baseUrl = defaultBaseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // 预留鉴权位置：真实项目在这里读取本地 token 并写入请求头
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  static const String defaultBaseUrl = 'https://api.example.com/v1';

  final Dio dio;
}
