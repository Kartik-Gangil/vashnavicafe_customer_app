import 'dart:convert';

/// Error envelope defined by customer-app-api.json:
/// {
///   "error": {
///     "code": "ERROR_CODE",
///     "message": "Human readable error message",
///     "fieldErrors": { "fieldName": ["Optional Zod validation error message"] }
///   }
/// }
class CustomerApiException implements Exception {
  const CustomerApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.fieldErrors = const {},
  });

  final int statusCode;
  final String code;
  final String message;
  final Map<String, List<String>> fieldErrors;

  bool get isValidationError => statusCode == 400;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  String? fieldErrorFor(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  String? get firstFieldError {
    for (final errors in fieldErrors.values) {
      if (errors.isNotEmpty) return errors.first;
    }
    return null;
  }

  String get displayMessage => firstFieldError ?? message;

  factory CustomerApiException.fromResponse(int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final err = decoded['error'];
        if (err is Map<String, dynamic>) {
          final parsedFieldErrors = <String, List<String>>{};
          final rawFields = err['fieldErrors'];
          if (rawFields is Map) {
            for (final entry in rawFields.entries) {
              final key = entry.key.toString();
              final val = entry.value;
              if (val is List) {
                parsedFieldErrors[key] =
                    val.map((e) => e.toString()).toList(growable: false);
              }
            }
          }
          return CustomerApiException(
            statusCode: statusCode,
            code: (err['code'] as String?) ?? 'HTTP_$statusCode',
            message: (err['message'] as String?) ??
                _defaultMessageForStatus(statusCode),
            fieldErrors: parsedFieldErrors,
          );
        }
      }
    } catch (_) {
      // Fall back to default message when body is not JSON.
    }
    return CustomerApiException(
      statusCode: statusCode,
      code: 'HTTP_$statusCode',
      message: _defaultMessageForStatus(statusCode),
    );
  }

  static String _defaultMessageForStatus(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request details.';
      case 401:
        return 'Session expired. Please sign in again.';
      case 403:
        return 'Access denied or service unavailable for your account.';
      case 404:
        return 'Requested record was not found.';
      case 409:
        return 'Unable to complete order due to item availability or minimum order value.';
      default:
        return 'Request failed (HTTP $statusCode).';
    }
  }

  @override
  String toString() =>
      'CustomerApiException($statusCode, $code): $displayMessage';
}
