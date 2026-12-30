class AttendanceStateModel {
  final int userId;
  final String userName;
  final String userGroupName;
  final bool isAdmin;
  final String attendanceMode;
  final bool attendanceRequired;
  final bool isCheckedIn;
  final bool attendanceLocked;
  final String checkInTimeFormatted;
  final int checkInTimestamp;
  final int serverTimestamp;
  final int todayShiftsCount;
  final bool locationTrackingEnabled;
  final bool locationRequiredForCheckin;
  final int locationTrackingInterval;
  final bool locationRequested;
  final String shiftStartTime;
  final String shiftEndTime;
  final int lateGraceMinutes;
  final double halfDayHours;
  final bool geofenceEnabled;
  final int geofenceRadiusMeters;

  AttendanceStateModel({
    required this.userId,
    required this.userName,
    required this.userGroupName,
    required this.isAdmin,
    required this.attendanceMode,
    required this.attendanceRequired,
    required this.isCheckedIn,
    required this.attendanceLocked,
    required this.checkInTimeFormatted,
    required this.checkInTimestamp,
    required this.serverTimestamp,
    required this.todayShiftsCount,
    required this.locationTrackingEnabled,
    required this.locationRequiredForCheckin,
    required this.locationTrackingInterval,
    required this.locationRequested,
    required this.shiftStartTime,
    required this.shiftEndTime,
    required this.lateGraceMinutes,
    required this.halfDayHours,
    required this.geofenceEnabled,
    required this.geofenceRadiusMeters,
  });

  factory AttendanceStateModel.fromJson(Map<String, dynamic> json) {
    final policy = (json['shift_policy'] is Map)
        ? (json['shift_policy'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    return AttendanceStateModel(
      userId: int.tryParse('${json['user_id'] ?? 0}') ?? 0,
      userName: (json['user_name'] ?? '').toString(),
      userGroupName: (json['user_group_name'] ?? 'Staff').toString(),
      isAdmin: json['is_admin'] == true,
      attendanceMode: (json['attendance_mode'] ?? 'all').toString(),
      attendanceRequired: json['attendance_required'] == true,
      isCheckedIn: json['is_checked_in'] == true,
      attendanceLocked: json['attendance_locked'] == true,
      checkInTimeFormatted: (json['check_in_time_formatted'] ?? '').toString(),
      checkInTimestamp: int.tryParse('${json['check_in_timestamp'] ?? 0}') ?? 0,
      serverTimestamp: int.tryParse('${json['server_timestamp'] ?? 0}') ?? 0,
      todayShiftsCount: int.tryParse('${json['today_shifts_count'] ?? 0}') ?? 0,
      locationTrackingEnabled: json['location_tracking_enabled'] != false,
      locationRequiredForCheckin: json['location_required_for_checkin'] != false,
      locationTrackingInterval:
          int.tryParse('${json['location_tracking_interval'] ?? 5}') ?? 5,
      locationRequested: json['location_requested'] == true,
      shiftStartTime: (policy['shift_start_time'] ?? '09:00').toString(),
      shiftEndTime: (policy['shift_end_time'] ?? '18:00').toString(),
      lateGraceMinutes:
          int.tryParse('${policy['late_grace_minutes'] ?? 15}') ?? 15,
      halfDayHours: double.tryParse('${policy['half_day_hours'] ?? 4}') ?? 4.0,
      geofenceEnabled: policy['geofence_enabled'] == true,
      geofenceRadiusMeters:
          int.tryParse('${policy['geofence_radius_meters'] ?? 200}') ?? 200,
    );
  }
}

class StaffLiveLocationModel {
  final int userId;
  final String userName;
  final String userGroupName;
  final bool isCheckedIn;
  final bool hasCoords;
  final double? latitude;
  final double? longitude;
  final int? accuracy;
  final String source;
  final String updatedAt;
  final String updatedAgo;
  final bool isOnline;
  final int? inZone;
  final String distanceFormatted;
  final String mapUrl;

  StaffLiveLocationModel({
    required this.userId,
    required this.userName,
    required this.userGroupName,
    required this.isCheckedIn,
    required this.hasCoords,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.source,
    required this.updatedAt,
    required this.updatedAgo,
    required this.isOnline,
    this.inZone,
    required this.distanceFormatted,
    required this.mapUrl,
  });

  factory StaffLiveLocationModel.fromJson(Map<String, dynamic> json) {
    return StaffLiveLocationModel(
      userId: int.tryParse('${json['user_id'] ?? 0}') ?? 0,
      userName: (json['user_name'] ?? 'Staff').toString(),
      userGroupName: (json['user_group_name'] ?? '-').toString(),
      isCheckedIn: json['is_checked_in'] == true,
      hasCoords: json['has_coords'] == true,
      latitude: json['latitude'] != null
          ? double.tryParse('${json['latitude']}')
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse('${json['longitude']}')
          : null,
      accuracy: json['accuracy'] != null
          ? int.tryParse('${json['accuracy']}')
          : null,
      source: (json['source'] ?? '-').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
      updatedAgo: (json['updated_ago'] ?? 'Never').toString(),
      isOnline: json['is_online'] == true,
      inZone:
          json['in_zone'] != null ? int.tryParse('${json['in_zone']}') : null,
      distanceFormatted: (json['distance_formatted'] ?? '-').toString(),
      mapUrl: (json['map_url'] ?? '').toString(),
    );
  }
}

class AttendanceRecordModel {
  final int attendanceId;
  final int userId;
  final String userName;
  final String attendanceDate;
  final String checkInTime;
  final String checkInDisplay;
  final String checkInShort;
  final String? checkOutTime;
  final String checkOutDisplay;
  final String checkOutShort;
  final String status;
  final String attendanceStatus;
  final bool isLate;
  final int lateMinutes;
  final int totalMinutes;
  final String durationText;
  final String checkInNote;
  final String checkOutNote;
  final int? inZone;
  final String distanceFormatted;

  AttendanceRecordModel({
    required this.attendanceId,
    required this.userId,
    required this.userName,
    required this.attendanceDate,
    required this.checkInTime,
    required this.checkInDisplay,
    required this.checkInShort,
    this.checkOutTime,
    required this.checkOutDisplay,
    required this.checkOutShort,
    required this.status,
    required this.attendanceStatus,
    required this.isLate,
    required this.lateMinutes,
    required this.totalMinutes,
    required this.durationText,
    required this.checkInNote,
    required this.checkOutNote,
    this.inZone,
    required this.distanceFormatted,
  });

  bool get isCheckedOut => status == 'checked_out' && checkOutDisplay.isNotEmpty;

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      attendanceId: int.tryParse('${json['attendance_id'] ?? 0}') ?? 0,
      userId: int.tryParse('${json['user_id'] ?? 0}') ?? 0,
      userName: (json['user_name'] ?? 'Staff').toString(),
      attendanceDate: (json['attendance_date'] ?? '').toString(),
      checkInTime: (json['check_in_time'] ?? '').toString(),
      checkInDisplay: (json['check_in_display'] ?? '').toString(),
      checkInShort: (json['check_in_short'] ?? '').toString(),
      checkOutTime: json['check_out_time']?.toString(),
      checkOutDisplay: (json['check_out_display'] ?? '').toString(),
      checkOutShort: (json['check_out_short'] ?? '').toString(),
      status: (json['status'] ?? 'checked_in').toString(),
      attendanceStatus: (json['attendance_status'] ?? 'present').toString(),
      isLate: json['is_late'] == true,
      lateMinutes: int.tryParse('${json['late_minutes'] ?? 0}') ?? 0,
      totalMinutes: int.tryParse('${json['total_minutes'] ?? 0}') ?? 0,
      durationText: (json['duration_text'] ?? '').toString(),
      checkInNote: (json['check_in_note'] ?? '').toString(),
      checkOutNote: (json['check_out_note'] ?? '').toString(),
      inZone:
          json['in_zone'] != null ? int.tryParse('${json['in_zone']}') : null,
      distanceFormatted: (json['distance_formatted'] ?? '-').toString(),
    );
  }
}

class AttendanceActionResult {
  final bool success;
  final String message;
  final AttendanceStateModel? state;

  AttendanceActionResult({
    required this.success,
    required this.message,
    this.state,
  });
}
