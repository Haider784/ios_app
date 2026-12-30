import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/net_sale_list_model.dart';

class NetSalesService {
  /// Hits GET /api/net-sale-data-list-monthly and returns a parsed
  /// [NetSaleListModel]. Pass [startDate]/[endDate] as "YYYY-MM-DD" to
  /// filter a specific range (backend defaults to the last 30 days if
  /// both are omitted). Throws an [Exception] with a readable message on
  /// failure so the UI layer can show it to the user.
  static Future<NetSaleListModel> fetchNetSales({
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, String>{
      if (startDate != null) "startDate": startDate,
      if (endDate != null) "endDate": endDate,
    };
    final uri = Uri.parse(ApiConstants.netSalesMonthly).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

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
      throw Exception("Net sales data not available.");
    }

    return NetSaleListModel.fromJson(decoded);
  }
}
