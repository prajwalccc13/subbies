// =============================================================================
// test/account_sync_test.dart — NOBODY LOSES THEIR DATA
// =============================================================================


import 'package:flutter_test/flutter_test.dart';

import 'package:subbies/models/subscription.dart';
import 'package:subbies/services/account_sync.dart';
import 'package:subbies/state/subscriptions_controller.dart';
   import 'package:subbies/data/in_memory_subscription_repository.dart';

// import 'fakes/fake_repositories.dart';

Subscription sub(String id) => Subscription(
      id: id,
      name: 'Sub $id',
      priceCents: 1000,
      cycle: BillingCycle.monthly,
      category: SubscriptionCategory.other,
      startDate: DateTime(2026, 1, 1),
    );

void main() {
  // Helper: builds the pieces, with a fake "cloud" for the signed-in user.
  (AccountSync, SubscriptionsController) build({
    required InMemorySubscriptionRepository local,
    required InMemorySubscriptionRepository cloud,
  }) {
    final subscriptions = SubscriptionsController(local);
    final sync = AccountSync(
      subscriptions: subscriptions,
      localRepository: local,
      cloudRepositoryFor: (userId) => cloud,
    );
    return (sync, subscriptions);
  }

  test('signed out: shows what is stored on the phone', () async {
    final local = InMemorySubscriptionRepository([sub('a')]);
    final (sync, subscriptions) =
        build(local: local, cloud: InMemorySubscriptionRepository());

    await sync.handleUserChanged(null);

    expect(subscriptions.isLoading, isFalse);
    expect(subscriptions.subscriptions.map((s) => s.id), ['a']);
  });

  test('signing in moves phone data into the account', () async {
    final local = InMemorySubscriptionRepository([sub('a'), sub('b')]);
    final cloud = InMemorySubscriptionRepository([sub('c')]);
    final (sync, subscriptions) = build(local: local, cloud: cloud);

    await sync.handleUserChanged(null);
    await sync.handleUserChanged('user-1');

    expect(await cloud.fetchAll(), hasLength(3)); // a, b and c
    expect(await local.fetchAll(), isEmpty); // Moved, not copied
    expect(subscriptions.subscriptions, hasLength(3)); // Screen shows cloud
  });

  test('an interrupted move can be repeated without duplicates', () async {
    // 'a' already reached the cloud last time, but the phone copy wasn't
    // deleted yet (the app closed halfway, say).
    final local = InMemorySubscriptionRepository([sub('a')]);
    final cloud = InMemorySubscriptionRepository([sub('a')]);
    final (sync, _) = build(local: local, cloud: cloud);

    await sync.handleUserChanged('user-1');

    expect(await cloud.fetchAll(), hasLength(1)); // Still one, not two
    expect(await local.fetchAll(), isEmpty);
  });

  test('signing out switches back to the phone', () async {
    final local = InMemorySubscriptionRepository([sub('a')]);
    final cloud = InMemorySubscriptionRepository();
    final (sync, subscriptions) = build(local: local, cloud: cloud);

    await sync.handleUserChanged('user-1');
    await sync.handleUserChanged(null);

    // The data moved into the account, so the phone list is now empty,
    // exactly what the sign-out dialog promises.
    expect(subscriptions.subscriptions, isEmpty);
    expect(await cloud.fetchAll(), hasLength(1)); // Safe in the account
  });

  group('demo mode', () {
    test('entering shows sample data; real data is untouched', () async {
      final local = InMemorySubscriptionRepository([sub('a')]);
      final (sync, subscriptions) =
          build(local: local, cloud: InMemorySubscriptionRepository());
      await sync.handleUserChanged(null);

      await sync.enterDemo();

      expect(sync.isDemo, isTrue);
      expect(subscriptions.subscriptions.length, greaterThan(1));
      expect(await local.fetchAll(), hasLength(1)); // Still just 'a'
    });

    test('changes in the demo are never saved', () async {
      final local = InMemorySubscriptionRepository([sub('a')]);
      final (sync, subscriptions) =
          build(local: local, cloud: InMemorySubscriptionRepository());
      await sync.handleUserChanged(null);
      await sync.enterDemo();

      await subscriptions.save(sub('added-in-demo'));
      await sync.exitDemo();

      expect(subscriptions.subscriptions.map((s) => s.id), ['a']);
    });

    test('signing in during the demo takes effect when it ends', () async {
      final local = InMemorySubscriptionRepository([sub('a')]);
      final cloud = InMemorySubscriptionRepository([sub('b')]);
      final (sync, subscriptions) = build(local: local, cloud: cloud);
      await sync.handleUserChanged(null);
      await sync.enterDemo();

      await sync.handleUserChanged('user-1'); // Signs in mid-demo
      expect(sync.isDemo, isTrue); // Still in the demo
      await sync.exitDemo();

      // Real data is back: phone data moved into the account, as always.
      expect(subscriptions.subscriptions, hasLength(2));
      expect(await local.fetchAll(), isEmpty);
    });
  });

  group('migration edge cases', () {
    test('preserves paused and trial flags when migrating to cloud', () async {
      final pausedSub = Subscription(
        id: 'p1',
        name: 'Paused Gym',
        priceCents: 4500,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.health,
        startDate: DateTime(2026, 1, 1),
        isPaused: true,
      );
      final trialSub = Subscription(
        id: 't1',
        name: 'Trial App',
        priceCents: 999,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.productivity,
        startDate: DateTime(2026, 12, 10),
        isFreeTrial: true,
      );
      final local = InMemorySubscriptionRepository([pausedSub, trialSub]);
      final cloud = InMemorySubscriptionRepository();
      final (sync, _) = build(local: local, cloud: cloud);

      await sync.handleUserChanged('user-1');

      final migrated = await cloud.fetchAll();
      expect(migrated, hasLength(2));
      expect(migrated.firstWhere((s) => s.id == 'p1').isPaused, isTrue);
      expect(migrated.firstWhere((s) => s.id == 't1').isFreeTrial, isTrue);
      expect(await local.fetchAll(), isEmpty);
    });

    test('partial failure marks migration pending and succeeds on retry', () async {
      final local = InMemorySubscriptionRepository([sub('a'), sub('b')]);
      final cloud = _FlakyRepository(failOnUpsertCount: 2);
      final subscriptions = SubscriptionsController(local);
      final sync = AccountSync(
        subscriptions: subscriptions,
        localRepository: local,
        cloudRepositoryFor: (_) => cloud,
      );

      await sync.handleUserChanged('user-1');

      // Second upsert failed: local items are preserved for retry.
      expect(sync.hasPendingMigration, isTrue);
      expect(await local.fetchAll(), hasLength(2));

      // Retrying succeeds without duplicating 'a'.
      await sync.retryPendingMigration();
      expect(sync.hasPendingMigration, isFalse);
      expect(await local.fetchAll(), isEmpty);
      expect((await cloud.fetchAll()).map((s) => s.id), unorderedEquals(['a', 'b']));
    });
  });
}

class _FlakyRepository extends InMemorySubscriptionRepository {
  _FlakyRepository({required this.failOnUpsertCount});

  final int failOnUpsertCount;
  int _upserts = 0;

  @override
  Future<void> upsert(Subscription subscription) async {
    _upserts++;
    if (_upserts == failOnUpsertCount) {
      throw Exception('Transient network error');
    }
    return super.upsert(subscription);
  }
}