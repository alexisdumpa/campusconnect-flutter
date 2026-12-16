import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import '../models/announcement.dart';
import '../models/event.dart';
import '../models/schedule.dart';
import '../models/notification.dart';
import '../main.dart' show navigatorKey;

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("auth_token");
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("auth_token");
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil("/login", (r) => false);
    }
    handler.next(err);
  }
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    _init();
  }

  late final Dio _dio;

  void _init() {
    _dio = Dio(BaseOptions(
      baseUrl: "https://campusconnect-api-1-5s9q.onrender.com/api/v1",
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ));
    _dio.interceptors.add(AuthInterceptor());
  }

  Future<List<Announcement>> getAnnouncements(
      {String? category, bool? pinned}) async {
    final params = <String, dynamic>{};
    if (category != null) params["category"] = category;
    if (pinned == true) params["pinned"] = "true";
    final r = await _dio.get("/announcements", queryParameters: params);
    return (r.data["data"] as List)
        .map((j) => Announcement.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<Event>> getEvents({String? category, String? status}) async {
    final params = <String, dynamic>{};
    if (category != null) params["category"] = category;
    if (status != null) params["status"] = status;
    final r = await _dio.get("/events", queryParameters: params);
    return (r.data["data"] as List)
        .map((j) => Event.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> rsvpToEvent(int eventId) async {
    final r = await _dio.post("/events/$eventId/rsvp");
    return r.data["data"] as Map<String, dynamic>;
  }

  Future<ScheduleData> getSchedule() async {
    final r = await _dio.get("/schedules");
    return ScheduleData.fromJson(r.data["data"] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getNotifications(
      {bool unreadOnly = false, String? type}) async {
    final params = <String, dynamic>{};
    if (unreadOnly) params["unread"] = "true";
    if (type != null) params["type"] = type;
    final r = await _dio.get("/notifications", queryParameters: params);
    return r.data["data"] as Map<String, dynamic>;
  }

  Future<void> markNotificationRead(int id) async {
    await _dio.patch("/notifications/$id/read");
  }

  Future<void> deleteNotification(int id) async {
    await _dio.delete("/notifications/$id");
  }

  // ─── STUDENTS CRUD (Module 15 with Hive Offline Cache) ───
  Future<Map<String, dynamic>> getStudents(
      {int page = 1, String? search}) async {
    final params = <String, dynamic>{'page': page};
    if (search != null && search.isNotEmpty) params['search'] = search;

    try {
      final r = await _dio.get("/students", queryParameters: params);
      final responseData = r.data as Map<String, dynamic>;

      if (page == 1 && (search == null || search.isEmpty)) {
        final box = Hive.box('students_cache');
        await box.put('cached_students', responseData);
      }

      responseData['is_offline'] = false;
      return responseData;
    } on DioException {
      if (page == 1 && (search == null || search.isEmpty)) {
        final box = Hive.box('students_cache');
        final cachedData = box.get('cached_students');

        if (cachedData != null) {
          final offlineData = Map<String, dynamic>.from(cachedData);
          offlineData['is_offline'] = true;
          return offlineData;
        }
      }
      rethrow;
    }
  }

  Future<void> createStudent(Map<String, dynamic> data) async {
    await _dio.post("/students", data: data);
    final box = Hive.box('students_cache');
    await box.delete('cached_students');
  }

  Future<void> updateStudent(int id, Map<String, dynamic> data) async {
    await _dio.put("/students/$id", data: data);
    final box = Hive.box('students_cache');
    await box.delete('cached_students');
  }

  Future<void> deleteStudent(int id) async {
    await _dio.delete("/students/$id");
    final box = Hive.box('students_cache');
    await box.delete('cached_students');
  }
}
