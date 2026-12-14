import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/taskly_models.dart';

abstract class TasklyRepository {
  Future<List<ServiceJob>> fetchJobs();
  Future<List<WorkerProfile>> fetchInterestedWorkers(String jobId);
  Future<List<WorkerRequestItem>> fetchWorkerRequests();
  Future<List<SelectionRequestItem>> fetchIncomingRequests();
  Future<List<ActiveAssignment>> fetchActiveAssignments();
  Future<List<ChatMessageItem>> fetchMessages(String assignmentId);
  Future<List<AppNotificationItem>> fetchNotifications();
}

/// Offline-ready mock repository uniting Islamabad demo data from all 3 team
/// members (Hamna 01–08, Saif 09–16b, Ali 17–22) for instant Android Studio runs.
class MockTasklyRepository implements TasklyRepository {
  @override
  Future<List<ServiceJob>> fetchJobs() async => const [
        ServiceJob(
          id: 'job-1',
          referenceCode: '#TSK-4812',
          titleEn: 'Home Electrical Switch Repair',
          titleUr: 'بجلی کے سوئچ کی مرمت',
          descriptionEn:
              'Need an experienced electrician to replace 3 kitchen switches and inspect the main breaker tripping under load.',
          descriptionUr:
              'کچن کے 3 سوئچ تبدیل کرنے اور مین بریکر کی خرابی چیک کرنے کے لیے تجربہ کار الیکٹریشن چاہیے۔',
          category: ServiceCategory.electrical,
          approximateArea: 'G-11 Markaz, Islamabad',
          distanceKm: 1.8,
          budgetMinPkr: 1500,
          budgetMaxPkr: 2000,
          postedAgoEn: '15m ago',
          postedAgoUr: '15 منٹ پہلے',
          isUrgent: true,
          customerName: 'Ayesha K.',
          customerVerified: true,
          status: JobStatus.open,
          interestedCount: 4,
        ),
        ServiceJob(
          id: 'job-2',
          referenceCode: '#TSK-4819',
          titleEn: 'AC Cooling & Gas Refill',
          titleUr: 'اے سی گیس ری فل اور سروس',
          descriptionEn:
              '1.5 ton inverter AC is blowing warm air. Needs full indoor wash and R32 gas pressure check.',
          descriptionUr:
              'ڈیڑھ ٹن انورٹر اے سی گرم ہوا دے رہا ہے۔ مکمل سروس اور گیس پریشر چیک کروانا ہے۔',
          category: ServiceCategory.acRepair,
          approximateArea: 'F-10/3, Islamabad',
          distanceKm: 2.9,
          budgetMinPkr: 3500,
          budgetMaxPkr: 4500,
          postedAgoEn: '42m ago',
          postedAgoUr: '42 منٹ پہلے',
          isUrgent: true,
          customerName: 'Usman R.',
          customerVerified: true,
          status: JobStatus.waiting,
          interestedCount: 3,
          assignedWorkerName: 'Ali Ahmed',
        ),
        ServiceJob(
          id: 'job-3',
          referenceCode: '#TSK-4824',
          titleEn: 'Kitchen Sink & Water Motor Pipe Fix',
          titleUr: 'کچن سنک اور پانی کی موٹر کی مرمت',
          descriptionEn:
              'Under-sink elbow joint is leaking and water motor check-valve needs replacement.',
          descriptionUr:
              'کچن سنک کے نیچے پائپ لیک کر رہا ہے اور پانی کی موٹر کا والو تبدیل کرنا ہے۔',
          category: ServiceCategory.plumbing,
          approximateArea: 'E-11/2, Islamabad',
          distanceKm: 3.4,
          budgetMinPkr: 1200,
          budgetMaxPkr: 1800,
          postedAgoEn: '2h ago',
          postedAgoUr: '2 گھنٹے پہلے',
          isUrgent: false,
          customerName: 'Sara M.',
          customerVerified: true,
          status: JobStatus.assigned,
          interestedCount: 2,
          assignedWorkerName: 'Bilal Khan',
        ),
        ServiceJob(
          id: 'job-4',
          referenceCode: '#TSK-4801',
          titleEn: 'Main Door Lock & Hinge Alignment',
          titleUr: 'مین دروازے کے تالے اور قبضے کی مرمت',
          descriptionEn:
              'Wooden entrance door rubs on the frame and needs a fresh deadbolt installed.',
          descriptionUr:
              'لکڑی کا مین دروازہ صحیح بند نہیں ہو رہا اور نیا تالا لگانا ہے۔',
          category: ServiceCategory.carpentry,
          approximateArea: 'G-10/4, Islamabad',
          distanceKm: 2.2,
          budgetMinPkr: 1800,
          budgetMaxPkr: 2200,
          postedAgoEn: 'Yesterday',
          postedAgoUr: 'کل',
          isUrgent: false,
          customerName: 'Hamza S.',
          customerVerified: true,
          status: JobStatus.completed,
          interestedCount: 3,
          assignedWorkerName: 'Tariq Mahmood',
        ),
      ];

