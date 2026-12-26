// ignore_for_file: lines_longer_than_80_chars

import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/models/async_mime_source.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_mime_source.dart';

enum _Notification { arrived, vanished, flagsUpdated, cacheInvalidated }

class _RecordingSubscriber implements MimeSourceSubscriber {
  int arrivedCount = 0;
  int vanishedCount = 0;
  int flagsUpdatedCount = 0;
  int cacheInvalidatedCount = 0;
  final List<MimeMessage> arrivedMessages = <MimeMessage>[];
  final List<MimeMessage> vanishedMessages = <MimeMessage>[];
  final List<MimeMessage> flagsUpdatedMessages = <MimeMessage>[];

  @override
  void onMailArrived(
    MimeMessage mime,
    AsyncMimeSource source, {
    int index = 0,
  }) {
    arrivedCount++;
    arrivedMessages.add(mime);
  }

  @override
  void onMailVanished(MimeMessage mime, AsyncMimeSource source) {
    vanishedCount++;
    vanishedMessages.add(mime);
  }

  @override
  void onMailFlagsUpdated(MimeMessage mime, AsyncMimeSource source) {
    flagsUpdatedCount++;
    flagsUpdatedMessages.add(mime);
  }

  @override
  void onMailCacheInvalidated(AsyncMimeSource source) {
    cacheInvalidatedCount++;
  }
}

class _RemovingSubscriber implements MimeSourceSubscriber {
  _RemovingSubscriber(this._source, this._removeOn);

  final AsyncMimeSource _source;
  final _Notification _removeOn;
  int arrivedCount = 0;
  int vanishedCount = 0;
  int flagsUpdatedCount = 0;
  int cacheInvalidatedCount = 0;

  void _remove() => _source.removeSubscriber(this);

  @override
  void onMailArrived(
    MimeMessage mime,
    AsyncMimeSource source, {
    int index = 0,
  }) {
    arrivedCount++;
    if (_removeOn == _Notification.arrived) {
      _remove();
    }
  }

  @override
  void onMailVanished(MimeMessage mime, AsyncMimeSource source) {
    vanishedCount++;
    if (_removeOn == _Notification.vanished) {
      _remove();
    }
  }

  @override
  void onMailFlagsUpdated(MimeMessage mime, AsyncMimeSource source) {
    flagsUpdatedCount++;
    if (_removeOn == _Notification.flagsUpdated) {
      _remove();
    }
  }

  @override
  void onMailCacheInvalidated(AsyncMimeSource source) {
    cacheInvalidatedCount++;
    if (_removeOn == _Notification.cacheInvalidated) {
      _remove();
    }
  }
}

class _EmptyPageSource extends FakeMimeSource {
  _EmptyPageSource({required super.size});

  @override
  Future<List<MimeMessage>> loadMessages(MessageSequence sequence) async =>
      <MimeMessage>[];
}

class _FlakyPageSource extends FakeMimeSource {
  _FlakyPageSource({required super.size});

  int loadCount = 0;

  @override
  Future<List<MimeMessage>> loadMessages(MessageSequence sequence) {
    loadCount++;
    if (loadCount == 1) {
      return Future<List<MimeMessage>>.value(<MimeMessage>[]);
    }

    return super.loadMessages(sequence);
  }
}

