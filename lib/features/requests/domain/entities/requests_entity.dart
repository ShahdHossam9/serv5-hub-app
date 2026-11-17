class RequestsPageEntity {
  const RequestsPageEntity({
    this.requests = const <RequestEntity>[],
    this.balanceCard,
    this.balances = const <LeaveBalanceEntity>[],
    this.filterOptions = const RequestFilterOptionsEntity(),
    this.pagination = const RequestsPaginationEntity(),
  });

  final List<RequestEntity> requests;
  final LeaveBalanceCardEntity? balanceCard;
  final List<LeaveBalanceEntity> balances;
  final RequestFilterOptionsEntity filterOptions;
  final RequestsPaginationEntity pagination;
}

class RequestEntity {
  const RequestEntity({
    this.id,
    this.uuid,
    this.title,
    this.titleAr,
    this.titleEn,
    this.typeName,
    this.typeNameAr,
    this.typeNameEn,
    this.requestType,
    this.status,
    this.statusLabelAr,
    this.statusLabelEn,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.dateRange,
    this.dateRangeAr,
    this.duration,
    this.durationUnit,
    this.durationLabel,
    this.durationLabelAr,
    this.submittedDate,
    this.submittedLabel,
    this.formattedSubtitle,
    this.submittedDateAr,
    this.submittedDateEn,
    this.submittedDateFr,
    this.reason,
    this.statusColor,
    this.statusBackground,
  });

  final int? id;
  final String? uuid;
  final String? title;
  final String? titleAr;
  final String? titleEn;
  final String? typeName;
  final String? typeNameAr;
  final String? typeNameEn;
  final String? requestType;
  final String? status;
  final String? statusLabelAr;
  final String? statusLabelEn;
  final String? startDate;
  final String? endDate;
  final String? startTime;
  final String? endTime;
  final String? dateRange;
  final String? dateRangeAr;
  final num? duration;
  final String? durationUnit;
  final String? durationLabel;
  final String? durationLabelAr;
  final String? submittedDate;
  final String? submittedLabel;
  final String? formattedSubtitle;
  final String? submittedDateAr;
  final String? submittedDateEn;
  final String? submittedDateFr;
  final String? reason;
  final String? statusColor;
  final String? statusBackground;
}

class LeaveBalanceCardEntity {
  const LeaveBalanceCardEntity({
    this.leaveTypeId,
    this.leaveTypeName,
    this.leaveTypeNameAr,
    this.leaveTypeNameEn,
    this.availableDays,
    this.usedDays,
    this.totalAllowance,
    this.progress,
    this.availableLabel,
    this.usedLabel,
    this.allowanceLabel,
    this.formattedSummary,
  });

  final int? leaveTypeId;
  final String? leaveTypeName;
  final String? leaveTypeNameAr;
  final String? leaveTypeNameEn;
  final num? availableDays;
  final num? usedDays;
  final num? totalAllowance;
  final double? progress;
  final String? availableLabel;
  final String? usedLabel;
  final String? allowanceLabel;
  final String? formattedSummary;
}

class LeaveBalanceEntity {
  const LeaveBalanceEntity({
    this.leaveTypeId,
    this.leaveTypeName,
    this.leaveTypeNameAr,
    this.leaveTypeNameEn,
    this.availableDays,
    this.usedDays,
    this.totalAllowance,
    this.bannerMessageAr,
    this.bannerMessageEn,
  });

  final int? leaveTypeId;
  final String? leaveTypeName;
  final String? leaveTypeNameAr;
  final String? leaveTypeNameEn;
  final num? availableDays;
  final num? usedDays;
  final num? totalAllowance;
  final String? bannerMessageAr;
  final String? bannerMessageEn;
}

class RequestFilterOptionsEntity {
  const RequestFilterOptionsEntity({
    this.statuses = const <RequestFilterOptionEntity>[],
    this.requestTypes = const <RequestFilterOptionEntity>[],
    this.leaveTypes = const <LeaveTypeEntity>[],
  });

  final List<RequestFilterOptionEntity> statuses;
  final List<RequestFilterOptionEntity> requestTypes;
  final List<LeaveTypeEntity> leaveTypes;
}

class RequestFilterOptionEntity {
  const RequestFilterOptionEntity({
    required this.key,
    this.label,
    this.labelAr,
    this.labelEn,
  });

  final String key;
  final String? label;
  final String? labelAr;
  final String? labelEn;
}

class LeaveTypeEntity {
  const LeaveTypeEntity({
    required this.id,
    this.name,
    this.nameAr,
    this.nameEn,
    this.type,
    this.isHourly = false,
    this.bannerMessageAr,
    this.bannerMessageEn,
  });

  final int id;
  final String? name;
  final String? nameAr;
  final String? nameEn;
  final String? type;
  final bool isHourly;
  final String? bannerMessageAr;
  final String? bannerMessageEn;
}

class RequestsPaginationEntity {
  const RequestsPaginationEntity({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

class RequestSubmissionEntity {
  const RequestSubmissionEntity({this.message, this.request});

  final String? message;
  final RequestEntity? request;
}

class CreateLeaveRequestEntity {
  const CreateLeaveRequestEntity({
    required this.leaveTypeId,
    required this.startDate,
    required this.endDate,
    this.reason,
  });

  final int leaveTypeId;
  final String startDate;
  final String endDate;
  final String? reason;
}

class CreatePermissionRequestEntity {
  const CreatePermissionRequestEntity({
    required this.date,
    required this.requestedTime,
    required this.duration,
    this.reason,
  });

  final String date;
  final String requestedTime;
  final num duration;
  final String? reason;
}
