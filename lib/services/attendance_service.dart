import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/session/app_session.dart';
import '../models/attendance_model.dart';
import 'background_location_service.dart';

class AttendanceService {
  static Timer? _requestPollTimer;
  static DateTime? _lastPeriodicUpdateAt;
  static bool _pingInFlight = false;

  /// Requests permission if needed and returns current GPS coordinates.
  static Future<Position> captureCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Location services (GPS) are turned off. Please enable GPS on your device.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception(
          'Location permission denied. Please allow location access to continue.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. Enable it in App Settings.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );
  }

  /// GET {dataBaseUrl}/attendance/status
  static Future<AttendanceStateModel> fetchStatus() async {
    late final http.Response response;
    try {
      response = await http
          .get(
            Uri.parse(ApiConstants.attendanceStatus),
            headers: AppSession.authHeaders,
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception(
        'Could not reach the server. Check your internet connection.',
      );
    }

    final decoded = _decodeJson(response.body);
    if (response.statusCode != 200 || decoded['status'] != true) {
      throw Exception(
        (decoded['message'] ?? 'Failed to load attendance status').toString(),
      );
    }

    final data = (decoded['data'] as Map).cast<String, dynamic>();
    AppSession.updateAttendanceFromJson(data);
    unawaited(BackgroundLocationService.syncServiceWithAttendanceState());
    return AttendanceStateModel.fromJson(data);
  }

  /// GET {dataBaseUrl}/attendance/history?range=list|month|week|day
  static Future<List<AttendanceRecordModel>> fetchHistory({
    String range = 'list',
  }) async {
    final uri = Uri.parse('${ApiConstants.attendanceHistory}?range=$range');
    late final http.Response response;
    try {
      response = await http
          .get(uri, headers: AppSession.authHeaders)
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception(
        'Could not reach the server. Check your internet connection.',
      );
    }
    final decoded = _decodeJson(response.body);
    if (response.statusCode != 200 || decoded['status'] != true) {
      throw Exception(
        (decoded['message'] ?? 'Failed to load attendance history').toString(),
      );
    }
    final data = (decoded['data'] as Map).cast<String, dynamic>();
    final rawList = (data['records'] as List? ?? []);
    return rawList
        .whereType<Map>()
        .map((e) => AttendanceRecordModel.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  /// POST {dataBaseUrl}/attendance/check-in
  static Future<AttendanceActionResult> checkIn({String note = ''}) async {
    Position? pos;
    try {
      pos = await captureCurrentPosition();
    } catch (e) {
      if (AppSession.locationRequiredForCheckin) {
        return AttendanceActionResult(
          success: false,
          message: e.toString().replaceFirst('Exception: ', ''),
        );
      }
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.attendanceCheckIn),
        headers: AppSession.authHeaders,
        body: jsonEncode({
          'note': note.trim(),
          if (pos != null) 'latitude': pos.latitude,
          if (pos != null) 'longitude': pos.longitude,
          if (pos != null) 'accuracy': pos.accuracy,
        }),
      );

      final decoded = _decodeJson(response.body);
      final data = decoded['data'] is Map
          ? (decoded['data'] as Map).cast<String, dynamic>()
          : null;

      AttendanceStateModel? state;
      if (data != null && data['attendance'] is Map) {
        final attMap = (data['attendance'] as Map).cast<String, dynamic>();
        AppSession.updateAttendanceFromJson(attMap);
        state = AttendanceStateModel.fromJson(attMap);
      }

      if (response.statusCode == 200 && decoded['status'] == true) {
        _lastPeriodicUpdateAt = DateTime.now();
        startLiveLocationLoop();
        await BackgroundLocationService.syncServiceWithAttendanceState();
        return AttendanceActionResult(
          success: true,
          message: (decoded['message'] ?? 'Checked In successfully!').toString(),
          state: state,
        );
      }

      return AttendanceActionResult(
        success: false,
        message: (decoded['message'] ?? 'Check In failed.').toString(),
        state: state,
      );
    } catch (_) {
      return AttendanceActionResult(
        success: false,
        message: 'Could not reach branch server. Check your internet connection.',
      );
    }
  }

  /// POST {dataBaseUrl}/attendance/check-out
  static Future<AttendanceActionResult> checkOut({String note = ''}) async {
    Position? pos;
    try {
      pos = await captureCurrentPosition();
    } catch (_) {
      // GPS is optional on check-out so staff aren't trapped if signal drops
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.attendanceCheckOut),
        headers: AppSession.authHeaders,
        body: jsonEncode({
          'note': note.trim(),
          if (pos != null) 'latitude': pos.latitude,
          if (pos != null) 'longitude': pos.longitude,
          if (pos != null) 'accuracy': pos.accuracy,
        }),
      );

      final decoded = _decodeJson(response.body);
      final data = decoded['data'] is Map
          ? (decoded['data'] as Map).cast<String, dynamic>()
          : null;

      AttendanceStateModel? state;
      if (data != null && data['attendance'] is Map) {
        final attMap = (data['attendance'] as Map).cast<String, dynamic>();
        AppSession.updateAttendanceFromJson(attMap);
        state = AttendanceStateModel.fromJson(attMap);
      }

      if (response.statusCode == 200 && decoded['status'] == true) {
        await BackgroundLocationService.stop();
        return AttendanceActionResult(
          success: true,
          message:
              (decoded['message'] ?? 'Checked Out successfully!').toString(),
          state: state,
        );
      }

      return AttendanceActionResult(
        success: false,
        message: (decoded['message'] ?? 'Check Out failed.').toString(),
        state: state,
      );
    } catch (_) {
      return AttendanceActionResult(
        success: false,
        message: 'Could not reach branch server. Check your internet connection.',
      );
    }
  }

  /// POST {dataBaseUrl}/attendance/live-location
  /// Overwrites the employee's SINGLE row in `user_live_location` (zero DB bloat).
  static Future<AttendanceActionResult> updateLiveLocation({
    bool silent = false,
  }) async {
    if (_pingInFlight || !AppSession.isLoggedIn) {
      return AttendanceActionResult(success: false, message: 'Skipped');
    }
    _pingInFlight = true;
    try {
      final pos = await captureCurrentPosition();
      late final http.Response response;
      try {
        response = await http
            .post(
              Uri.parse(ApiConstants.attendanceLiveLocation),
              headers: AppSession.authHeaders,
              body: jsonEncode({
                'latitude': pos.latitude,
                'longitude': pos.longitude,
                'accuracy': pos.accuracy,
              }),
            )
            .timeout(const Duration(seconds: 15));
      } catch (_) {
        return AttendanceActionResult(
          success: false,
          message: silent
              ? ''
              : 'Could not reach the server. Check your internet connection.',
        );
      }
      final decoded = _decodeJson(response.body);
      if (response.statusCode == 200 && decoded['status'] == true) {
        _lastPeriodicUpdateAt = DateTime.now();
        return AttendanceActionResult(
          success: true,
          message: (decoded['message'] ?? 'Live location updated.').toString(),
        );
      }
      return AttendanceActionResult(
        success: false,
        message: (decoded['message'] ?? 'Failed to update location.').toString(),
      );
    } catch (e) {
      return AttendanceActionResult(
        success: false,
        message: silent ? '' : e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      _pingInFlight = false;
    }
  }

  /// Starts lightweight foreground polling while the app is open:
  /// 1) Checks every 15s if Branch Admin clicked "Check Live" for this user.
  /// 2) Refreshes the single last-known live row on the configured interval
  ///    so if the phone goes offline later, Admin still sees their last spot.
  static void startLiveLocationLoop() {
    stopLiveLocationLoop(stopBackground: false);
    if (!AppSession.isLoggedIn) return;

    unawaited(BackgroundLocationService.syncServiceWithAttendanceState());

    _requestPollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _tickLiveLocationLoop(),
    );
  }

  static void stopLiveLocationLoop({bool stopBackground = true}) {
    _requestPollTimer?.cancel();
    _requestPollTimer = null;
    if (stopBackground) {
      unawaited(BackgroundLocationService.stop());
    }
  }

  static Future<void> _tickLiveLocationLoop() async {
    if (!AppSession.isLoggedIn || !AppSession.isCheckedIn || _pingInFlight) {
      return;
    }

    // 1. Check if Admin requested a live GPS fix right now
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.attendanceCheckLocationRequest),
        headers: AppSession.authHeaders,
      );
      if (res.statusCode == 200) {
        final decoded = _decodeJson(res.body);
        final data = decoded['data'];
        if (decoded['status'] == true &&
            data is Map &&
            data['requested'] == true) {
          await updateLiveLocation(silent: true);
          return;
        }
      }
    } catch (_) {}

    // 2. Refresh single last-known coordinate on configured interval
    if (!AppSession.locationTrackingEnabled) return;
    final intervalMin = AppSession.locationTrackingInterval > 0
        ? AppSession.locationTrackingInterval
        : 5;
    final now = DateTime.now();
    if (_lastPeriodicUpdateAt == null ||
        now.difference(_lastPeriodicUpdateAt!).inMinutes >= intervalMin) {
      await updateLiveLocation(silent: true);
    }
  }

  /// GET {dataBaseUrl}/attendance/live-locations (Admin only)
  static Future<List<StaffLiveLocationModel>> fetchStaffLiveLocations() async {
    late final http.Response response;
    try {
      response = await http
          .get(
            Uri.parse(ApiConstants.attendanceLiveLocations),
            headers: AppSession.authHeaders,
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw Exception(
        'Could not reach the server. Check your internet connection.',
      );
    }
    final decoded = _decodeJson(response.body);
    if (response.statusCode != 200 || decoded['status'] != true) {
      throw Exception(
        (decoded['message'] ?? 'Unable to load staff live locations').toString(),
      );
    }
    final data = (decoded['data'] as Map).cast<String, dynamic>();
    final list = (data['locations'] as List? ?? []);
    return list
        .whereType<Map>()
        .map((e) => StaffLiveLocationModel.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  /// POST {dataBaseUrl}/attendance/request-live-location (Admin only)
  static Future<bool> requestStaffLiveLocation(int userId) async {
    final response = await http.post(
      Uri.parse(ApiConstants.attendanceRequestLiveLocation),
      headers: AppSession.authHeaders,
      body: jsonEncode({'user_id': userId}),
    );
    final decoded = _decodeJson(response.body);
    return response.statusCode == 200 && decoded['status'] == true;
  }

  static Map<String, dynamic> _decodeJson(String body) {
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {}
    return <String, dynamic>{};
  }
}
