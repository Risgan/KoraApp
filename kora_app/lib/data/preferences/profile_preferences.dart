import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/member_profile.dart';

class ProfilePreferences {
  ProfilePreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _keyActiveMember = 'kora_active_member_id';
  static const _keyThemeMode = 'kora_theme_mode';
  static const _keyRemindersEnabled = 'kora_reminders_enabled';
  static const _keyReminderHour = 'kora_reminder_hour';
  static const _keyHasSeenOnboarding = 'kora_has_seen_onboarding';

  bool getHasSeenOnboarding() => _prefs.getBool(_keyHasSeenOnboarding) ?? false;

  Future<void> setHasSeenOnboarding(bool seen) async {
    await _prefs.setBool(_keyHasSeenOnboarding, seen);
  }

  MemberProfile? getActiveMember() {
    final id = _prefs.getString(_keyActiveMember);
    return MemberProfile.fromId(id);
  }

  Future<void> setActiveMember(MemberProfile member) async {
    await _prefs.setString(_keyActiveMember, member.id);
  }

  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_keyThemeMode, value);
  }

  bool getRemindersEnabled() => _prefs.getBool(_keyRemindersEnabled) ?? true;

  Future<void> setRemindersEnabled(bool enabled) async {
    await _prefs.setBool(_keyRemindersEnabled, enabled);
  }

  int getReminderHour() => _prefs.getInt(_keyReminderHour) ?? 9;

  Future<void> setReminderHour(int hour) async {
    await _prefs.setInt(_keyReminderHour, hour);
  }
}