  @override
  Future<List<WorkerProfile>> fetchInterestedWorkers(String jobId) async => const [
        WorkerProfile(
          id: 'w-1',
          name: 'Ali Ahmed',
          category: ServiceCategory.electrical,
          experienceYears: 5,
          education: 'DAE Electrical (TEVTA)',
          rating: 4.9,
          completedJobs: 120,
          skills: ['Wiring & DB Box', 'UPS / Inverter', 'Switch Repair', 'Safety Check'],
          serviceAreas: ['G-11', 'F-10', 'F-11', 'E-11'],
          availability: 'Available Today',
          isVerified: true,
          recentReview: 'Fast, neat switch repair and fair price. — Sara M.',
        ),
        WorkerProfile(
          id: 'w-2',
          name: 'Bilal Khan',
          category: ServiceCategory.electrical,
          experienceYears: 4,
          education: 'Certified Electrician',
          rating: 4.7,
          completedJobs: 85,
          skills: ['Fan Installation', 'Breaker Box', 'House Wiring'],
          serviceAreas: ['G-10', 'G-11', 'I-8'],
          availability: 'Available in 1 hr',
          isVerified: true,
          recentReview: 'Arrived on time and fixed our breaker issue cleanly. — Kamran A.',
        ),
        WorkerProfile(
          id: 'w-3',
          name: 'Tariq Mahmood',
          category: ServiceCategory.electrical,
          experienceYears: 8,
          education: 'Senior Technician',
          rating: 4.8,
          completedJobs: 210,
          skills: ['Solar & UPS', 'Full Rewiring', 'Earthing & Surge'],
          serviceAreas: ['F-8', 'F-10', 'G-11'],
          availability: 'Tomorrow Morning',
          isVerified: true,
          recentReview: 'Very thorough and explained the load balancing clearly. — Nadia Z.',
        ),
      ];

  @override
  Future<List<WorkerRequestItem>> fetchWorkerRequests() async => const [
        WorkerRequestItem(
          id: 'r-1',
          category: ServiceCategory.electrical,
          titleEn: 'Main DB Box & Switch Repair',
          titleUr: 'مین ڈی بی باکس اور سوئچ مرمت',
          areaEn: 'G-11 Markaz',
          areaUr: 'جی-11 مرکز',
          distanceKm: 1.8,
          budgetPkr: 2000,
          status: ResponseStatus.pending,
        ),
        WorkerRequestItem(
          id: 'r-2',
          category: ServiceCategory.acRepair,
          titleEn: '1.5 Ton Inverter AC Gas Refill',
          titleUr: 'انورٹر اے سی گیس ری فل',
          areaEn: 'F-10/3',
          areaUr: 'ایف-10/3',
          distanceKm: 2.9,
          budgetPkr: 4000,
          status: ResponseStatus.selected,
        ),
        WorkerRequestItem(
          id: 'r-3',
          category: ServiceCategory.plumbing,
          titleEn: 'Water Motor & Check Valve Replacement',
          titleUr: 'پانی کی موٹر اور والو تبدیلی',
          areaEn: 'E-11/2',
          areaUr: 'ای-11/2',
          distanceKm: 3.4,
          budgetPkr: 1500,
          status: ResponseStatus.notSelected,
        ),
        WorkerRequestItem(
          id: 'r-4',
          category: ServiceCategory.carpentry,
          titleEn: 'Bedroom Cupboard Hinge Fix',
          titleUr: 'بیڈروم الماری کے قبضے کی مرمت',
          areaEn: 'G-10/4',
          areaUr: 'جی-10/4',
          distanceKm: 2.1,
          budgetPkr: 1800,
          status: ResponseStatus.closed,
        ),
      ];

  @override
  Future<List<SelectionRequestItem>> fetchIncomingRequests() async => const [
        SelectionRequestItem(
          id: 'sr-1',
          jobId: 'job-1',
          serviceTitle: 'Home Electrical Switch Repair',
          customerName: 'Ayesha K.',
          workerName: 'Ali Ahmed',
          approximateArea: 'G-11 Markaz, Islamabad',
          budgetLabel: 'Rs. 1,500 – 2,000',
          expiresInLabel: '01:45:00 left',
          note: 'Please bring a tester and 3 standard 16A kitchen switches.',
          category: ServiceCategory.electrical,
          customerRating: 4.9,
          customerVerified: true,
        ),
        SelectionRequestItem(
          id: 'sr-2',
          jobId: 'job-2',
          serviceTitle: 'AC Cooling & Gas Refill',
          customerName: 'Usman R.',
          workerName: 'Ali Ahmed',
          approximateArea: 'F-10/3, Islamabad',
          budgetLabel: 'Rs. 3,500 – 4,500',
          expiresInLabel: '00:52:00 left',
          note: 'Available after 4 PM today. Outdoor unit is on the terrace.',
          category: ServiceCategory.acRepair,
          customerRating: 4.8,
          customerVerified: true,
        ),
      ];

