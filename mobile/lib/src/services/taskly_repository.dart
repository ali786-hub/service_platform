import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/taskly_models.dart';

/// Repository abstraction so the Flutter app runs immediately on mock data
/// and swaps cleanly to the FastAPI + Neon PostgreSQL backend via [ApiConfig].
abstract class TasklyRepository {
  Future<List<ServiceJob>> fetchJobs();
  Future<List<WorkerProfile>> fetchInterestedWorkers(String jobId);
  Future<List<SelectionRequestItem>> fetchIncomingRequests();
  Future<List<ActiveAssignment>> fetchActiveAssignments();
  Future<List<ChatMessageItem>> fetchMessages(String assignmentId);
  Future<List<AppNotificationItem>> fetchNotifications();
}

class MockTasklyRepository implements TasklyRepository {
  @override
  Future<List<ServiceJob>> fetchJobs() async => const [
        ServiceJob(
          id: 'job-1',
          referenceCode: 'TSK-4821',
          titleEn: 'Electrical Repair',
          titleUr: 'بجلی کی مرمت',
          descriptionEn: 'Fix a faulty switch and check wiring in main room.',
          descriptionUr: 'خراب سوئچ اور وائرنگ چیک کرنی ہے۔ آج یا کل آنا ہوگا۔',
          category: ServiceCategory.electrical,
          approximateArea: 'G-11 Islamabad',
          distanceKm: 2.4,
          budgetMinPkr: 2000,
          budgetMaxPkr: 3500,
          postedAgoEn: 'Posted 12 min ago',
          postedAgoUr: '12 منٹ پہلے',
          isUrgent: true,
          customerName: 'Ayesha K.',
          customerVerified: true,
          status: JobStatus.open,
          interestedCount: 3,
        ),
        ServiceJob(
          id: 'job-2',
          referenceCode: 'TSK-4819',
          titleEn: 'AC Service & Gas Refill',
          titleUr: 'اے سی سروس اور گیس ریفل',
          descriptionEn: '1.5 ton split AC cooling low; needs service and gas check.',
          descriptionUr: 'اے سی کی کولنگ کم ہے، سروس اور گیس چیک کروانی ہے۔',
          category: ServiceCategory.acRepair,
          approximateArea: 'G-11 Islamabad',
          distanceKm: 1.8,
          budgetMinPkr: 3500,
          budgetMaxPkr: 3500,
          postedAgoEn: 'Posted 1 hr ago',
          postedAgoUr: '1 گھنٹہ پہلے',
          isUrgent: false,
          customerName: 'Ayesha K.',
          customerVerified: true,
          status: JobStatus.waiting,
          interestedCount: 2,
          assignedWorkerName: 'Kamran A.',
        ),
        ServiceJob(
          id: 'job-3',
          referenceCode: 'TSK-4795',
          titleEn: 'Kitchen Sink Leak Fix',
          titleUr: 'کچن سنک لیکج کی مرمت',
          descriptionEn: 'Pipe under kitchen sink is dripping steadily.',
          descriptionUr: 'کچن سنک کے نیچے پائپ سے پانی ٹپک رہا ہے۔',
          category: ServiceCategory.plumbing,
          approximateArea: 'G-11 Islamabad',
          distanceKm: 3.1,
          budgetMinPkr: 1500,
          budgetMaxPkr: 1500,
          postedAgoEn: 'Posted yesterday',
          postedAgoUr: 'کل پوسٹ کیا گیا',
          isUrgent: false,
          customerName: 'Ayesha K.',
          customerVerified: true,
          status: JobStatus.inProgress,
          interestedCount: 4,
          assignedWorkerName: 'Tariq M. (Plumber)',
        ),
      ];

