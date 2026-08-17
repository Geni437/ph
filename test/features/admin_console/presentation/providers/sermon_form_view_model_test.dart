import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_sermons_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/sermon_form_view_model.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';

import '../../../live_church/fakes/fake_live_church_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a sermon and re-fetches adminSermonsProvider',
    (tester) async {
      final fakeRepository = FakeLiveChurchRepository();
      final container = ProviderContainer(
        overrides: [
          liveChurchRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminSermonsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(sermonFormViewModelProvider.notifier)
          .save(data: {'title': 'New Sermon'});

      expect(
        container.read(sermonFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(sermonFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['title'], 'New Sermon');
      expect(container.read(adminSermonsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing sermon', (tester) async {
    final fakeRepository = FakeLiveChurchRepository();
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(sermonFormViewModelProvider.notifier)
        .save(id: 's1', data: {'title': 'Edited Title'});

    expect(fakeRepository.lastSaveArgs?.id, 's1');
    expect(fakeRepository.lastSaveArgs?.data['title'], 'Edited Title');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeLiveChurchRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(sermonFormViewModelProvider.notifier)
        .save(data: {'title': 'New Sermon'});

    expect(
      container.read(sermonFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
