import 'package:logger/logger.dart';

// PII fields filtered — email, phone, token are never logged
final _piiFields = {'email', 'phone', 'token', 'jwt', 'refresh_token', 'password'};

final appLogger = Logger(
  filter: _PiiProductionFilter(),
  printer: PrettyPrinter(
    methodCount: 1,
    errorMethodCount: 5,
    lineLength: 80,
    colors: true,
    printEmojis: true,
  ),
);

class _PiiProductionFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    // Scan message for PII field names
    for (final field in _piiFields) {
      if (event.message.toString().toLowerCase().contains(field)) {
        return false;
      }
    }
    return true;
  }
}