  @override
  Future<List<WorkerProfile>> fetchInterestedWorkers(String jobId) async => const [
        WorkerProfile(
          id: 'worker-ali',
          name: 'Ali Ahmed',
          category: ServiceCategory.electrical,
          experienceYears: 3,
          education: 'Matric',
          rating: 4.9,
          completedJobs: 36,
          skills: ['Wiring', 'Switch Repair', 'Installation'],
          serviceAreas: ['G-11', 'F-11', 'G-10 Islamabad'],
          availability: 'This Week',
          isVerified: true,
          recentReview: 'Fast, neat switch repair and fair price. — Sara M.',
        ),
        WorkerProfile(
          id: 'worker-bilal',
          name: 'Bilal Khan',
          category: ServiceCategory.electrical,
          experienceYears: 5,
          education: 'F.Sc',
          rating: 4.7,
          completedJobs: 52,
          skills: ['Breaker Box', 'Wiring', 'UPS Setup'],
          serviceAreas: ['G-11', 'E-11', 'F-10 Islamabad'],
          availability: 'Today',
          isVerified: true,
          recentReview: 'Very professional and punctual. — Hamza R.',
        ),
        WorkerProfile(
          id: 'worker-usman',
          name: 'Usman Tariq',
          category: ServiceCategory.electrical,
          experienceYears: 2,
          education: 'Matric',
          rating: 4.6,
          completedJobs: 19,
          skills: ['Switch Repair', 'Fan Fitting'],
          serviceAreas: ['G-11', 'G-13 Islamabad'],
          availability: 'Tomorrow',
          isVerified: false,
          recentReview: 'Clean work and polite attitude. — Nadia S.',
        ),
      ];

  @override
  Future<List<SelectionRequestItem>> fetchIncomingRequests() async => const [
        SelectionRequestItem(
          id: 'req-1',
          jobId: 'job-1',
          serviceTitle: 'Electrical Repair',
          customerName: 'Ayesha K.',
          workerName: 'Ali Ahmed',
          approximateArea: 'G-11 Islamabad',
          budgetLabel: 'Rs. 2,000 – 3,500',
          expiresInLabel: 'Expires in 24 hours',
          note: 'Customer wants to hire you',
        ),
      ];

  @override
  Future<List<ActiveAssignment>> fetchActiveAssignments() async => const [
        ActiveAssignment(
          id: 'asg-1',
          jobTitle: 'Electrical Repair',
          customerName: 'Ayesha K.',
          workerName: 'Ali Ahmed',
          area: 'G-11 Islamabad',
          budgetLabel: 'Rs. 2,000 – 3,500',
          status: AssignmentStatus.inProgress,
        ),
      ];

  @override
  Future<List<ChatMessageItem>> fetchMessages(String assignmentId) async => const [
        ChatMessageItem(
          id: 'm1',
          senderName: 'Ali Ahmed',
          body: 'Assalam-o-Alaikum! I accepted your request and can arrive at 4:00 PM.',
          timeLabel: '3:12 PM',
          isMe: false,
        ),
        ChatMessageItem(
          id: 'm2',
          senderName: 'Ayesha K.',
          body: 'Walaikum Assalam, 4:00 PM works great. Sharing the switch photo.',
          timeLabel: '3:14 PM',
          isMe: true,
        ),
        ChatMessageItem(
          id: 'm3',
          senderName: 'Ali Ahmed',
          body: 'Got it, I will bring the replacement switch.',
          timeLabel: '3:15 PM',
          isMe: false,
        ),
      ];

  @override
  Future<List<AppNotificationItem>> fetchNotifications() async => const [
        AppNotificationItem(
          id: 'n1',
          title: 'Ali Ahmed accepted your Electrical Repair request',
          timeLabel: '5 min ago',
          isRead: false,
        ),
        AppNotificationItem(
          id: 'n2',
          title: '3 workers showed interest in Electrical Repair',
          timeLabel: '18 min ago',
          isRead: false,
        ),
      ];
}

class HttpTasklyRepository extends MockTasklyRepository {
  HttpTasklyRepository({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<bool> checkHealth() async {
    final uri = Uri.parse('${ApiConfig.baseUrl.replaceFirst('/api/v1', '')}/health');
    final resp = await _client.get(uri);
    if (resp.statusCode != 200) return false;
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return data['status'] == 'ok';
  }
}
