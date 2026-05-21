import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// A mock friend who can join a listening session.
class ListenFriend {
  const ListenFriend({required this.id, required this.name, required this.symbol, this.image, required this.tint});
  final String id;
  final String name;
  final String symbol;
  final String? image;

  /// Accent color picked from the theme.
  final Color Function(AppColors colors) tint;

  static final samples = <ListenFriend>[
    ListenFriend(
      id: 'maya',
      name: 'Maya Brooks',
      symbol: 'person.fill',
      image: 'avatar-person-01',
      tint: (c) => c.info,
    ),
    ListenFriend(
      id: 'theo',
      name: 'Theo Walker',
      symbol: 'figure.wave',
      image: 'avatar-person-02',
      tint: (c) => c.successBright,
    ),
    ListenFriend(
      id: 'nora',
      name: 'Nora Hayes',
      symbol: 'bird.fill',
      image: 'avatar-person-03',
      tint: (c) => c.warning,
    ),
    ListenFriend(
      id: 'leo',
      name: 'Leo Grant',
      symbol: 'leaf.fill',
      image: 'avatar-person-04',
      tint: (c) => c.destructive,
    ),
    ListenFriend(
      id: 'iris',
      name: 'Iris Monroe',
      symbol: 'moon.stars.fill',
      image: 'avatar-person-05',
      tint: (c) => c.foregroundMuted,
    ),
  ];
}

/// Session settings controlled from the listeners sheet.
class SessionOptions {
  const SessionOptions({this.allowReactions = true, this.allowMessages = true});
  final bool allowReactions;
  final bool allowMessages;

  SessionOptions copyWith({bool? allowReactions, bool? allowMessages}) => SessionOptions(
    allowReactions: allowReactions ?? this.allowReactions,
    allowMessages: allowMessages ?? this.allowMessages,
  );
}

/// Round avatar for a listening-session friend.
class ListenerAvatar extends StatelessWidget {
  const ListenerAvatar({super.key, required this.friend, this.size = 48});
  final ListenFriend friend;
  final double size;

  @override
  Widget build(BuildContext context) => Avatar(image: friend.image, symbol: friend.symbol, size: size);
}

/// Green dot with an expanding ring, used for "listening now".
class LiveDot extends StatefulWidget {
  const LiveDot({super.key});

  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final green = context.colors.successBright;
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: green),
    );
    return SizedBox.square(
      dimension: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = Curves.easeOut.transform(_pulse.value);
              return Opacity(
                opacity: _pulse.isAnimating ? 1 - t : 0,
                child: Transform.scale(
                  scale: 1 + 1.6 * t,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: green.withValues(alpha: 0.5)),
                  ),
                ),
              );
            },
          ),
          dot,
        ],
      ),
    );
  }
}

/// Sheet header: centered title with a round close button.
class ListenSheetHeader extends StatelessWidget {
  const ListenSheetHeader({super.key, required this.title, required this.onClose});
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppType.smMedium.copyWith(color: c.foreground),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: Spacing.md),
              child: Pressable(
                onTap: onClose,
                semanticLabel: 'Close',
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.card),
                  child: Center(child: KitIcon('xmark', size: 14, color: c.foreground)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