void main() {
  group('PagedCachedMimeSource', () {
    test('pageSize 0 is rejected', () {
      expect(() => FakeMimeSource(size: 1, pageSize: 0), throwsArgumentError);
    });

    test('negative pageSize is rejected', () {
      expect(() => FakeMimeSource(size: 1, pageSize: -1), throwsArgumentError);
    });

    test('loads a single message source', () async {
      final source = FakeMimeSource(size: 1);
      final message = await source.getMessage(0);
      expect(message.sequenceId, 1);
      expect(message.decodeSubject(), 'Subject 1');
    });

    test('getMessage throws StateError when the page is empty', () async {
      final source = _EmptyPageSource(size: 10);
      await expectLater(source.getMessage(0), throwsA(isA<StateError>()));
    });

    test('getMessage throws StateError for out-of-range index', () async {
      final source = _EmptyPageSource(size: 1);
      await expectLater(source.getMessage(5), throwsA(isA<StateError>()));
    });

    test('empty page request is not cached and can be retried', () async {
      final source = _FlakyPageSource(size: 10);
      await expectLater(source.getMessage(0), throwsA(isA<StateError>()));
      expect(source.loadCount, 1);

      final message = await source.getMessage(0);
      expect(source.loadCount, 2);
      expect(message.sequenceId, 10);
    });
  });

  group('AsyncMimeSource subscribers', () {
    test('subscriber can remove itself on message arrived', () {
      final source = FakeMimeSource(size: 1);
      final subscriber = _RemovingSubscriber(source, _Notification.arrived);
      source.addSubscriber(subscriber);
      final message = source.messages[0];

      source.notifySubscriberOnMessageArrived(message);
      expect(subscriber.arrivedCount, 1);

      source.notifySubscriberOnMessageArrived(message);
      expect(subscriber.arrivedCount, 1);
    });

    test('subscriber can remove itself on message vanished', () {
      final source = FakeMimeSource(size: 1);
      final subscriber = _RemovingSubscriber(source, _Notification.vanished);
      source.addSubscriber(subscriber);
      final message = source.messages[0];

      source.notifySubscribersOnMessageVanished(message);
      expect(subscriber.vanishedCount, 1);

      source.notifySubscribersOnMessageVanished(message);
      expect(subscriber.vanishedCount, 1);
    });

    test('subscriber can remove itself on flags updated', () {
      final source = FakeMimeSource(size: 1);
      final subscriber = _RemovingSubscriber(
        source,
        _Notification.flagsUpdated,
      );
      source.addSubscriber(subscriber);
      final message = source.messages[0];

      source.notifySubscribersOnMessageFlagsUpdated(message);
      expect(subscriber.flagsUpdatedCount, 1);

      source.notifySubscribersOnMessageFlagsUpdated(message);
      expect(subscriber.flagsUpdatedCount, 1);
    });

    test('subscriber can remove itself on cache invalidated', () {
      final source = FakeMimeSource(size: 1);
      final subscriber = _RemovingSubscriber(
        source,
        _Notification.cacheInvalidated,
      );
      source
        ..addSubscriber(subscriber)
        ..notifySubscribersOnCacheInvalidated()
        ..notifySubscribersOnCacheInvalidated();

      expect(subscriber.cacheInvalidatedCount, 1);
    });
  });

  group('CachedMimeSource.addMessage', () {
    test('explicit index beyond current cache length pads holes', () async {
      final source = FakeMimeSource(size: 0);
      source.messages.clear();
      source.cache.clear();
      final message = source.createMessage(1);

      final index = await source.addMessage(message, index: 4);

      expect(index, 4);
      expect(source.cache[0], isNull);
      expect(source.cache[3], isNull);
      expect(source.cache[4], same(message));
    });

    test('message without date is inserted at the newest position', () async {
      final source = FakeMimeSource(size: 1);
      final existing = await source.getMessage(0);
      expect(existing.sequenceId, 1);
      final message = MimeMessage()
        ..sequenceId = 2
        ..uid = 2
        ..guid = 2;

      final index = await source.addMessage(message);

      expect(index, 0);
      expect(source.cache[0], same(message));
    });
  });

  group('CachedMimeSource.onMessagesVanished', () {
    test('empty sequence is a no-op', () async {
      final source = FakeMimeSource(size: 3);
      source.cache.clear();
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessagesVanished(MessageSequence());

      expect(subscriber.vanishedCount, 0);
      expect(source.cache.getAllCachedEntries(), isEmpty);
    });

    test('uncached sequence ID still shifts later sequence IDs', () async {
      final source = FakeMimeSource(size: 4);
      source.messages.clear();
      source.cache.clear();
      final first = source.createMessage(1);
      final third = source.createMessage(3);
      final fourth = source.createMessage(4);
      source.cache[0] = fourth;
      source.cache[1] = third;
      source.cache[2] = first;
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessagesVanished(MessageSequence.fromId(2));

      expect(subscriber.vanishedCount, 0);
      expect(fourth.sequenceId, 3);
      expect(third.sequenceId, 2);
      expect(first.sequenceId, 1);
      expect(source.cache[0], same(fourth));
      expect(source.cache[1], same(third));
      expect(source.cache[2], same(first));
    });

    test(
      'UID sequence removes cached message and shifts higher UID messages',
      () async {
        final source = FakeMimeSource(size: 3);
        source.messages.clear();
        source.cache.clear();
        final low = source.createMessage(1)..uid = 10;
        final middle = source.createMessage(2)..uid = 20;
        final high = source.createMessage(3)..uid = 30;
        source.cache[0] = high;
        source.cache[1] = middle;
        source.cache[2] = low;
        final subscriber = _RecordingSubscriber();
        source.addSubscriber(subscriber);

        await source.onMessagesVanished(
          MessageSequence.fromId(20, isUid: true),
        );

        expect(subscriber.vanishedCount, 1);
        expect(subscriber.vanishedMessages, [middle]);
        expect(high.sequenceId, 2);
        expect(low.sequenceId, 1);
        expect(source.cache[0], same(high));
        expect(source.cache[1], same(low));
        expect(source.cache[2], isNull);
      },
    );
  });

  group('CachedMimeSource.onMessageFlagsUpdated', () {
    test(
      'updates cached message by GUID and notifies existing message',
      () async {
        final source = FakeMimeSource(size: 1);
        final cached = await source.getMessage(0);
        final update = MimeMessage()
          ..guid = cached.guid
          ..sequenceId = 99
          ..flags = [MessageFlags.seen];
        final subscriber = _RecordingSubscriber();
        source.addSubscriber(subscriber);

        await source.onMessageFlagsUpdated(update);

        expect(cached.flags, [MessageFlags.seen]);
        expect(subscriber.flagsUpdatedCount, 1);
        expect(subscriber.flagsUpdatedMessages, [cached]);
      },
    );

    test('updates cached message by sequence ID when GUID is null', () async {
      final source = FakeMimeSource(size: 1);
      final cached = await source.getMessage(0);
      final update = MimeMessage()
        ..sequenceId = cached.sequenceId
        ..flags = [MessageFlags.answered];
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessageFlagsUpdated(update);

      expect(cached.flags, [MessageFlags.answered]);
      expect(subscriber.flagsUpdatedCount, 1);
      expect(subscriber.flagsUpdatedMessages, [cached]);
    });

    test('notifies incoming message when no cached message matches', () async {
      final source = FakeMimeSource(size: 1);
      final update = MimeMessage()
        ..guid = 12345
        ..sequenceId = 12345
        ..flags = [MessageFlags.seen];
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessageFlagsUpdated(update);

      expect(subscriber.flagsUpdatedCount, 1);
      expect(subscriber.flagsUpdatedMessages, [update]);
    });
  });

  group('CachedMimeSource.removeFromCache', () {
    test('ignores messages that are not cached', () {
      final source = FakeMimeSource(size: 1);
      source.cache.clear();
      final cached = source.createMessage(1);
      source.cache[0] = cached;
      final unknown = MimeMessage()..guid = 12345;

      source.removeFromCache([unknown]);

      expect(source.cache[0], same(cached));
    });

    test('removes the exact message when GUID is null', () {
      final source = FakeMimeSource(size: 2);
      source.cache.clear();
      final first = MimeMessage()
        ..sequenceId = 1
        ..uid = 1;
      final second = MimeMessage()
        ..sequenceId = 2
        ..uid = 2;
      source.cache[0] = first;
      source.cache[1] = second;

      source.removeFromCache([second]);

      expect(source.cache[0], same(first));
      expect(source.cache[1], isNull);
    });
  });

  group('AsyncSearchMimeSource', () {
    Mailbox testMailbox() => Mailbox(
      encodedName: 'INBOX',
      encodedPath: 'INBOX',
      flags: [MailboxFlag.inbox],
      pathSeparator: '/',
    );

    test('onMessageArrived adds matching message and notifies', () async {
      final parent = FakeMimeSource(size: 3);
      final search = MailSearch('Subject', SearchQueryType.subject);
      final source = AsyncSearchMimeSource(
        search,
        testMailbox(),
        parent.mailClient,
        parent,
      )..searchResult = MailSearchResult.empty(search);
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);
      final message = parent.createMessage(1);

      await source.onMessageArrived(message);

      expect(source.size, 1);
      expect(subscriber.arrivedCount, 1);
      expect(subscriber.arrivedMessages, [message]);
    });

    test('onMessageArrived ignores non-matching message', () async {
      final parent = FakeMimeSource(size: 3);
      final search = MailSearch('nomatch', SearchQueryType.subject);
      final source = AsyncSearchMimeSource(
        search,
        testMailbox(),
        parent.mailClient,
        parent,
      )..searchResult = MailSearchResult.empty(search);
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessageArrived(parent.createMessage(1));

      expect(source.size, 0);
      expect(subscriber.arrivedCount, 0);
    });

    test('onMessagesVanished removes and notifies loaded messages', () async {
      final parent = FakeMimeSource(size: 3);
      final search = MailSearch('', SearchQueryType.allTextHeaders);
      final m1 = parent.createMessage(1);
      final m2 = parent.createMessage(2);
      final m3 = parent.createMessage(3);
      final paged = PagedMessageSequence(MessageSequence.fromIds([1, 2, 3]));
      final result = MailSearchResult(search, paged, [
        m1,
        m2,
        m3,
      ], FetchPreference.envelope);
      final source = AsyncSearchMimeSource(
        search,
        testMailbox(),
        parent.mailClient,
        parent,
      )..searchResult = result;
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.onMessagesVanished(MessageSequence.fromId(2));

      expect(source.size, 2);
      expect(subscriber.vanishedCount, 1);
      expect(subscriber.vanishedMessages, [m2]);
    });
  });

  group('CachedMimeSource.resyncMessagesManually', () {
    test('invalidates cache when no newest message is cached', () async {
      final source = FakeMimeSource(size: 3);
      source.cache.clear();
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.resyncMessagesManually(<MimeMessage>[]);

      expect(subscriber.cacheInvalidatedCount, 1);
      expect(source.cache.getAllCachedEntries(), isEmpty);
    });

    test('invalidates cache when newest cached message has no UID', () async {
      final source = FakeMimeSource(size: 3);
      final newest = await source.getMessage(0);
      newest.uid = null;
      final subscriber = _RecordingSubscriber();
      source.addSubscriber(subscriber);

      await source.resyncMessagesManually(<MimeMessage>[]);

      expect(subscriber.cacheInvalidatedCount, 1);
      expect(source.cache.getAllCachedEntries(), isEmpty);
    });
  });
}
