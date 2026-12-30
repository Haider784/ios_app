import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  /// Hits GET /api/dashboard and returns a parsed [DashboardModel].
  /// Throws an [Exception] with a readable message on failure so the
  /// UI layer can show it to the user.
  static Future<DashboardModel> fetchDashboard() async {
    final uri = Uri.parse(ApiConstants.dashboard);

    late final http.Response response;
    try {
      response = await http.get(
        uri,
        headers: const {"Accept": "application/json"},
      );
    } catch (e) {
      throw Exception("Could not reach the server. Check your internet connection.");
    }

    if (response.statusCode != 200) {
      throw Exception("Server error (${response.statusCode}). Please try again.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['status'] != true) {
      throw Exception("Dashboard data not available.");
    }

    final data = (decoded['data'] as Map).cast<String, dynamic>();
    return DashboardModel.fromJson(data);
  }
}
