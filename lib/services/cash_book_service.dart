import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/cash_book_model.dart';

class CashBookService {
  /// Hits GET /api/cash-book-data-daily and returns a parsed
  /// [CashBookModel]. Pass [startDate]/[endDate] as "YYYY-MM-DD" to fetch a
  /// specific range (defaults to today on the server if both are omitted).
  /// Passing only one of the two still sends just that param — the caller
  /// (screen) should always send both for a real range filter.
  /// Throws an [Exception] with a readable message on failure so the UI
  /// layer can show it to the user.
  static Future<CashBookModel> fetchCashBook({
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, String>{
      if (startDate != null) "startDate": startDate,
      if (endDate != null) "endDate": endDate,
    };
    final uri = Uri.parse(ApiConstants.cashBookDaily).replace(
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

    late final dynamic decoded;
    try {
      decoded = jsonDecode(_extractJson(response.body));
    } catch (e) {
      throw Exception("Unexpected response from server.");
    }

    if (decoded is! Map<String, dynamic> || decoded['status'] != true) {
      final msg = (decoded is Map ? decoded['message'] : null)?.toString();
      throw Exception(msg?.isNotEmpty == true ? msg! : "Cash book data not available.");
    }

    return CashBookModel.fromJson(decoded);
  }

  /// The server sometimes prepends PHP notice/warning HTML (e.g.
  /// "A PHP Error was encountered ...") before the actual JSON body.
  /// This trims everything before the first '{' and after the last '}'
  /// so jsonDecode gets a clean object even when that happens.
  static String _extractJson(String body) {
    final start = body.indexOf('{');
    final end = body.lastIndexOf('}');
    if (start == -1 || end == -1 || end < start) {
      throw const FormatException("No JSON object found in response body.");
    }
    return body.substring(start, end + 1);
  }
}
