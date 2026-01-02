import 'package:logging/logging.dart';

class AppLogger {
  static final Logger _logger = Logger('DOT_Frontend');
  
  static void init() {
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((record) {
      print('[${record.level.name}] ${record.time}: ${record.message}');
      if (record.error != null) {
        print('Error: ${record.error}');
      }
      if (record.stackTrace != null) {
        print('Stack: ${record.stackTrace}');
      }
    });
  }
  
  static void info(String message) => _logger.info(message);
  static void warning(String message) => _logger.warning(message);
  static void severe(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.severe(message, error, stackTrace);
  }
  static void fine(String message) => _logger.fine(message);
}
