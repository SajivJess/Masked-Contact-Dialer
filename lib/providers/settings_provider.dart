import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../utils/constants.dart';

class AppSettings {
  final bool biometricEnabled;
  final bool autoLockEnabled;
  final bool hideMaskedNumbers;
  final bool showCallerID;
  final bool recordCallHistory;

  const AppSettings({
    this.biometricEnabled = false,
    this.autoLockEnabled = false,
    this.hideMaskedNumbers = false,
    this.showCallerID = true,
    this.recordCallHistory = true,
  });

  AppSettings copyWith({
    bool? biometricEnabled,
    bool? autoLockEnabled,
    bool? hideMaskedNumbers,
    bool? showCallerID,
    bool? recordCallHistory,
  }) {
    return AppSettings(
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoLockEnabled: autoLockEnabled ?? this.autoLockEnabled,
      hideMaskedNumbers: hideMaskedNumbers ?? this.hideMaskedNumbers,
      showCallerID: showCallerID ?? this.showCallerID,
      recordCallHistory: recordCallHistory ?? this.recordCallHistory,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final Box<dynamic> _settingsBox;

  SettingsNotifier(this._settingsBox) : super(const AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    state = AppSettings(
      biometricEnabled: _settingsBox.get('biometricEnabled', defaultValue: false),
      autoLockEnabled: _settingsBox.get('autoLockEnabled', defaultValue: false),
      hideMaskedNumbers: _settingsBox.get('hideMaskedNumbers', defaultValue: false),
      showCallerID: _settingsBox.get('showCallerID', defaultValue: true),
      recordCallHistory: _settingsBox.get('recordCallHistory', defaultValue: true),
    );
  }

  Future<void> setBiometricEnabled(bool value) async {
    await _settingsBox.put('biometricEnabled', value);
    state = state.copyWith(biometricEnabled: value);
  }

  Future<void> setAutoLockEnabled(bool value) async {
    await _settingsBox.put('autoLockEnabled', value);
    state = state.copyWith(autoLockEnabled: value);
  }

  Future<void> setHideMaskedNumbers(bool value) async {
    await _settingsBox.put('hideMaskedNumbers', value);
    state = state.copyWith(hideMaskedNumbers: value);
  }

  Future<void> setShowCallerID(bool value) async {
    await _settingsBox.put('showCallerID', value);
    state = state.copyWith(showCallerID: value);
  }

  Future<void> setRecordCallHistory(bool value) async {
    await _settingsBox.put('recordCallHistory', value);
    state = state.copyWith(recordCallHistory: value);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final settingsBox = Hive.box<dynamic>(HiveBoxes.settings);
  return SettingsNotifier(settingsBox);
});
