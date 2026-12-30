import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_theme.dart';
import '../../models/attendance_model.dart';
import '../../providers/theme_provider.dart';
import '../../services/attendance_service.dart';
import '../../services/auth_service.dart';
import '../../services/background_location_service.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

class AttendanceScreen extends StatefulWidget {
  /// When true (staff is attendance-locked right after login), shows a
  /// mandatory Check-In flow before entering HomeScreen.
  final bool isMandatoryLock;

  const AttendanceScreen({super.key, this.isMandatoryLock = false});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  static const Color _greenBtn = Color(0xFF1F8A4C);
  static const Color _redBtn = Color(0xFFEF4444);

  AttendanceStateModel? _state;
  List<AttendanceRecordModel> _records = [];
  List<StaffLiveLocationModel> _staffLocations = [];

  /// Segment options: 'month', 'week', 'day', 'list'
  String _selectedRange = 'list';
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  Timer? _clockTimer;
  int _clientOffsetSec = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAll({String? rangeOverride}) async {
    final range = rangeOverride ?? _selectedRange;
    setState(() {
      _selectedRange = range;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final st = await AttendanceService.fetchStatus();
      List<AttendanceRecordModel> hist = [];
      try {
        hist = await AttendanceService.fetchHistory(range: range);
      } catch (_) {}

      List<StaffLiveLocationModel> staffLocs = [];
      if (st.isAdmin && !widget.isMandatoryLock) {
        try {
          staffLocs = await AttendanceService.fetchStaffLiveLocations();
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _state = st;
        _records = hist;
        _staffLocations = staffLocs;
        if (st.serverTimestamp > 0) {
          _clientOffsetSec = st.serverTimestamp -
              (DateTime.now().millisecondsSinceEpoch ~/ 1000);
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _todayShortTime() {
    final st = _state;
    if (st != null && st.isCheckedIn && st.checkInTimestamp > 0) {
      final dt =
          DateTime.fromMillisecondsSinceEpoch(st.checkInTimestamp * 1000);
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    if (st != null && st.checkInTimeFormatted.isNotEmpty) {
      return st.checkInTimeFormatted;
    }
    return '--:--';
  }

  String _formatElapsed() {
    final st = _state;
    if (st == null || !st.isCheckedIn || st.checkInTimestamp <= 0) {
      return '';
    }
    final nowServerSec =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000) + _clientOffsetSec;
    var diff = nowServerSec - st.checkInTimestamp;
    if (diff < 0) diff = 0;
    final h = (diff ~/ 3600).toString().padLeft(2, '0');
    final m = ((diff % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (diff % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _userInitials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  Future<void> _handleCheckIn({String note = ''}) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    final res = await AttendanceService.checkIn(note: note);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    _showSnack(res.message, isSuccess: res.success);

    if (res.success) {
      if (widget.isMandatoryLock) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        _loadAll();
      }
    }
  }

  Future<void> _handleCheckOut({String note = ''}) async {
    if (_isSubmitting) return;

    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.08);
    final noteCtrl = TextEditingController(text: note);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
        title: Text(
          'Confirm Check Out',
          style: TextStyle(color: ext.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppSession.attendanceRequired
                  ? 'After checking out, system actions will be locked until you Check In again.'
                  : 'Are you sure you want to Check Out now?',
              style: TextStyle(color: ext.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              style: TextStyle(color: ext.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Optional check-out note...',
                hintStyle: TextStyle(color: ext.textSecondary),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderColor),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: ext.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: _redBtn),
            child:
                const Text('Check Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    final enteredNote = noteCtrl.text.trim();
    noteCtrl.dispose();
    if (confirmed != true) return;

    setState(() => _isSubmitting = true);
    final res = await AttendanceService.checkOut(note: enteredNote);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    _showSnack(res.message, isSuccess: res.success);
    if (res.success) {
      _loadAll();
    }
  }

  Future<void> _openPolicyInfoSheet() async {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final accent = Theme.of(context).colorScheme.primary;
    final st = _state;
    final isAdmin = st?.isAdmin ?? AppSession.isAdmin;
    final hasBgPerm = await BackgroundLocationService.hasBackgroundPermission();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: ext.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: ext.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                'Branch Shift & GPS Policy',
                style: TextStyle(
                  color: ext.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              _infoRow(ext, 'Branch', AppSession.branchName ?? '-'),
              _infoRow(
                ext,
                'Staff',
                '${AppSession.userName ?? 'Staff'} (${st?.userGroupName ?? AppSession.userGroupName ?? 'Staff'})',
              ),
              if (st != null) ...[
                _infoRow(
                  ext,
                  'Shift Hours',
                  '${st.shiftStartTime} – ${st.shiftEndTime} (+${st.lateGraceMinutes}m grace)',
                ),
                _infoRow(ext, 'Half-Day Threshold', '< ${st.halfDayHours} hours'),
                _infoRow(
                  ext,
                  'Geofencing',
                  st.geofenceEnabled
                      ? 'Enabled (${st.geofenceRadiusMeters}m radius)'
                      : 'Disabled',
                ),
                _infoRow(
                  ext,
                  'Live GPS Sync',
                  st.locationTrackingEnabled
                      ? 'While Checked In • every ${st.locationTrackingInterval} min'
                      : 'Disabled',
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Background GPS',
                      style: TextStyle(color: ext.textSecondary, fontSize: 13),
                    ),
                    hasBgPerm
                        ? const Text(
                            'Allowed (All the time)',
                            style: TextStyle(
                              color: _greenBtn,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          )
                        : GestureDetector(
                            onTap: () async {
                              Navigator.pop(ctx);
                              await BackgroundLocationService
                                  .requestPostLoginPermissions(
                                context,
                                force: true,
                              );
                            },
                            child: Text(
                              'Tap to Enable',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              if (!widget.isMandatoryLock) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final res =
                          await AttendanceService.updateLiveLocation(silent: false);
                      if (!mounted) return;
                      _showSnack(
                        res.message.isNotEmpty
                            ? res.message
                            : 'Live location updated!',
                        isSuccess: res.success,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.my_location_rounded, color: accent, size: 18),
                    label: Text(
                      'Update My Live Location',
                      style: TextStyle(color: accent, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                if (isAdmin && _staffLocations.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openTeamLiveSheet();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.people_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        'Team Live Locations (${_staffLocations.length})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openTeamLiveSheet() {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final accent = Theme.of(context).colorScheme.primary;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ext.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: ext.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Team Live Locations (${_staffLocations.length})',
                    style: TextStyle(
                      color: ext.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh_rounded, color: ext.textSecondary),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _loadAll();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _staffLocations.length,
                itemBuilder: (_, i) {
                  final staff = _staffLocations[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: staff.isOnline
                              ? _greenBtn.withValues(alpha: 0.18)
                              : borderColor,
                          child: Icon(
                            staff.isOnline
                                ? Icons.location_on_rounded
                                : Icons.location_off_rounded,
                            color: staff.isOnline ? _greenBtn : ext.textSecondary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${staff.userName} • ${staff.isCheckedIn ? 'In' : 'Out'}',
                                style: TextStyle(
                                  color: ext.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${staff.userGroupName} • ${staff.updatedAgo}',
                                style: TextStyle(
                                  color: ext.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              if (staff.hasCoords)
                                Text(
                                  '${staff.latitude!.toStringAsFixed(5)}, ${staff.longitude!.toStringAsFixed(5)}',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ok =
                                await AttendanceService.requestStaffLiveLocation(
                                    staff.userId);
                            if (!mounted) return;
                            _showSnack(
                              ok
                                  ? 'Live GPS requested for ${staff.userName}'
                                  : 'Failed to request live GPS',
                              isSuccess: ok,
                            );
                          },
                          child: Text(
                            'Ping',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleMandatoryLogout() async {
    await AuthService.logout(checkOutFirst: false);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showSnack(String msg, {bool isSuccess = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isSuccess ? _greenBtn : _redBtn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>()!;
    final accent = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final segmentBg = isDark
        ? ext.cardBg
        : Colors.black.withValues(alpha: 0.05);

    final isCheckedIn = _state?.isCheckedIn ?? AppSession.isCheckedIn;
    final shortTime = _todayShortTime();
    final elapsed = _formatElapsed();
    final userInitials = _userInitials(AppSession.userName ?? 'User');

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header matching Home screen's top-right icons (Refresh, Theme, Avatar)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
              child: Row(
                children: [
                  widget.isMandatoryLock
                      ? IconButton(
                          icon: Icon(Icons.logout_rounded, color: ext.textPrimary),
                          tooltip: 'Logout',
                          onPressed: _handleMandatoryLogout,
                        )
                      : IconButton(
                          icon: Icon(Icons.arrow_back_rounded, color: ext.textPrimary),
                          onPressed: () => Navigator.pop(context),
                        ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Attendance',
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _headerCircleBtn(
                    ext: ext,
                    isDark: isDark,
                    onTap: _isLoading ? null : () => _loadAll(),
                    child: _isLoading
                        ? Padding(
                            padding: const EdgeInsets.all(11),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accent,
                            ),
                          )
                        : Icon(Icons.refresh_rounded, color: accent, size: 20),
                  ),
                  const SizedBox(width: 8),
                  _headerCircleBtn(
                    ext: ext,
                    isDark: isDark,
                    onTap: () {
                      ThemeProvider.toggleTheme();
                      setState(() {});
                    },
                    child: Icon(
                      isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: accent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Shift Policy & Live GPS',
                    child: GestureDetector(
                      onTap: _openPolicyInfoSheet,
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F7A5F),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          userInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: accent,
                backgroundColor: ext.cardBg,
                onRefresh: () => _loadAll(),
                child: _errorMessage != null
                    ? LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 40,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.wifi_off_rounded,
                                      color: ext.textSecondary,
                                      size: 46,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ext.textSecondary,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    ElevatedButton(
                                      onPressed: () => _loadAll(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accent,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 28,
                                          vertical: 12,
                                        ),
                                      ),
                                      child: const Text(
                                        'Retry',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        children: [
                          // 1. Top-right 3 circular quick action icons (List uses app accent color)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _circleIconBtn(
                                color: accent,
                                icon: Icons.format_list_bulleted_rounded,
                                tooltip: 'Refresh List',
                                onTap: () => _loadAll(rangeOverride: 'list'),
                              ),
                              const SizedBox(width: 10),
                              _circleIconBtn(
                                color: _greenBtn,
                                icon: Icons.login_rounded,
                                tooltip: 'Check In',
                                disabled: isCheckedIn || _isSubmitting,
                                onTap: () => _handleCheckIn(),
                              ),
                              const SizedBox(width: 10),
                              _circleIconBtn(
                                color: _redBtn,
                                icon: Icons.logout_rounded,
                                tooltip: 'Check Out',
                                disabled: !isCheckedIn || _isSubmitting,
                                onTap: () => _handleCheckOut(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // 2. Segmented Filter Bar: Month | Week | Day | List (uses selected app accent)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: segmentBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                _segmentPill('Month', 'month', accent, ext),
                                _segmentPill('Week', 'week', accent, ext),
                                _segmentPill('Day', 'day', accent, ext),
                                _segmentPill('List', 'list', accent, ext),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 3. Today's Check-In Card (follows app theme Light/Dark + accent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: ext.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  color: accent,
                                  size: 24,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Today's check-in",
                                        style: TextStyle(
                                          color: ext.textSecondary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Text(
                                            shortTime,
                                            style: TextStyle(
                                              color: ext.textPrimary,
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (isCheckedIn && elapsed.isNotEmpty) ...[
                                            const SizedBox(width: 10),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _greenBtn.withValues(alpha: 0.16),
                                                borderRadius: BorderRadius.circular(99),
                                              ),
                                              child: Text(
                                                elapsed,
                                                style: TextStyle(
                                                  color: isDark
                                                      ? const Color(0xFF4ADE80)
                                                      : _greenBtn,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        isCheckedIn
                                            ? 'Status: checked in since $shortTime'
                                            : 'Status: not checked in yet',
                                        style: TextStyle(
                                          color: ext.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 4. Two Primary Action Buttons: Check In | Check Out
                          Row(
                            children: [
                              Expanded(
                                child: _actionButton(
                                  label: _isSubmitting && !isCheckedIn
                                      ? 'Wait...'
                                      : 'Check In',
                                  icon: Icons.login_rounded,
                                  color: _greenBtn,
                                  dimmed: isCheckedIn || _isSubmitting,
                                  onTap: (isCheckedIn || _isSubmitting)
                                      ? null
                                      : () => _handleCheckIn(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _actionButton(
                                  label: _isSubmitting && isCheckedIn
                                      ? 'Wait...'
                                      : 'Check Out',
                                  icon: Icons.logout_rounded,
                                  color: _redBtn,
                                  dimmed: !isCheckedIn || _isSubmitting,
                                  onTap: (!isCheckedIn || _isSubmitting)
                                      ? null
                                      : () => _handleCheckOut(),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 5. Attendance History Cards (themed to app Light/Dark + selected accent)
                          if (_isLoading)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: CircularProgressIndicator(color: accent),
                              ),
                            )
                          else if (_records.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 38,
                                horizontal: 20,
                              ),
                              decoration: BoxDecoration(
                                color: ext.cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_note_rounded,
                                    color: ext.textSecondary,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No attendance entries for this range',
                                    style: TextStyle(
                                      color: ext.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._records.map(
                              (rec) => _buildHistoryCard(
                                rec,
                                ext,
                                accent,
                                isDark,
                                borderColor,
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCircleBtn({
    required AppThemeExtension ext,
    required bool isDark,
    required VoidCallback? onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: ext.cardBg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _circleIconBtn({
    required Color color,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(99),
        child: Opacity(
          opacity: disabled ? 0.42 : 1.0,
          child: Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }

  Widget _segmentPill(
    String label,
    String value,
    Color accent,
    AppThemeExtension ext,
  ) {
    final active = _selectedRange == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_selectedRange != value) {
            _loadAll(rangeOverride: value);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : ext.textSecondary,
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool dimmed,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Opacity(
        opacity: dimmed ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    AttendanceRecordModel rec,
    AppThemeExtension ext,
    Color accent,
    bool isDark,
    Color borderColor,
  ) {
    final initials = _userInitials(rec.userName);
    final isLate = rec.isLate;
    final isHalf = rec.attendanceStatus == 'half_day';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left circular icon badge tinted with the user's selected app accent color
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: rec.isCheckedOut
                  ? _redBtn.withValues(alpha: isDark ? 0.18 : 0.12)
                  : accent.withValues(alpha: isDark ? 0.18 : 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              rec.isCheckedOut ? Icons.logout_rounded : Icons.login_rounded,
              color: rec.isCheckedOut ? _redBtn : accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      rec.isCheckedOut ? 'Check-in / Out' : 'Check-in',
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (isHalf)
                      _miniBadge('Half Day', const Color(0xFF0EA5E9))
                    else if (isLate)
                      _miniBadge(
                        'Late ${rec.lateMinutes}m',
                        const Color(0xFFF59E0B),
                      )
                    else
                      _miniBadge('On Time', _greenBtn),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  rec.isCheckedOut
                      ? '${rec.checkInDisplay}  →  ${rec.checkOutShort}  (${rec.durationText})'
                      : rec.checkInDisplay,
                  style: TextStyle(
                    color: ext.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      height: 26,
                      width: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: isDark ? 0.25 : 0.16),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.7),
                          width: 1.2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: isDark ? Colors.white : accent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (rec.inZone != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        rec.inZone == 1
                            ? 'In Zone (${rec.distanceFormatted})'
                            : 'Out of Zone (${rec.distanceFormatted})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: rec.inZone == 1 ? _greenBtn : _redBtn,
                        ),
                      ),
                    ],
                    if (rec.checkInNote.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rec.checkInNote,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ext.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _infoRow(AppThemeExtension ext, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: ext.textSecondary, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: ext.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
