import 'package:flutter/material.dart';

enum UserRole { client, provider }

enum ServiceCategory {
  electrical('Electrical Repair', 'بجلی کی مرمت', Icons.bolt),
  plumbing('Plumbing', 'پلمبنگ', Icons.plumbing),
  acRepair('AC Repair', 'اے سی مرمت', Icons.ac_unit),
  carpentry('Carpentry', 'بڑھئی', Icons.handyman),
  painting('Painting', 'رنگ ساز', Icons.format_paint),
  cleaning('Cleaning', 'صفائی', Icons.cleaning_services);

  const ServiceCategory(this.labelEn, this.labelUr, this.icon);
  final String labelEn;
  final String labelUr;
  final IconData icon;

  String label(bool isUrdu) => isUrdu ? labelUr : labelEn;
}

enum JobStatus { open, waiting, assigned, inProgress, completed, closed }

enum ResponseStatus { pending, selected, notSelected, closed }

enum AssignmentStatus { accepted, inProgress, workDone, completed }

@immutable
class WorkerProfile {
  const WorkerProfile({
    required this.id,
    required this.name,
    required this.category,
    required this.experienceYears,
    required this.education,
    required this.rating,
    required this.completedJobs,
    required this.skills,
    required this.serviceAreas,
    required this.availability,
    required this.isVerified,
    this.recentReview = 'Fast, neat switch repair and fair price. — Sara M.',
  });

  final String id;
  final String name;
  final ServiceCategory category;
  final int experienceYears;
  final String education;
  final double rating;
  final int completedJobs;
  final List<String> skills;
  final List<String> serviceAreas;
  final String availability;
  final bool isVerified;
  final String recentReview;
}

@immutable
class ServiceJob {
  const ServiceJob({
    required this.id,
    required this.referenceCode,
    required this.titleEn,
    required this.titleUr,
    required this.descriptionEn,
    required this.descriptionUr,
    required this.category,
    required this.approximateArea,
    required this.distanceKm,
    required this.budgetMinPkr,
    required this.budgetMaxPkr,
    required this.postedAgoEn,
    required this.postedAgoUr,
    required this.isUrgent,
    required this.customerName,
    required this.customerVerified,
    required this.status,
    required this.interestedCount,
    this.assignedWorkerName,
  });

  final String id;
  final String referenceCode;
  final String titleEn;
  final String titleUr;
  final String descriptionEn;
  final String descriptionUr;
  final ServiceCategory category;
  final String approximateArea;
  final double distanceKm;
  final int budgetMinPkr;
  final int budgetMaxPkr;
  final String postedAgoEn;
  final String postedAgoUr;
  final bool isUrgent;
  final String customerName;
  final bool customerVerified;
  final JobStatus status;
  final int interestedCount;
  final String? assignedWorkerName;

  String title(bool isUrdu) => isUrdu ? titleUr : titleEn;
  String description(bool isUrdu) => isUrdu ? descriptionUr : descriptionEn;
  String postedAgo(bool isUrdu) => isUrdu ? postedAgoUr : postedAgoEn;
  String get budgetLabel => budgetMinPkr == budgetMaxPkr
      ? 'Rs. $budgetMinPkr'
      : 'Rs. $budgetMinPkr – $budgetMaxPkr';

  ServiceJob copyWith({JobStatus? status, int? interestedCount, String? assignedWorkerName}) {
    return ServiceJob(
      id: id,
      referenceCode: referenceCode,
      titleEn: titleEn,
      titleUr: titleUr,
      descriptionEn: descriptionEn,
      descriptionUr: descriptionUr,
      category: category,
      approximateArea: approximateArea,
      distanceKm: distanceKm,
      budgetMinPkr: budgetMinPkr,
      budgetMaxPkr: budgetMaxPkr,
      postedAgoEn: postedAgoEn,
      postedAgoUr: postedAgoUr,
      isUrgent: isUrgent,
      customerName: customerName,
      customerVerified: customerVerified,
      status: status ?? this.status,
      interestedCount: interestedCount ?? this.interestedCount,
      assignedWorkerName: assignedWorkerName ?? this.assignedWorkerName,
    );
  }
}

@immutable
class SelectionRequestItem {
  const SelectionRequestItem({
    required this.id,
    required this.jobId,
    required this.serviceTitle,
    required this.customerName,
    required this.workerName,
    required this.approximateArea,
    required this.budgetLabel,
    required this.expiresInLabel,
    required this.note,
    this.isAccepted = false,
    this.isDeclined = false,
  });

  final String id;
  final String jobId;
  final String serviceTitle;
  final String customerName;
  final String workerName;
  final String approximateArea;
  final String budgetLabel;
  final String expiresInLabel;
  final String note;
  final bool isAccepted;
  final bool isDeclined;
}

@immutable
class ActiveAssignment {
  const ActiveAssignment({
    required this.id,
    required this.jobTitle,
    required this.customerName,
    required this.workerName,
    required this.area,
    required this.budgetLabel,
    required this.status,
  });

  final String id;
  final String jobTitle;
  final String customerName;
  final String workerName;
  final String area;
  final String budgetLabel;
  final AssignmentStatus status;

  ActiveAssignment copyWith({AssignmentStatus? status}) {
    return ActiveAssignment(
      id: id,
      jobTitle: jobTitle,
      customerName: customerName,
      workerName: workerName,
      area: area,
      budgetLabel: budgetLabel,
      status: status ?? this.status,
    );
  }
}

@immutable
class ChatMessageItem {
  const ChatMessageItem({
    required this.id,
    required this.senderName,
    required this.body,
    required this.timeLabel,
    required this.isMe,
  });

  final String id;
  final String senderName;
  final String body;
  final String timeLabel;
  final bool isMe;
}

@immutable
class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.timeLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String timeLabel;
  final bool isRead;

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      title: title,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}
