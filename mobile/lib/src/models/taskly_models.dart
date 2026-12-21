import 'package:flutter/material.dart';

enum UserRole { client, provider }

enum ServiceCategory {
  electrical(
    'Electrical Repair',
    'بجلی کی مرمت',
    Icons.bolt,
    subtitleEn: 'Wiring & UPS',
    subtitleUr: 'وائرنگ اور یو پی ایس',
    startingRatePkr: 1500,
    badge: 'TOP RATED',
    avgRating: 4.9,
    imageAsset: 'assets/images/electrician.jpg',
    quickTitles: ['Switch Repair', 'Fan Installation', 'UPS Wiring'],
  ),
  plumbing(
    'Plumbing',
    'پلمبنگ',
    Icons.plumbing,
    subtitleEn: 'Pipes & Motors',
    subtitleUr: 'پائپ اور موٹر',
    startingRatePkr: 1200,
    badge: 'FAST',
    avgRating: 4.8,
    imageAsset: 'assets/images/plumber.jpg',
    quickTitles: ['Tap Leakage', 'Motor Fitting', 'Geyser Repair'],
  ),
  acRepair(
    'AC Repair',
    'اے سی مرمت',
    Icons.ac_unit,
    subtitleEn: 'Gas & Service',
    subtitleUr: 'سروس اور گیس',
    startingRatePkr: 2500,
    badge: 'POPULAR',
    avgRating: 4.8,
    imageAsset: 'assets/images/ac.jpg',
    quickTitles: ['AC Gas Refill', 'AC Deep Service', 'AC Installation'],
  ),
  carpentry(
    'Carpentry',
    'بڑھئی',
    Icons.handyman,
    subtitleEn: 'Doors & Locks',
    subtitleUr: 'دروازے اور تالے',
    startingRatePkr: 1800,
    badge: 'VERIFIED',
    avgRating: 4.7,
    imageAsset: 'assets/images/carpenter.jpg',
    quickTitles: ['Door Lock Fix', 'Cupboard Repair', 'Furniture Assembly'],
  ),
  painting(
    'Painting',
    'رنگ ساز',
    Icons.format_paint,
    subtitleEn: 'Walls & Polish',
    subtitleUr: 'رنگ و روغن',
    startingRatePkr: 3000,
    badge: 'PRO',
    avgRating: 4.9,
    imageAsset: 'assets/images/painter.jpg',
    quickTitles: ['Wall Painting', 'Ceiling Polish', 'Touch-up'],
  ),
  cleaning(
    'Cleaning',
    'صفائی',
    Icons.cleaning_services,
    subtitleEn: 'Home & Tank',
    subtitleUr: 'گھر اور ٹینک',
    startingRatePkr: 1400,
    badge: 'CLEAN',
    avgRating: 4.6,
    imageAsset: 'assets/images/plumber.jpg',
    quickTitles: ['Water Tank Cleaning', 'Deep House Clean', 'Sofa Cleaning'],
  );

  const ServiceCategory(
    this.labelEn,
    this.labelUr,
    this.icon, {
    required this.subtitleEn,
    required this.subtitleUr,
    required this.startingRatePkr,
    required this.badge,
    required this.avgRating,
    required this.imageAsset,
    required this.quickTitles,
  });

  final String labelEn;
  final String labelUr;
  final IconData icon;
  final String subtitleEn;
  final String subtitleUr;
  final int startingRatePkr;
  final String badge;
  final double avgRating;
  final String imageAsset;
  final List<String> quickTitles;

  String label(bool isUrdu) => isUrdu ? labelUr : labelEn;
  String subtitle(bool isUrdu) => isUrdu ? subtitleUr : subtitleEn;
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
    this.photoName,
    this.urgencyLabelEn = 'Today',
    this.urgencyLabelUr = 'آج',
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
  final String? photoName;
  final String urgencyLabelEn;
  final String urgencyLabelUr;

