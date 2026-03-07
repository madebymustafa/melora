import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/theme.dart';

/// A mock person you can chat with.
class DirectContact {
  const DirectContact({
    required this.id,
    required this.name,
    required this.symbol,
    this.image,
    this.isVerified = false,
    this.isOnline = false,
    this.replies = const [],
  });
  final String id;
  final String name;
  final String symbol;
  final String? image;
  final bool isVerified;
  final bool isOnline;

  /// Canned replies used by the mock auto-responder.
  final List<String> replies;
}

/// What a message carries.
sealed class DirectMessageKind {
  const DirectMessageKind();
}

class DirectText extends DirectMessageKind {
  const DirectText(this.text);
  final String text;
}

/// A shared book, shown as its cover.
class DirectBook extends DirectMessageKind {
  const DirectBook(this.coverImage);
  final String coverImage;
}

/// A photo from the device (local file path).
class DirectPhoto extends DirectMessageKind {
  const DirectPhoto(this.path);
  final String path;
}

int _messageSeed = 0;

class DirectMessage {
  DirectMessage({required this.kind, required this.isMine, required this.date}) : id = 'msg-${++_messageSeed}';
  final String id;
  final DirectMessageKind kind;
  final bool isMine;
  final DateTime date;

  String get preview => switch (kind) {
    DirectText(:final text) => text,
    DirectBook() => 'Shared a book',
    DirectPhoto() => 'Sent a photo',
  };
}

class DirectConversation {
  DirectConversation({
    required this.id,
    required this.contact,
    required this.messages,
    this.isUnread = false,
    this.isMuted = false,
  });
  final String id;
  final DirectContact contact;
  List<DirectMessage> messages;
  bool isUnread;
  bool isMuted;

  DirectMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  static const emily = DirectContact(
    id: 'emily',
    name: 'Emily Carter',
    symbol: 'person.crop.circle.fill',
    image: 'avatar-person-10',
    isVerified: true,
    isOnline: true,
    replies: [
      'Ha, I knew you\'d say that!',
      'Send me your next pick.',
      'Let\'s listen together tonight.',
      'That chapter was wild.',
    ],
  );
  static const sophia = DirectContact(
    id: 'sophia',
    name: 'Sophia Bennett',
    symbol: 'leaf.fill',
    image: 'avatar-person-12',
    replies: ['Try a short story collection.', 'I\'ll dig up a few titles.'],
  );
  static const olivia = DirectContact(
    id: 'olivia',
    name: 'Olivia Turner',
    symbol: 'headphones',
    image: 'avatar-olivia',
    replies: ['Chapter nine is the best so far.', 'Join me, I\'m halfway through.'],
  );
  static const hannah = DirectContact(
    id: 'hannah',
    name: 'Hannah Collins',
    symbol: 'sun.max.fill',
    image: 'avatar-person-11',
    isVerified: true,
    replies: ['Morning!', 'Coffee and an audiobook, perfect.'],
  );

  static const contacts = [emily, sophia, olivia, hannah];

  static List<DirectConversation> samples() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    DirectMessage text(String t, {required bool mine, required DateTime at}) =>
        DirectMessage(kind: DirectText(t), isMine: mine, date: at);
    return [
      DirectConversation(
        id: 'emily',
        contact: emily,
        isUnread: true,
        messages: [
          text('Hey!', mine: false, at: yesterday),
          text('👋', mine: false, at: yesterday),
          text('What are you listening to these days?', mine: false, at: yesterday),
          text('Hey!', mine: true, at: yesterday),
          text('Sapiens right now, super intense.', mine: true, at: yesterday),
          DirectMessage(kind: const DirectBook('cover-sapiens'), isMine: true, date: yesterday),
          text('Haha perfect match for your vibe 😄', mine: false, at: now.subtract(const Duration(minutes: 10))),
          text('Finished Dune, world-building\'s insane!', mine: false, at: now.subtract(const Duration(minutes: 2))),
        ],
      ),
      DirectConversation(
        id: 'sophia',
        contact: sophia,
        messages: [text('Any recommendations for short audiobooks?', mine: false, at: yesterday)],
      ),
      DirectConversation(
        id: 'olivia',
        contact: olivia,
        messages: [
          text('Listening to Oblomov right now, and you?', mine: false, at: now.subtract(const Duration(hours: 8))),
        ],
      ),
      DirectConversation(
        id: 'hannah',
        contact: hannah,
        messages: [text('Good morning 🥰', mine: false, at: now.subtract(const Duration(days: 3)))],
      ),
    ];
  }
}

/// Circular avatar with an optional online dot.
class DirectAvatar extends StatelessWidget {
  const DirectAvatar({super.key, required this.contact, this.size = 56});
  final DirectContact contact;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Avatar(image: contact.image, symbol: contact.symbol, size: size),
        if (contact.isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.24,
              height: size * 0.24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hexColor('#059669'),
                border: Border.all(color: context.colors.background, width: 2),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Compact relative time: "2m", "8h", "3d".
String directShortAgo(DateTime date) {
  final seconds = DateTime.now().difference(date).inSeconds.clamp(0, 1 << 31);
  if (seconds < 60) return 'now';
  if (seconds < 3600) return '${seconds ~/ 60}m';
  if (seconds < 86400) return '${seconds ~/ 3600}h';
  return '${seconds ~/ 86400}d';
}
