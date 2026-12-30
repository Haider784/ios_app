import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/auth/branch_model.dart';

class AppSession {
  static const String _prefSavedBranchKey = 'pos_saved_branch_v1';
  static const String _prefSavedSessionKey = 'pos_saved_session_v1';

  static String? token;
  static int? userId;
  static String? userName;
  static String? userEmail;
  static int? userGroupId;
  static String? userGroupName;
  static bool isAdmin = false;

  /// Currently active branch (auto-detected on login and persisted).
  static String? branchId;
  static String? branchName;
  static String? baseUrl;

  /// Live attendance state synced with the branch's Web POS.
  static bool isCheckedIn = false;
  static bool attendanceRequired = false;
  static bool attendanceLocked = false;
  static bool locationRequiredForCheckin = true;
  static bool locationTrackingEnabled = true;
  static int locationTrackingInterval = 5;
  static String checkInTimeFormatted = '';
  static int checkInTimestamp = 0;

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static Map<String, String> get authHeaders => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
        if (token != null && token!.isNotEmpty) 'X-API-Token': token!,
      };

  static void selectBranch(BranchModel branch) {
    branchId = branch.id;
    branchName = branch.name;
    baseUrl = branch.baseUrl;
  }

  static Future<void> saveSelectedBranch(BranchModel branch) async {
    selectBranch(branch);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSavedBranchKey, jsonEncode(branch.toJson()));
    } catch (_) {}
  }

  static Future<BranchModel?> loadSavedBranch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefSavedBranchKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final b = BranchModel.fromJson(decoded);
        if (b.baseUrl.isNotEmpty) {
          selectBranch(b);
          return b;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Persists the active staff session so reopening the app stays logged in.
  static Future<void> saveSession() async {
    if (!isLoggedIn) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefSavedSessionKey,
        jsonEncode({
          'token': token,
          'user_id': userId,
          'user_name': userName,
          'user_email': userEmail,
          'user_group_id': userGroupId,
          'user_group_name': userGroupName,
          'is_admin': isAdmin,
          'branch_id': branchId,
          'branch_name': branchName,
          'base_url': baseUrl,
        }),
      );
    } catch (_) {}
  }

  /// Restores a previously saved staff session from SharedPreferences.
  static Future<bool> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefSavedSessionKey);
      if (raw == null || raw.isEmpty) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;

      final savedToken = (decoded['token'] ?? '').toString();
      final savedBaseUrl = (decoded['base_url'] ?? '').toString();
      if (savedToken.isEmpty || savedBaseUrl.isEmpty) return false;

      token = savedToken;
      userId = int.tryParse('${decoded['user_id'] ?? ''}');
      userName = decoded['user_name']?.toString();
      userEmail = decoded['user_email']?.toString();
      userGroupId = int.tryParse('${decoded['user_group_id'] ?? ''}');
      userGroupName = decoded['user_group_name']?.toString();
      isAdmin = decoded['is_admin'] == true || userGroupId == 1;
      branchId = decoded['branch_id']?.toString();
      branchName = decoded['branch_name']?.toString();
      baseUrl = savedBaseUrl;
      return true;
    } catch (_) {
      return false;
    }
  }

  static void updateAttendanceFromJson(Map<String, dynamic>? att) {
    if (att == null) return;
    isCheckedIn = att['is_checked_in'] == true;
    attendanceRequired = att['attendance_required'] == true;
    attendanceLocked = att['attendance_locked'] == true;
    locationRequiredForCheckin = att['location_required_for_checkin'] != false;
    locationTrackingEnabled = att['location_tracking_enabled'] != false;
    final interval = int.tryParse('${att['location_tracking_interval'] ?? 5}');
    locationTrackingInterval = (interval != null && interval > 0) ? interval : 5;
    checkInTimeFormatted = (att['check_in_time_formatted'] ?? '').toString();
    checkInTimestamp = int.tryParse('${att['check_in_timestamp'] ?? 0}') ?? 0;
  }

  /// Clears user auth & persisted session on explicit Logout.
  static Future<void> clearPersistedSession() async {
    clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefSavedSessionKey);
    } catch (_) {}
  }

  static void clear() {
    token = null;
    userId = null;
    userName = null;
    userEmail = null;
    userGroupId = null;
    userGroupName = null;
    isAdmin = false;
    branchId = null;
    branchName = null;
    baseUrl = null;
    isCheckedIn = false;
    attendanceRequired = false;
    attendanceLocked = false;
    checkInTimeFormatted = '';
    checkInTimestamp = 0;
  }
}
