import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/profit_loss_model.dart';

class ProfitLossService {
  /// Hits GET /api/profit-lose-monthly-data-total and returns a parsed
  /// [ProfitLossModel]. Throws an [Exception] with a readable message on
  /// failure so the UI layer can show it to the user.
  ///
  /// Note: this endpoint returns the payload directly at the root level
  /// (no `status` / `data` wrapper like some of the other endpoints).
  static Future<ProfitLossModel> fetchProfitLoss() async {
    final uri = Uri.parse(ApiConstants.profitLossMonthly);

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

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Profit & loss data not available.");
    }

    return ProfitLossModel.fromJson(decoded);
  }
}