  @override
  Future<List<ActiveAssignment>> fetchActiveAssignments() async => const [
        ActiveAssignment(
          id: 'asg-1',
          referenceCode: '#TSK-4812',
          jobTitle: 'Home Electrical Switch Repair',
          customerName: 'Ayesha K.',
          workerName: 'Ali Ahmed',
          area: 'G-11/3, Islamabad',
          budgetLabel: 'Rs. 1,800',
          status: AssignmentStatus.inProgress,
          category: ServiceCategory.electrical,
          scheduledLabel: 'Today, 4:00 PM',
          contactUnlocked: true,
          address: 'House 14, Street 22, G-11/3, Islamabad',
          customerPhone: '+92 300 5550192',
        ),
        ActiveAssignment(
          id: 'asg-2',
          referenceCode: '#TSK-4824',
          jobTitle: 'Kitchen Sink & Water Motor Pipe Fix',
          customerName: 'Sara M.',
          workerName: 'Bilal Khan',
          area: 'E-11/2, Islamabad',
          budgetLabel: 'Rs. 1,500',
          status: AssignmentStatus.accepted,
          category: ServiceCategory.plumbing,
          scheduledLabel: 'Tomorrow, 11:00 AM',
          contactUnlocked: true,
          address: 'Apartment 4B, Main Double Road, E-11/2',
          customerPhone: '+92 321 5550841',
        ),
      ];

  @override
  Future<List<ChatMessageItem>> fetchMessages(String assignmentId) async => const [
        ChatMessageItem(
          id: 'm-1',
          senderName: 'Ayesha K.',
          body: 'Assalam o Alaikum! Can you arrive by 4 PM today?',
          timeLabel: '10:15 AM',
          isMe: false,
        ),
        ChatMessageItem(
          id: 'm-2',
          senderName: 'Ali Ahmed',
          body: 'Walaikum Assalam, yes I will reach G-11/3 with the switches by 4 PM.',
          timeLabel: '10:18 AM',
          isMe: true,
        ),
      ];

  @override
  Future<List<AppNotificationItem>> fetchNotifications() async => const [
        AppNotificationItem(
          id: 'n-1',
          title: 'Ali Ahmed showed interest in your Electrical Switch Repair job.',
          timeLabel: '12m ago',
        ),
        AppNotificationItem(
          id: 'n-2',
          title: 'Job #TSK-4812 confirmed — contact details are now unlocked.',
          timeLabel: '1h ago',
        ),
        AppNotificationItem(
          id: 'n-3',
          title: 'Rate your completed carpentry job (#TSK-4801).',
          timeLabel: 'Yesterday',
          isRead: true,
        ),
      ];
}

/// Live HTTP repository connecting to the FastAPI + Neon PostgreSQL backend.
class HttpTasklyRepository extends MockTasklyRepository {
  HttpTasklyRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<ServiceJob>> fetchJobs() async {
    try {
      final res = await _client
          .get(Uri.parse('${ApiConfig.baseUrl}/api/v1/jobs'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as List<dynamic>;
        if (decoded.isEmpty) return super.fetchJobs();
        return decoded.map((raw) {
          final m = raw as Map<String, dynamic>;
          return ServiceJob(
            id: m['id'].toString(),
            referenceCode: '#TSK-${m['id'].toString().substring(0, 4).toUpperCase()}',
            titleEn: (m['title'] ?? 'Service Job').toString(),
            titleUr: (m['title'] ?? 'سروس کام').toString(),
            descriptionEn: (m['description'] ?? '').toString(),
            descriptionUr: (m['description'] ?? '').toString(),
            category: ServiceCategory.electrical,
            approximateArea: (m['approximate_area'] ?? 'Islamabad').toString(),
            distanceKm: 2.0,
            budgetMinPkr: (m['budget_min_pkr'] as num?)?.toInt() ?? 1500,
            budgetMaxPkr: (m['budget_max_pkr'] as num?)?.toInt() ?? 2500,
            postedAgoEn: 'Live',
            postedAgoUr: 'ابھی',
            isUrgent: m['is_urgent'] == true,
            customerName: 'Customer',
            customerVerified: true,
            status: JobStatus.open,
            interestedCount: 1,
          );
        }).toList();
      }
    } catch (_) {
      // Graceful fallback to offline Islamabad demo data if API is unreachable.
    }
    return super.fetchJobs();
  }
}
