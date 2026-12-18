import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/community/domain/entities/community_post.dart';
import 'package:mommies_groub/features/community/domain/repositories/community_repository.dart';
import 'package:mommies_groub/features/community/presentation/cubit/community_cubit.dart';
import 'package:mommies_groub/features/community/presentation/cubit/community_state.dart';

class MockCommunityRepository extends Mock implements CommunityRepository {}

void main() {
  late MockCommunityRepository mockRepository;
  late CommunityCubit cubit;

  final sampleReply = PostReply(
    id: 'rep_1',
    authorId: 'spec_1',
    authorName: 'Dr. Mona El-Sayed',
    isSpecialist: true,
    specialistTitle: 'Speech Pathologist',
    body: 'Early intervention works wonders.',
    createdAt: DateTime.parse('2026-11-20 17:00:00'),
    helpfulVotes: 5,
    isMarkedHelpful: false,
  );

  final samplePost = CommunityPost(
    id: 'post_1',
    authorId: 'u_1',
    authorName: 'Nouran Kamal',
    isAnonymous: false,
    type: PostType.question,
    title: 'Toddler speech stimulation tips',
    body: 'What strategies helped your child speak earlier?',
    hashtags: const ['#SpeechDelay', '#Toddlers'],
    createdAt: DateTime.parse('2026-11-20 16:00:00'),
    likesCount: 10,
    isLikedByMe: false,
    status: PostSafetyStatus.published,
    replies: [sampleReply],
  );

  setUpAll(() {
    registerFallbackValue(PostType.question);
  });

  setUp(() {
    mockRepository = MockCommunityRepository();
    cubit = CommunityCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('CommunityCubit', () {
    test('initial state has empty posts and default filters', () {
      expect(cubit.state.status, CommunityStatus.initial);
      expect(cubit.state.posts, isEmpty);
      expect(cubit.state.selectedHashtag, 'All');
      expect(cubit.state.selectedType, isNull);
      expect(cubit.state.searchQuery, isEmpty);
    });

    test('loadPosts fetches community feed on success', () async {
      when(
        () => mockRepository.getPosts(
          hashtag: any(named: 'hashtag'),
          type: any(named: 'type'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Ok([samplePost]));

      await cubit.loadPosts();

      expect(cubit.state.status, CommunityStatus.success);
      expect(cubit.state.posts.length, 1);
      expect(cubit.state.posts.first.id, 'post_1');
    });

    test('filterByHashtag updates hashtag in state and reloads feed', () async {
      when(
        () => mockRepository.getPosts(
          hashtag: any(named: 'hashtag'),
          type: any(named: 'type'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Ok([samplePost]));

      cubit.filterByHashtag('#SpeechDelay');
      expect(cubit.state.selectedHashtag, '#SpeechDelay');

      verify(
        () => mockRepository.getPosts(
          hashtag: '#SpeechDelay',
          type: null,
          query: '',
        ),
      ).called(1);
    });

    test('toggleLike optimistically increments and syncs with repository', () async {
      when(
        () => mockRepository.getPosts(
          hashtag: any(named: 'hashtag'),
          type: any(named: 'type'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Ok([samplePost]));

      await cubit.loadPosts();
      expect(cubit.state.posts.first.likesCount, 10);
      expect(cubit.state.posts.first.isLikedByMe, isFalse);

      final updatedPost = samplePost.copyWith(likesCount: 11, isLikedByMe: true);
      when(() => mockRepository.toggleLikePost('post_1'))
          .thenAnswer((_) async => Ok(updatedPost));

      await cubit.toggleLike('post_1');

      expect(cubit.state.posts.first.likesCount, 11);
      expect(cubit.state.posts.first.isLikedByMe, isTrue);
    });

    test('addReply appends reply to post', () async {
      when(
        () => mockRepository.getPosts(
          hashtag: any(named: 'hashtag'),
          type: any(named: 'type'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => Ok([samplePost]));

      await cubit.loadPosts();

      final updatedWithReply = samplePost.copyWith(
        replies: [
          ...samplePost.replies,
          PostReply(
            id: 'rep_2',
            authorId: 'u_current_mother',
            authorName: 'Nour El-Din',
            body: 'Great advice!',
            createdAt: DateTime.now(),
          ),
        ],
      );

      when(
        () => mockRepository.addReply(
          postId: 'post_1',
          body: 'Great advice!',
          authorName: any(named: 'authorName'),
        ),
      ).thenAnswer((_) async => Ok(updatedWithReply));

      final success = await cubit.addReply('post_1', 'Great advice!');

      expect(success, isTrue);
      expect(cubit.state.posts.first.replies.length, 2);
    });

    test('createPost adds new post to state feed', () async {
      final newPost = CommunityPost(
        id: 'post_99',
        authorId: 'u_anon',
        authorName: 'Anonymous Mother',
        isAnonymous: true,
        type: PostType.question,
        title: 'New Anonymous Question',
        body: 'Question body text',
        hashtags: const ['#Toddlers'],
        createdAt: DateTime.now(),
      );

      when(
        () => mockRepository.createPost(
          title: any(named: 'title'),
          body: any(named: 'body'),
          type: any(named: 'type'),
          hashtags: any(named: 'hashtags'),
          isAnonymous: any(named: 'isAnonymous'),
          authorName: any(named: 'authorName'),
        ),
      ).thenAnswer((_) async => Ok(newPost));

      final result = await cubit.createPost(
        title: 'New Anonymous Question',
        body: 'Question body text',
        type: PostType.question,
        hashtags: ['#Toddlers'],
        isAnonymous: true,
        authorName: 'Nour El-Din',
      );

      expect(result, isNotNull);
      expect(result?.isAnonymous, isTrue);
      expect(cubit.state.posts.first.id, 'post_99');
    });
  });
}
