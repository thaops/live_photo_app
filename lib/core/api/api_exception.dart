import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    final msg = data is Map ? (data['message'] ?? 'Lỗi không xác định') : 'Lỗi kết nối';
    return ApiException(msg.toString(), statusCode: e.response?.statusCode);
  }

  @override
  String toString() => message;
}
