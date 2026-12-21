import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskly_mobile/main.dart';
import 'package:taskly_mobile/src/features/onboarding/onboarding_screens.dart';
import 'package:taskly_mobile/src/models/taskly_models.dart';
import 'package:taskly_mobile/src/services/http_taskly_repository.dart';

void main() {
  testWidgets('Taskly starts and opens the existing language screen',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TasklyApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageSelectionScreen), findsOneWidget);
  });

  test('live mode keeps empty data empty and surfaces API failures', () async {
    var fail = false;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/auth/otp/verify') {
        return http.Response(
            '{"user":{"id":"tester"},"access_token":"session"}', 200);
      }
      expect(request.url.path, '/api/v1/jobs/my');
      expect(request.url.queryParameters['client_id'], 'tester');
      expect(request.headers['authorization'], 'Bearer session');
      return fail
          ? http.Response('{"detail":"Database unavailable."}', 503)
          : http.Response('{"jobs":[]}', 200);
    });
    final repo = HttpTasklyRepository(
        client: client, baseUrl: 'https://taskly.example/');
    addTearDown(repo.close);
    await repo.signIn('+923000000001', '1234', UserRole.client);
    expect(await repo.fetchJobs(), isEmpty);
    fail = true;
    await expectLater(repo.fetchJobs(), throwsA(isA<TasklyApiException>()));
  });
}
