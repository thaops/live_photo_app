import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';

class CaptureApi {
  const CaptureApi(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> getUploadIntent({
    required int frameCount,
    bool hasAudio = false,
    bool hasVideo = false,
  }) async {
    final res = await _dio.post(ApiConstants.uploadIntent, data: {
      'frameCount': frameCount,
      'hasAudio': hasAudio,
      'hasVideo': hasVideo,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  /// Upload một file trực tiếp lên Cloudinary dùng signed params từ server.
  /// Trả về secure_url của asset sau khi upload thành công.
  Future<String> uploadToCloudinary({
    required String uploadUrl,
    required String signature,
    required String apiKey,
    required int timestamp,
    required String publicId,
    required String folder,
    required String resourceType,
    required File file,
    void Function(int sent, int total)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
      'signature': signature,
      'api_key': apiKey,
      'timestamp': timestamp.toString(),
      'public_id': publicId,
      'folder': folder,
      'resource_type': resourceType,
    });

    final res = await _dio.post(
      uploadUrl,
      data: formData,
      onSendProgress: onProgress,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    if (res.statusCode != 200) {
      throw Exception('Cloudinary upload failed [${res.statusCode}]: ${res.data}');
    }

    return res.data['secure_url'] as String;
  }

  Future<Map<String, dynamic>> createLivingPhoto({
    required List<String> frames,
    String? audioUrl,
    String? videoUrl,
    String? thumbnailUrl,
    String? caption,
    required int durationMs,
    String? memoryId,
  }) async {
    final res = await _dio.post(ApiConstants.livingPhotos, data: {
      'frames': frames,
      'audioUrl': audioUrl,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      if (caption != null && caption.isNotEmpty) 'caption': caption,
      'durationMs': durationMs,
      'memoryId': memoryId,
    }..removeWhere((_, v) => v == null));
    return res.data['data'] as Map<String, dynamic>;
  }
}
