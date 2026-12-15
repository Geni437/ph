import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/live_service_providers.dart';
import 'package:kingdom_platform/features/testimonies/data/repositories/testimonies_repository_impl.dart';
import 'package:kingdom_platform/features/testimonies/presentation/providers/testimonies_providers.dart';

import '../fakes/fake_testimonies_repository.dart';

class _User extends Notifier<String?> {
  @override
  String? build() => 'member-a';

  void set(String? id) => state = id;
}

final NotifierProvider<_User, String?> _user = NotifierProvider<_User, String?>(_User.new);

void main() {
  // The member's own reaction comes from the session, so a different member
  // (or nobody) must not see the last member's highlights.
  test('testimonies reload when the signed-in member changes', () async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        testimoniesRepositoryProvider.overrideWithValue(repo),
        signedInUserIdProvider.overrideWith((ref) => ref.watch(_user)),
      ],
    );
    addTearDown(container.dispose);
    final ProviderSubscription<Object?> feed = container.listen(publishedTestimoniesProvider, (_, _) {});
    final ProviderSubscription<Object?> detail = container.listen(testimonyDetailProvider('t1'), (_, _) {});
    addTearDown(feed.close);
    addTearDown(detail.close);
    await container.read(publishedTestimoniesProvider.future);
    await container.read(testimonyDetailProvider('t1').future);
    final int before = repo.reads.length;

    container.read(_user.notifier).set(null);
    await container.read(publishedTestimoniesProvider.future);
    await container.read(testimonyDetailProvider('t1').future);

    expect(repo.reads.sublist(before), containsAll(['published', 'testimony:t1']));
  });
}
