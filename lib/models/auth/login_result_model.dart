import 'branch_model.dart';

class LoginResultModel {
  final bool success;
  final String? message;
  final String? token;
  final int? userId;
  final String? userName;
  final String? userEmail;
  final int? userGroupId;
  final String? userGroupName;
  final bool isAdmin;
  final bool isCheckedIn;
  final BranchModel? branch;

  /// Populated ONLY in the rare case the exact same email + password exists
  /// across 2+ branches so the user can tap which branch to enter.
  final List<Map<String, dynamic>>? multipleMatches;

  LoginResultModel({
    required this.success,
    this.message,
    this.token,
    this.userId,
    this.userName,
    this.userEmail,
    this.userGroupId,
    this.userGroupName,
    this.isAdmin = false,
    this.isCheckedIn = false,
    this.branch,
    this.multipleMatches,
  });
}
