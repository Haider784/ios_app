import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import '../core/session/app_session.dart';
import '../core/theme/app_theme.dart';

/// Top-level entry point for Android background foreground service isolate.
@pragma('vm:entry-point')
void attendanceBackgroundStartCallback() {
  FlutterForegroundTask.setTaskHandler(_AttendanceLocationTaskHandler());
}

/// Manages Android Background Live Location tracking while Checked In:
/// - Requests Location + "Allow all the time" + Notification permissions right after login
/// - Starts a persistent low-priority Android Foreground Service on Check In
/// - Polls every 15s for Admin's "Check Live" trigger & overwrites the employee's
///   single live row every N minutes (zero DB bloat), even when the app is minimized/closed
/// - Stops automatically on Check Out, Logout, or if Admin force-checks-out on Web POS
class BackgroundLocationService {
  static const int _serviceId = 501;
  static const String _kToken = 'bg_att_token';
  static const String _kBaseUrl = 'bg_att_base_url';
  static const String _kBranchName = 'bg_att_branch_name';
  static const String _kIntervalMin = 'bg_att_interval_min';

  static bool _initialized = false;
  static bool _promptedThisSession = false;

  static bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Must be called once during app startup (in `main.dart`).
  static void init() {
    if (!_isMobile || _initialized) return;
    _initialized = true;

    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'pos_attendance_live_location',
        channelName: 'Attendance Live Location',
        channelDescription:
            'Shares live branch attendance location while you are Checked In',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
        showWhen: false,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: false,
        allowAutoRestart: true,
        stopWithTask: false,
      ),
    );
  }

  /// Checks whether background location ("Allow all the time") is granted.
  static Future<bool> hasBackgroundPermission() async {
    if (!_isMobile) return false;
    try {
      return await Permission.locationAlways.isGranted;
    } catch (_) {
      return false;
    }
  }

  /// Requests Location, Background Location ("Allow all the time"), Notification,
  /// and GPS-on permissions right after Login — just like delivery/field apps.
  static Future<void> requestPostLoginPermissions(
    BuildContext context, {
    bool force = false,
  }) async {
    if (!_isMobile) return;
    if (!force && _promptedThisSession) return;
    _promptedThisSession = true;

    try {
      // 1. Notification permission (Android 13+ required for foreground service notice)
      final notifPerm =
          await FlutterForegroundTask.checkNotificationPermission();
      if (notifPerm != NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }

      // 2. Foreground ("While using the app") location permission first
      var whenInUse = await Permission.locationWhenInUse.status;
      if (!whenInUse.isGranted) {
        whenInUse = await Permission.locationWhenInUse.request();
      }

      // 3. Background ("Allow all the time") permission so tracking works when app is closed
      if (whenInUse.isGranted) {
        final bgStatus = await Permission.locationAlways.status;
        if (!bgStatus.isGranted) {
          if (!context.mounted) return;
          final shouldAskBg = await _showPermissionDialog(
            context,
            icon: Icons.location_on_rounded,
            title: 'Allow Background Location',
            message:
                'To keep live attendance location working while you are Checked In (even when the app is minimized or closed), please tap Continue and select "Allow all the time".\n\nTracking stops automatically when you Check Out or Logout.',
            confirmLabel: 'Continue',
          );
          if (shouldAskBg == true) {
            await Permission.locationAlways.request();
          }
        }
      }

      // 4. Prompt to enable device GPS if turned off
      final gpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!gpsEnabled) {
        if (!context.mounted) return;
        final openGps = await _showPermissionDialog(
          context,
          icon: Icons.gps_fixed_rounded,
          title: 'Turn On Device GPS',
          message:
              'Your phone Location (GPS) is currently turned off. Please enable Location so Check-In and live tracking work properly.',
          confirmLabel: 'Turn On GPS',
        );
        if (openGps == true) {
          await Geolocator.openLocationSettings();
        }
      }

      // 5. If user is already checked in, start background service now that permissions are set
      await syncServiceWithAttendanceState();
    } catch (_) {}
  }

  /// Gently prompts once on Splash auto-login only if location permission is not granted yet.
  static Future<void> requestPostLoginPermissionsIfNeeded(
    BuildContext context,
  ) async {
    if (!_isMobile || _promptedThisSession) return;
    try {
      final whenInUse = await Permission.locationWhenInUse.isGranted;
      final always = await Permission.locationAlways.isGranted;
      if (!whenInUse || !always) {
        if (!context.mounted) return;
        await requestPostLoginPermissions(context);
      } else {
        _promptedThisSession = true;
        await syncServiceWithAttendanceState();
      }
    } catch (_) {}
  }

  /// Starts or stops the Android Background Foreground Service strictly based on
  /// Checked-In state ("Only while Checked In"):
  /// - Checked In + logged in + tracking enabled -> START/UPDATE service
  /// - Checked Out / Logged Out / tracking disabled -> STOP service
  static Future<void> syncServiceWithAttendanceState() async {
    if (!_isMobile) return;
    init();

    final shouldRun = AppSession.isLoggedIn &&
        AppSession.isCheckedIn &&
        AppSession.locationTrackingEnabled &&
        (AppSession.baseUrl != null && AppSession.baseUrl!.isNotEmpty);

    if (!shouldRun) {
      await stop();
      return;
    }

    try {
      // Android 14+ throws SecurityException if a location foreground service starts
      // without at least foreground location permission granted.
      final hasLocPerm = await Permission.locationWhenInUse.isGranted ||
          await Permission.locationAlways.isGranted;
      if (!hasLocPerm) return;

      final branchName = (AppSession.branchName ?? 'POS Branch').trim();
      final intervalMin = AppSession.locationTrackingInterval > 0
          ? AppSession.locationTrackingInterval
          : 5;

      await FlutterForegroundTask.saveData(
        key: _kToken,
        value: AppSession.token!,
      );
      await FlutterForegroundTask.saveData(
        key: _kBaseUrl,
        value: AppSession.baseUrl!,
      );
      await FlutterForegroundTask.saveData(
        key: _kBranchName,
        value: branchName,
      );
      await FlutterForegroundTask.saveData(
        key: _kIntervalMin,
        value: intervalMin,
      );

      final notifTitle = 'Checked In • $branchName';
      final notifText = 'Live location active (every ${intervalMin}m)';

      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(
          notificationTitle: notifTitle,
          notificationText: notifText,
        );
      } else {
        await FlutterForegroundTask.startService(
          serviceId: _serviceId,
          serviceTypes: const [ForegroundServiceTypes.location],
          notificationTitle: notifTitle,
          notificationText: notifText,
          callback: attendanceBackgroundStartCallback,
        );
      }
    } catch (_) {}
  }

  /// Stops the background service and clears saved background credentials.
  static Future<void> stop() async {
    if (!_isMobile) return;
    try {
      await FlutterForegroundTask.removeData(key: _kToken);
      await FlutterForegroundTask.removeData(key: _kBaseUrl);
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {}
  }

  static void resetPromptFlag() {
    _promptedThisSession = false;
  }

  static Future<bool?> _showPermissionDialog(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String confirmLabel,
  }) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>()!;
    final accent = theme.colorScheme.primary;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: ext.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(
            color: ext.textSecondary,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Later', style: TextStyle(color: ext.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}

/// Runs inside the background Android Foreground Service isolate every 15s
/// even when the user minimizes or closes the Flutter app.
class _AttendanceLocationTaskHandler extends TaskHandler {
  DateTime? _lastPeriodicSyncAt;
  bool _busy = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _lastPeriodicSyncAt = null;
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    if (_busy) return;
    _runTick();
  }

  Future<void> _runTick() async {
    _busy = true;
    try {
      final token = await FlutterForegroundTask.getData<String>(
        key: BackgroundLocationService._kToken,
      );
      final baseUrl = await FlutterForegroundTask.getData<String>(
        key: BackgroundLocationService._kBaseUrl,
      );
      final branchName = await FlutterForegroundTask.getData<String>(
            key: BackgroundLocationService._kBranchName,
          ) ??
          'POS Branch';
      final intervalMin = await FlutterForegroundTask.getData<int>(
            key: BackgroundLocationService._kIntervalMin,
          ) ??
          5;

      if (token == null ||
          token.isEmpty ||
          baseUrl == null ||
          baseUrl.isEmpty) {
        await FlutterForegroundTask.stopService();
        return;
      }

      final headers = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'X-API-Token': token,
      };

      // 1. Check if Branch Admin clicked "Check Live" on Web POS
      var adminRequested = false;
      try {
        final reqRes = await http
            .get(
              Uri.parse('$baseUrl/attendance/check-location-request'),
              headers: headers,
            )
            .timeout(const Duration(seconds: 10));

        if (reqRes.statusCode == 401) {
          // Token expired or user logged out
          await FlutterForegroundTask.stopService();
          return;
        }
        if (reqRes.statusCode == 200) {
          final decoded = jsonDecode(reqRes.body);
          if (decoded is Map &&
              decoded['status'] == true &&
              decoded['data'] is Map &&
              decoded['data']['requested'] == true) {
            adminRequested = true;
          }
        }
      } catch (_) {}

      final now = DateTime.now();
      final effectiveInterval = intervalMin > 0 ? intervalMin : 5;
      final periodicDue = _lastPeriodicSyncAt == null ||
          now.difference(_lastPeriodicSyncAt!).inMinutes >= effectiveInterval;

      if (!adminRequested && !periodicDue) {
        return;
      }

      // 2. On periodic sync, verify staff is still Checked In (stops automatically if
      // Admin force-checked-out the user on Web POS)
      if (periodicDue) {
        try {
          final stRes = await http
              .get(
                Uri.parse('$baseUrl/attendance/status'),
                headers: headers,
              )
              .timeout(const Duration(seconds: 10));
          if (stRes.statusCode == 401) {
            await FlutterForegroundTask.stopService();
            return;
          }
          if (stRes.statusCode == 200) {
            final decoded = jsonDecode(stRes.body);
            if (decoded is Map &&
                decoded['status'] == true &&
                decoded['data'] is Map &&
                decoded['data']['is_checked_in'] == false) {
              await FlutterForegroundTask.stopService();
              return;
            }
          }
        } catch (_) {}
      }

      // 3. Capture fresh GPS (falls back to last known fix if indoors/weak GPS)
      Position? pos;
      try {
        final gpsOn = await Geolocator.isLocationServiceEnabled();
        if (gpsOn) {
          pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 12),
            ),
          );
        }
      } catch (_) {
        try {
          pos = await Geolocator.getLastKnownPosition();
        } catch (_) {}
      }

      if (pos == null) return;

      // 4. Overwrite the employee's SINGLE row in `user_live_location`
      final postRes = await http
          .post(
            Uri.parse('$baseUrl/attendance/live-location'),
            headers: headers,
            body: jsonEncode({
              'latitude': pos.latitude,
              'longitude': pos.longitude,
              'accuracy': pos.accuracy,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (postRes.statusCode == 401) {
        await FlutterForegroundTask.stopService();
        return;
      }

      if (postRes.statusCode == 200) {
        _lastPeriodicSyncAt = DateTime.now();
        final hh = _lastPeriodicSyncAt!.hour.toString().padLeft(2, '0');
        final mm = _lastPeriodicSyncAt!.minute.toString().padLeft(2, '0');
        await FlutterForegroundTask.updateService(
          notificationTitle: 'Checked In • $branchName',
          notificationText: adminRequested
              ? 'Live location sent at $hh:$mm'
              : 'Last live sync: $hh:$mm',
        );
      }
    } catch (_) {
      // Offline or transient error — retry cleanly on next 15s tick
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp();
  }
}