  String title(bool isUrdu) => isUrdu ? titleUr : titleEn;
  String description(bool isUrdu) => isUrdu ? descriptionUr : descriptionEn;
  String postedAgo(bool isUrdu) => isUrdu ? postedAgoUr : postedAgoEn;
  String urgency(bool isUrdu) => isUrdu ? urgencyLabelUr : urgencyLabelEn;
  String get budgetLabel => budgetMinPkr == budgetMaxPkr
      ? 'Rs. $budgetMinPkr'
      : 'Rs. $budgetMinPkr – $budgetMaxPkr';

  ServiceJob copyWith({
    JobStatus? status,
    int? interestedCount,
    String? assignedWorkerName,
  }) {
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
      photoName: photoName,
      urgencyLabelEn: urgencyLabelEn,
      urgencyLabelUr: urgencyLabelUr,
    );
  }
}

/// Screen 09: Worker's submitted interest requests.
@immutable
class WorkerRequestItem {
  const WorkerRequestItem({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleUr,
    required this.areaEn,
    required this.areaUr,
    required this.distanceKm,
    required this.budgetPkr,
    required this.status,
  });

  final String id;
  final ServiceCategory category;
  final String titleEn;
  final String titleUr;
  final String areaEn;
  final String areaUr;
  final double distanceKm;
  final int budgetPkr;
  final ResponseStatus status;

  String title(bool isUrdu) => isUrdu ? titleUr : titleEn;
  String area(bool isUrdu) => isUrdu ? areaUr : areaEn;
}

/// Screen 10: Customer selection / hiring offer sent to a worker.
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
    this.category = ServiceCategory.electrical,
    this.customerRating = 4.9,
    this.customerVerified = true,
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
  final ServiceCategory category;
  final double customerRating;
  final bool customerVerified;
  final bool isAccepted;
  final bool isDeclined;

  SelectionRequestItem copyWith({bool? isAccepted, bool? isDeclined}) {
    return SelectionRequestItem(
      id: id,
      jobId: jobId,
      serviceTitle: serviceTitle,
      customerName: customerName,
      workerName: workerName,
      approximateArea: approximateArea,
      budgetLabel: budgetLabel,
      expiresInLabel: expiresInLabel,
      note: note,
      category: category,
      customerRating: customerRating,
      customerVerified: customerVerified,
      isAccepted: isAccepted ?? this.isAccepted,
      isDeclined: isDeclined ?? this.isDeclined,
    );
  }
}

/// Screens 11 & 12: Confirmed active work assignment.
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
    this.referenceCode = '#TSK-4812',
    this.jobId,
    this.category = ServiceCategory.electrical,
    this.scheduledLabel = 'Today, 4:00 PM',
    this.contactUnlocked = true,
    this.address = 'House 14, Street 22, G-11/3, Islamabad',
    this.customerPhone = '+92 300 5550192',
    this.completionPhotoName,
  });

  final String id;
  final String jobTitle;
  final String customerName;
  final String workerName;
  final String area;
  final String budgetLabel;
  final AssignmentStatus status;
  final String referenceCode;
  final String? jobId;
  final ServiceCategory category;
  final String scheduledLabel;
  final bool contactUnlocked;
  final String address;
  final String customerPhone;
  final String? completionPhotoName;

  ActiveAssignment copyWith({
    AssignmentStatus? status,
    String? completionPhotoName,
  }) {
    return ActiveAssignment(
      id: id,
      jobTitle: jobTitle,
      customerName: customerName,
      workerName: workerName,
      area: area,
      budgetLabel: budgetLabel,
      status: status ?? this.status,
      referenceCode: referenceCode,
      jobId: jobId,
      category: category,
      scheduledLabel: scheduledLabel,
      contactUnlocked: contactUnlocked,
      address: address,
      customerPhone: customerPhone,
      completionPhotoName: completionPhotoName ?? this.completionPhotoName,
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
