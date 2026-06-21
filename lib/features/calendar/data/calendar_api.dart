import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../../feed/domain/feed_model.dart';

class CalendarApi {
  const CalendarApi(this._dio);
  final Dio _dio;

  Future<Map<String, List<LivingPhoto>>> getCalendar({
    required int year,
    required int month,
  }) async {
    final res = await _dio.get(
      ApiConstants.calendar,
      queryParameters: {'year': year, 'month': month},
    );

    final body = res.data;

    // Support both { data: {...} } and bare { "yyyy-MM-dd": [...] }
    final Map<String, dynamic> raw;
    if (body is Map && body.containsKey('data') && body['data'] is Map) {
      raw = Map<String, dynamic>.from(body['data'] as Map);
    } else if (body is Map) {
      raw = Map<String, dynamic>.from(body);
    } else {
      return {};
    }

    return raw.map((key, val) {
      final list = val is List ? val : <dynamic>[];
      return MapEntry(
        key,
        list
            .whereType<Map<String, dynamic>>()
            .map(LivingPhoto.fromJson)
            .toList(),
      );
    });
  }
}
