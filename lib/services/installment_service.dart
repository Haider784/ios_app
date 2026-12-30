import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/installment_list_model.dart';

class InstallmentService {
  /// Hits GET /api/customer-installment-list-all-data-current and returns
  /// a parsed [InstallmentListModel]. Throws an [Exception] with a
  /// readable message on failure so the UI layer can show it to the user.
  static Future<InstallmentListModel> fetchInstallmentList() async {
    final uri = Uri.parse(ApiConstants.customerInstallmentList);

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
      throw Exception("Installment data not available.");
    }

    return InstallmentListModel.fromJson(decoded);
  }
}
