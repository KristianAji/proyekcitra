// lib/utils/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String appName     = 'WallScan';
  static const String appVersion  = '1.0.0';
  static const String appTagline  = 'Deteksi Kerusakan Dinding dengan AI';

  // Path model TFLite di assets/
  static const String modelResNet50       = 'assets/models/resnet50_wall_damage.tflite';
  static const String modelEfficientNetB0 = 'assets/models/efficientnetb0_wall_damage.tflite';

  // Input model
  static const int inputSize     = 224;
  static const int inputChannels = 3;

  // Threshold confidence
  static const double reliableThreshold = 0.70;
  static const double minimumThreshold  = 0.40;

  // SharedPreferences keys
  static const String prefModel          = 'pref_selected_model';
  static const String prefTotalScans     = 'pref_total_scans';
  static const String prefHistoryJson    = 'pref_history_json';
}