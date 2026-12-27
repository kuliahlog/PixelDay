// Run explicitly against a freshly seeded disposable database. See README.
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelday/api/rest.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'Go + MongoDB: two accounts, persistence, December stats and CRUD',
    () async {
      final env = Platform.environment;
      final testCA = env['TEST_CA_FILE'];
      if (testCA != null) {
        SecurityContext.defaultContext.setTrustedCertificates(testCA);
      }
      final dio = restClient(env['API_BASE_URL']!);
      addTearDown(() => dio.close(force: true));
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      SessionController client() => SessionController(
        authGateway: DioAuthGateway(dio),
        sessionStorage: SecureRestSessionStorage(dio.options.baseUrl),
      );
      final a = client();
      expect(
        await a.signIn('demo-a@pixelday.app', env['DEMO_PASSWORD_A']!),
        isTrue,
      );
      final store = JournalStore(DioJournalGateway(dio, a));
      await store.loadYear(2026);
      expect(store.loadState, JournalLoadState.ready);
      final december = store.entries.where(
        (e) => e.entryDate.startsWith('2026-12'),
      );
      expect(december.length, 5);
      expect(store.byDate('2026-12-04'), isNull);
      JournalDraft draft(String mood) => JournalDraft(
        entryDate: '2026-12-04',
        mood: mood,
        title: 'Uji REST',
        body: 'Catatan fiktif.',
        activity: 'Jalan',
        energy: 3,
      );
      final created = await store.create(draft('angry'));
      expect(created.status, MutationStatus.synced);
      final id = created.id!;
      final reopened = client();
      await reopened.restore();
      expect(reopened.isAuthenticated, isTrue);
      final gateway = DioJournalGateway(dio, reopened);
      store.startSession(gateway);
      await store.loadYear(2026);
      expect(store.byId(id)?.mood, 'angry');
      final previous = store.byId(id)!.updatedAt;
      expect(
        (await store.create(draft('happy'))).reason,
        JournalRejection.dateConflict,
      );
      expect(
        (await store.update(id, draft('happy'))).status,
        MutationStatus.synced,
      );
      final month = store.entries.where(
        (e) => e.entryDate.startsWith('2026-12'),
      );
      expect(month.length, 6);
      expect(month.where((e) => e.mood == 'happy').length, 3);
      expect(
        (await store.update(id, draft('sad'), version: previous)).reason,
        JournalRejection.entryChanged,
      );
      expect(store.byId(id)?.mood, 'happy');
      final b = client();
      expect(
        await b.signIn('demo-b@pixelday.app', env['DEMO_PASSWORD_B']!),
        isTrue,
      );
      final other = DioJournalGateway(dio, b);
      expect(await other.listYear(2026), isEmpty);
      await expectLater(other.remove(id), throwsA(JournalRejection.notFound));
      await expectLater(
        other.update(id, draft('tired')),
        throwsA(JournalRejection.notFound),
      );
      expect((await store.remove(id)).status, MutationStatus.synced);
      expect(
        store.entries.where((e) => e.entryDate.startsWith('2026-12')).length,
        5,
      );
      await b.signOut();
      await reopened.signOut();
      final signedOut = client();
      await signedOut.restore();
      expect(signedOut.isAuthenticated, isFalse);
    },
  );
}
