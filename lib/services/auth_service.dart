import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/session/app_session.dart';
import '../models/auth/branch_model.dart';
import '../models/auth/login_result_model.dart';
import 'attendance_service.dart';
import 'background_location_service.dart';

class AuthService {
  /// Method 1: Auto-Detect Branch Login (ZERO branch dropdown needed!).
  /// Sends Email/Username + Password to `POST {ApiConstants.autoLogin}`.
  /// Server automatically locates which branch's Web POS `user` table owns
  /// this account and returns the branch's `base_url` + Bearer token.
  static Future<LoginResultModel> autoLogin({
    required String identifier,
    required String password,
  }) async {
    final uri = Uri.parse(ApiConstants.autoLogin);

    late final http.Response response;
    try {
      response = await http
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': identifier.trim(),
              'username': identifier.trim(),
              'password': password,
              'device_name': 'Flutter POS App',
            }),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      return LoginResultModel(
        success: false,
        message: 'Could not reach the server. Check your internet connection.',
      );
    }

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return LoginResultModel(
        success: false,
        message: 'Unexpected response from server.',
      );
    }

    // Rare collision: identical email + password exists on 2+ branches
    if (decoded['code'] == 'multiple_branches' &&
        decoded['data'] is Map &&
        (decoded['data'] as Map)['matches'] is List) {
      final rawMatches = ((decoded['data'] as Map)['matches'] as List)
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      return LoginResultModel(
        success: false,
        message: (decoded['message'] ?? 'Multiple branches found').toString(),
        multipleMatches: rawMatches,
      );
    }

    if (response.statusCode != 200 || decoded['status'] != true) {
      return LoginResultModel(
        success: false,
        message:
            (decoded['message'] ?? 'Invalid email/username or password').toString(),
      );
    }

    final data = (decoded['data'] as Map).cast<String, dynamic>();
    return completeMatchedLogin(
      data,
      fallbackIdentifier: identifier.trim(),
      message: (decoded['message'] ?? 'Login successful').toString(),
    );
  }

  /// Finalizes login from a matched branch payload (from single autoLogin match
  /// or user selection in the rare multi-branch tie-breaker sheet).
  static Future<LoginResultModel> completeMatchedLogin(
    Map<String, dynamic> data, {
    String fallbackIdentifier = 'Staff',
    String message = 'Login successful',
  }) async {
    BranchModel? branch;
    if (data['branch'] is Map) {
      branch = BranchModel.fromJson(
        (data['branch'] as Map).cast<String, dynamic>(),
      );
    }

    final attMap = data['attendance'] is Map
        ? (data['attendance'] as Map).cast<String, dynamic>()
        : null;

    final userId = int.tryParse('${data['user_id'] ?? 0}');
    final userName = (data['user_name'] ?? fallbackIdentifier).toString();
    final userEmail = (data['user_email'] ?? '').toString();
    final userGroupId = int.tryParse('${data['user_group_id'] ?? 0}');
    final userGroupName = (data['user_group_name'] ?? 'Staff').toString();
    final isAdmin = data['is_admin'] == true || userGroupId == 1;

    if (branch != null) {
      await AppSession.saveSelectedBranch(branch);
    }
    AppSession.token = data['token']?.toString();
    AppSession.userId = userId;
    AppSession.userName = userName;
    AppSession.userEmail = userEmail;
    AppSession.userGroupId = userGroupId;
    AppSession.userGroupName = userGroupName;
    AppSession.isAdmin = isAdmin;
    AppSession.updateAttendanceFromJson(attMap);
    await AppSession.saveSession();

    AttendanceService.startLiveLocationLoop();

    return LoginResultModel(
      success: true,
      message: message,
      token: AppSession.token,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      userGroupId: userGroupId,
      userGroupName: userGroupName,
      isAdmin: isAdmin,
      isCheckedIn: AppSession.isCheckedIn,
      branch: branch,
    );
  }

  /// Fetches all active branches (optional helper).
  static Future<List<BranchModel>> fetchBranches() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.branches),
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['status'] == true) {
          final data = decoded['data'];
          final rawList = (data is Map && data['branches'] is List)
              ? data['branches'] as List
              : (data is List ? data : const []);
          final branches = rawList
              .whereType<Map>()
              .map((e) => BranchModel.fromJson(e.cast<String, dynamic>()))
              .where((b) => b.baseUrl.isNotEmpty)
              .toList();
          if (branches.isNotEmpty) return branches;
        }
      }
    } catch (_) {}

    return [
      BranchModel(
        id: '1',
        name: 'Main Branch',
        baseUrl: ApiConstants.authBaseUrl,
      ),
    ];
  }

  static Future<void> logout({bool checkOutFirst = false}) async {
    if (checkOutFirst && AppSession.isCheckedIn) {
      await AttendanceService.checkOut(note: 'Checked out on logout');
    }
    AttendanceService.stopLiveLocationLoop();
    await BackgroundLocationService.stop();
    BackgroundLocationService.resetPromptFlag();

    if (AppSession.isLoggedIn) {
      try {
        await http
            .post(
              Uri.parse(ApiConstants.staffLogout),
              headers: AppSession.authHeaders,
            )
            .timeout(const Duration(seconds: 5));
      } catch (_) {}
    }

    await AppSession.clearPersistedSession();
  }
}
