import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:subbies/data/local_subscription_repository.dart';
import 'package:subbies/models/subscription.dart';

Subscription _sub(String id, {String? name, bool isPaused = false}) =>
    Subscription(
      id: id,
      name: name ?? 'Sub $id',
      priceCents: 999,
      cycle: BillingCycle.monthly,
      category: SubscriptionCategory.entertainment,
      startDate: DateTime(2026, 1, 15),
      isPaused: isPaused,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('upsert and delete persist to SharedPreferences', () async {
    final repo = LocalSubscriptionRepository();
    await repo.upsert(_sub('a'));
    await repo.upsert(_sub('b', isPaused: true));

    expect((await repo.fetchAll()).map((s) => s.id), ['a', 'b']);

    await repo.delete('a');

    // Verify with a fresh repository instance that deletion actually persisted.
    final freshRepo = LocalSubscriptionRepository();
    final remaining = await freshRepo.fetchAll();
    expect(remaining.map((s) => s.id), ['b']);
    expect(remaining.first.isPaused, isTrue);
  });

  test('watchAll emits initial items and subsequent updates cleanly', () async {
    final repo = LocalSubscriptionRepository();
    await repo.upsert(_sub('a'));

    final emissions = <List<String>>[];
    final sub = repo.watchAll().listen(
      (list) => emissions.add(list.map((s) => s.id).toList()),
    );

    await Future<void>.delayed(Duration.zero);
    await repo.upsert(_sub('b'));
    await repo.delete('a');
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(emissions, [
      ['a'],
      ['a', 'b'],
      ['b'],
    ]);
  });
}
