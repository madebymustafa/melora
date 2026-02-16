import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'ai_chat_models.dart';

// MARK: - Pink accent

/// Accent colors used by the AI chat screens.
class AIColors {
  /// Rose used for the reader's own chat bubbles.
  static const bubble = Color(0xFFF43F5E);

  /// Pink used by the voice screen's microphone button and its ring.
  static Color mic(BuildContext context) => p3(0.86, 0.15, 0.47);
  static Color micRing(BuildContext context) => context.colors.isDark ? p3(0.62, 0.09, 0.30) : p3(0.98, 0.81, 0.91);
}

// MARK: - Stat tag

/// "11k Fans" pill: a muted number followed by a bright label.
class AIStatTag extends StatelessWidget {
  const AIStatTag({super.key, required this.value, required this.label});
  final int value;
  final String label;

  /// "11k", "5.2k", "892".
  static String compact(int value) {
    if (value < 1000) return '$value';
    final thousands = value / 1000;
    final text = thousands == thousands.truncateToDouble() ? '${thousands.toInt()}' : thousands.toStringAsFixed(1);
    return '${text}k';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.xxs),
      decoration: ShapeDecoration(
        color: c.card,
        shape: StadiumBorder(side: BorderSide(color: c.border, width: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(compact(value), style: AppType.xsMedium.copyWith(color: c.fg(0.45))),
          const SizedBox(width: Spacing.xxs),
          Text(label, style: AppType.xsMedium.copyWith(color: c.foreground)),
        ],
      ),
    );
  }
}

/// Icon + caption pair used for a persona's location and book count.
class AIDetailItem extends StatelessWidget {
  const AIDetailItem({super.key, required this.icon, required this.text});
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.fg(0.7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KitIcon(icon, size: 12, color: color),
        const SizedBox(width: Spacing.xxs),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.xs.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Persona name with the verified badge.
class AIPersonaName extends StatelessWidget {
  const AIPersonaName({super.key, required this.name, this.style});
  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (style ?? AppType.lgMedium).copyWith(color: context.colors.foreground),
          ),
        ),
        const SizedBox(width: Spacing.xxs),
        const VerifiedBadge(size: 18),
      ],
    );
  }
}

// MARK: - Portrait

/// Circular photo portrait, with a neutral symbol fallback.
class AIPortrait extends StatelessWidget {
  const AIPortrait({super.key, required this.persona, this.size = 64});
  final AIPersona persona;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Avatar(image: persona.avatarImage, symbol: persona.avatarSymbol, size: size, seed: persona.id);
}

// MARK: - More button

/// Vertical "more" button for the chat app bars.
class AIMoreButton extends StatelessWidget {
  const AIMoreButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => BarIconButton(icon: 'ellipsis.vertical', tooltip: 'More', onPressed: onPressed);
}

// MARK: - Photos

/// A photo picked for a chat: its file path and height / width ratio.
typedef AIPickedPhoto = ({String path, double aspect});

/// Opens the photo library or the camera. The camera falls back to the
/// library where no camera exists (such as a simulator).
Future<AIPickedPhoto?> pickChatPhoto(BuildContext context, ImageSource source) async {
  final picker = ImagePicker();
  XFile? file;
  if (source == ImageSource.camera) {
    try {
      file = picker.supportsImageSource(ImageSource.camera)
          ? await picker.pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 80)
          : await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    } catch (_) {
      file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    }
  } else {
    try {
      file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    } catch (_) {
      if (context.mounted) showToast(context, 'Photos are not available.');
      return null;
    }
  }
  if (file == null) return null;
  var aspect = 1.0;
  try {
    final buffer = await ui.ImmutableBuffer.fromFilePath(file.path);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    aspect = descriptor.height / math.max(descriptor.width, 1);
    descriptor.dispose();
    buffer.dispose();
  } catch (_) {}
  return (path: file.path, aspect: aspect);
}

// MARK: - Composer

/// "+", camera, message field and voice buttons shared by the chat screens.
/// "+" opens the photo library and the camera button takes a photo (the
/// library is used instead where no camera exists).
class AIComposer extends StatelessWidget {
  const AIComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.onVoice,
    this.onPhoto,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmit;
  final VoidCallback onVoice;
  final void Function(AIPickedPhoto photo)? onPhoto;

  Future<void> _pick(BuildContext context, ImageSource source) async {
    focusNode.unfocus();
    final photo = await pickChatPhoto(context, source);
    if (photo != null) onPhoto?.call(photo);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          AICircleButton(icon: 'icon-plus', label: 'Add photo', onPressed: () => _pick(context, ImageSource.gallery)),
          const SizedBox(width: Spacing.xs),
          AICircleButton(icon: 'icon-camera', label: 'Camera', onPressed: () => _pick(context, ImageSource.camera)),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSubmit(),
                style: AppType.base.copyWith(color: c.foreground),
                cursorColor: c.foreground,
                decoration: InputDecoration(
                  hintText: 'Message...',
                  hintStyle: AppType.base.copyWith(color: c.foregroundMuted),
                  filled: true,
                  fillColor: c.elevated,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md + Spacing.xxs, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
          const SizedBox(width: Spacing.xs),
          AICircleButton(icon: 'icon-audio-lines', label: 'Voice mode', onPressed: onVoice),
        ],
      ),
    );
  }
}

/// 48pt elevated circle holding a 16pt kit icon.
class AICircleButton extends StatelessWidget {
  const AICircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.fill,
    this.iconColor,
  });

  final String icon;
  final String label;
  final VoidCallback onPressed;
  final Color? fill;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: fill ?? c.elevated, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: KitIcon(icon, size: 16, color: iconColor ?? c.fg(0.7)),
      ),
    );
  }
}

// MARK: - Bubbles

/// Small pill separating days in a conversation.
class AIDaySeparator extends StatelessWidget {
  const AIDaySeparator({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.xxs),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.sm)),
      ),
      child: Text(text, style: AppType.xs.copyWith(color: c.foregroundMuted)),
    );
  }
}

/// A chat bubble. Assistant bubbles carry the portrait when they end a group of replies.
class AIChatBubble extends StatelessWidget {
  const AIChatBubble({super.key, required this.message, required this.persona, this.showsAvatar = false});
  final AIChatMessage message;
  final AIPersona persona;
  final bool showsAvatar;

  bool get _isUser => message.role == AIChatRole.user;

  @override
  Widget build(BuildContext context) {
    final bubble = Flexible(child: _bubble(context));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: _isUser
          ? [const SizedBox(width: 56), bubble]
          : [
              SizedBox(width: 28, height: 28, child: showsAvatar ? AIPortrait(persona: persona, size: 28) : null),
              const SizedBox(width: Spacing.sm),
              bubble,
              const SizedBox(width: 56),
            ],
    );
  }

  Widget _bubble(BuildContext context) {
    final c = context.colors;
    final Widget content;
    var padding = const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm);
    if (message.isStreaming && message.text.isEmpty) {
      content = const AITypingIndicator();
    } else if (message.imagePath != null) {
      padding = const EdgeInsets.all(4);
      content = Semantics(
        label: 'Photo',
        image: true,
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(message.imagePath!),
            width: 200,
            height: 200 * message.imageAspect.clamp(0.6, 1.4),
            fit: BoxFit.cover,
            cacheWidth: (200 * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
        ),
      );
    } else {
      content = Text(message.text, style: AppType.base.copyWith(color: _isUser ? Colors.white : c.foreground));
    }
    return Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: _isUser ? AIColors.bubble : c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomRight: const Radius.circular(20),
            bottomLeft: Radius.circular(showsAvatar ? 4 : 20),
          ),
        ),
      ),
      child: content,
    );
  }
}

/// Three bouncing dots.
class AITypingIndicator extends StatefulWidget {
  const AITypingIndicator({super.key});

  @override
  State<AITypingIndicator> createState() => _AITypingIndicatorState();
}

class _AITypingIndicatorState extends State<AITypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.foregroundMuted;
    final reduce = Motion.reduced(context);
    return Semantics(
      label: 'Typing',
      child: SizedBox(
        height: 20,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * 60 * 5;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Transform.translate(
                    offset: Offset(0, reduce ? 0 : -math.max(0, math.sin(t - i * 0.7)) * 4),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
