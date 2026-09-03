package com.example.audiobook.feature.feed

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.ImageDecoder
import android.net.Uri
import android.widget.Toast
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MenuDefaults
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.p3Hex
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.sin

// region Compose button

/** Round primary button that opens the post composer. */
@Composable
internal fun FeedComposeButton(modifier: Modifier = Modifier, onClick: () -> Unit) {
    Box(
        modifier
            .appear(400)
            .size(48.dp)
            .pressable(onClick = onClick)
            .background(AppTheme.colors.primary, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        KitIcon("icon-feather-plus", size = 16.dp, tint = AppTheme.colors.primaryForeground)
    }
}

// endregion

// region Avatars and badges

/** Circular avatar with an optional online dot. */
@Composable
internal fun ProfileAvatar(
    symbol: String,
    image: String?,
    size: Dp,
    modifier: Modifier = Modifier,
    showsOnlineDot: Boolean = false,
) {
    Box(modifier) {
        Avatar(image = image, symbol = symbol, size = size)
        if (showsOnlineDot) {
            Box(
                Modifier
                    .align(Alignment.BottomEnd)
                    .offset(x = -size * 0.06f, y = -size * 0.06f)
                    .size(size * 0.16f)
                    .background(AppTheme.colors.successBright, CircleShape)
                    .border(2.dp, AppTheme.colors.background, CircleShape),
            )
        }
    }
}

/** Verified badge-check next to a name. */
@Composable
internal fun FeedVerifiedBadge(size: Dp = 18.dp) {
    Box(contentAlignment = Alignment.Center) {
        KitIcon("icon-badge-check", size = size, tint = AppTheme.colors.foreground)
        KitIcon("icon-badge-check-mark", size = size, tint = AppTheme.colors.background)
    }
}

// endregion

// region Count buttons

/** Icon + count action (comment, like, save) with an optional heart burst. */
@Composable
internal fun FeedCountButton(
    symbol: String,
    count: Int,
    modifier: Modifier = Modifier,
    activeSymbol: String? = null,
    isActive: Boolean = false,
    activeColor: Color = AppTheme.colors.foreground,
    bursts: Boolean = false,
    onClick: () -> Unit,
) {
    val scope = rememberCoroutineScope()
    val haptics = LocalHapticFeedback.current
    val burst = remember { Animatable(1f) }
    val particle = AppTheme.colors.destructive
    Row(
        modifier
            .heightIn(min = 24.dp)
            .pressable {
                if (bursts && !isActive) {
                    scope.launch {
                        burst.snapTo(0f)
                        burst.animateTo(1f, tween(550, easing = FastOutSlowInEasing))
                    }
                }
                haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                onClick()
            },
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            Modifier.drawBehind {
                val b = burst.value
                if (bursts && b < 1f) {
                    for (index in 0 until 7) {
                        val angle = index / 7.0 * 2 * Math.PI
                        val distance = 18.dp.toPx() * b
                        drawCircle(
                            color = particle.copy(alpha = 1f - b),
                            radius = 2.dp.toPx() * (1f - b * 0.5f),
                            center = center + Offset((cos(angle) * distance).toFloat(), (sin(angle) * distance).toFloat()),
                        )
                    }
                }
            },
        ) {
            KitIcon(
                if (isActive) activeSymbol ?: symbol else symbol,
                size = 16.dp,
                tint = if (isActive) activeColor else AppTheme.colors.foreground(0.6f),
            )
        }
        CountText(count)
    }
}

@Composable
private fun CountText(count: Int) {
    AnimatedContent(
        targetState = count,
        transitionSpec = {
            val up = targetState > initialState
            (slideInVertically { if (up) it else -it } + fadeIn()) togetherWith
                (slideOutVertically { if (up) -it else it } + fadeOut())
        },
        label = "count",
    ) { value ->
        Text("$value", style = countStyle, color = AppTheme.colors.foreground(0.6f))
    }
}

private val countStyle = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium, lineHeight = 14.sp)

/** Icon + count pair (used for the comment action). */
@Composable
internal fun FeedCountLabel(symbol: String, count: Int, modifier: Modifier = Modifier) {
    Row(
        modifier.heightIn(min = 24.dp),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitIcon(symbol, size = 16.dp, tint = AppTheme.colors.foreground(0.6f))
        Text("$count", style = countStyle, color = AppTheme.colors.foreground(0.6f))
    }
}

// endregion

// region Post row

/** One post in the timeline: avatar, header, text, attachment and actions. */
@Composable
internal fun FeedPostRow(
    post: FeedPost,
    onChange: (FeedPost) -> Unit,
    modifier: Modifier = Modifier,
    isDetail: Boolean = false,
    avatarSize: Dp = 32.dp,
    onMute: (() -> Unit)? = null,
    onReport: (() -> Unit)? = null,
) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val colors = AppTheme.colors
    val openDetail = { nav.push(PostDetailRoute(post)) }
    val shareText = post.text.ifEmpty { post.author.name }.feedPlain

    Row(modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
        ProfileAvatar(
            symbol = post.author.avatarSymbol,
            image = post.author.avatarImage,
            size = if (isDetail) 28.dp else avatarSize,
            modifier = Modifier.pressable { nav.push(PublicProfileRoute(post.author)) },
        )
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                // Header
                Row(
                    Modifier.fillMaxWidth().heightIn(min = 16.dp),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Row(
                        Modifier.weight(1f, fill = false),
                        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text(
                            post.author.name, style = AppTheme.type.smMedium, color = colors.foreground(0.7f),
                            maxLines = 1, overflow = TextOverflow.Ellipsis,
                        )
                        if (post.author.showsBadgeOnPosts && !isDetail) FeedVerifiedBadge()
                    }
                    Spacer(Modifier.weight(1f))
                    Text(post.dateText, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1)
                    PostMenu(
                        post = post,
                        onToggleSave = { onChange(post.toggledSave()) },
                        onCopy = { copyToClipboard(context, post.text.feedPlain) },
                        onShare = { shareText(context, shareText) },
                        onMute = {
                            onMute?.invoke()
                            toast(context, "You won’t see posts from ${post.author.name}.")
                        },
                        onReport = {
                            onReport?.invoke()
                            toast(context, "Thanks for letting us know.")
                        },
                    )
                }
                val content = @Composable { PostContent(post) }
                if (isDetail) content() else Box(Modifier.pressable(onClick = openDetail)) { content() }
            }
            // Actions
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.weight(1f)) {
                    FeedCountLabel(
                        "bubble.left", post.comments,
                        Modifier.pressable(enabled = !isDetail, onClick = openDetail),
                    )
                }
                Box(Modifier.weight(1f)) {
                    FeedCountButton(
                        symbol = "heart", activeSymbol = "heart.fill", count = post.likes,
                        isActive = post.isLiked, activeColor = colors.destructive, bursts = true,
                    ) { onChange(post.toggledLike()) }
                }
                Box(Modifier.weight(1f)) {
                    FeedCountButton(
                        symbol = "bookmark", activeSymbol = "bookmark.fill", count = post.saves,
                        isActive = post.isSaved,
                    ) { onChange(post.toggledSave()) }
                }
                Box(
                    Modifier.heightIn(min = 24.dp).pressable { shareText(context, shareText) },
                    contentAlignment = Alignment.Center,
                ) {
                    KitIcon("square.and.arrow.up", size = 16.dp, tint = colors.foreground(0.6f))
                }
            }
        }
    }
}

@Composable
private fun PostContent(post: FeedPost) {
    val colors = AppTheme.colors
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        if (post.text.isNotEmpty()) {
            Text(
                post.text.feedStyled(colors.foreground, colors.info),
                style = TextStyle(
                    fontSize = 14.sp,
                    lineHeight = 22.sp,
                    fontWeight = if (post.isBold) FontWeight.SemiBold else FontWeight.Normal,
                    fontStyle = if (post.isItalic) FontStyle.Italic else FontStyle.Normal,
                    textDecoration = if (post.isUnderlined) TextDecoration.Underline else null,
                ),
                color = colors.foreground(0.7f),
                modifier = Modifier.fillMaxWidth(),
            )
        }
        post.attachment?.let { attachment ->
            FeedAttachmentView(
                attachment,
                Modifier.padding(top = if (post.text.isEmpty()) 0.dp else Spacing.xs),
            )
        }
    }
}

@Composable
private fun PostMenu(
    post: FeedPost,
    onToggleSave: () -> Unit,
    onCopy: () -> Unit,
    onShare: () -> Unit,
    onMute: () -> Unit,
    onReport: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    Box {
        Box(
            Modifier.size(24.dp).pressable { open = true },
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("ellipsis", size = 14.dp, tint = AppTheme.colors.foreground(0.7f))
        }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            MenuItem("Share", "square.and.arrow.up") { open = false; onShare() }
            if (post.text.isNotEmpty()) MenuItem("Copy text", "doc.on.doc") { open = false; onCopy() }
            MenuItem(if (post.isSaved) "Remove bookmark" else "Bookmark", "bookmark") { open = false; onToggleSave() }
            MenuItem("Mute ${post.author.name}", "speaker.slash") { open = false; onMute() }
            MenuItem("Report", "flag", destructive = true) { open = false; onReport() }
        }
    }
}

@Composable
internal fun MenuItem(title: String, icon: String, destructive: Boolean = false, onClick: () -> Unit) {
    val color = if (destructive) AppTheme.colors.destructive else AppTheme.colors.foreground
    DropdownMenuItem(
        text = { Text(title, style = AppTheme.type.base) },
        leadingIcon = { KitIcon(icon, size = 18.dp, tint = color) },
        onClick = onClick,
        colors = MenuDefaults.itemColors(textColor = color),
    )
}

// endregion

// region Attachments

@Composable
internal fun FeedAttachmentView(attachment: FeedAttachment, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(Radius.md)
    when (attachment) {
        is FeedAttachment.Book -> FeedBookCard(attachment.bookId, modifier)
        is FeedAttachment.Badge -> FeedBadgeCard(attachment.title, attachment.image, modifier)
        is FeedAttachment.Photo -> KitImage(
            attachment.name,
            modifier
                .widthIn(max = 293.dp)
                .fillMaxWidth()
                .aspectRatio(293f / 339f)
                .clip(shape),
        )
        is FeedAttachment.Image -> UriImage(
            attachment.uri,
            modifier.fillMaxWidth().height(280.dp).clip(shape),
        )
    }
}

@Composable
private fun FeedBadgeCard(title: String, image: String, modifier: Modifier = Modifier) {
    Row(
        modifier
            .fillMaxWidth()
            .background(AppTheme.colors.card, RoundedCornerShape(Radius.md))
            .padding(Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitImage(image, Modifier.size(72.dp), contentScale = ContentScale.Fit)
        Text(
            "“Achieved the $title milestone for staying up late with a book.”",
            style = AppTheme.type.sm,
            color = AppTheme.colors.foreground(0.7f),
            modifier = Modifier.weight(1f),
        )
    }
}

/** Compact card for a book attached to a post or composer. */
@Composable
internal fun FeedBookCard(bookId: String, modifier: Modifier = Modifier, onRemove: (() -> Unit)? = null) {
    val repo = AppServices.repository
    val book = repo.book(bookId) ?: return
    val colors = AppTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .background(colors.cardInner, RoundedCornerShape(Radius.md))
            .padding(Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        BookCover(book, width = 56.dp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(book.title, style = titleStyle, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.xs, color = colors.foreground(0.7f),
                maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
            FeedBookStatus(book)
        }
        if (onRemove != null) {
            Box(Modifier.size(28.dp).pressable(onClick = onRemove), contentAlignment = Alignment.Center) {
                KitIcon("xmark", size = 12.dp, tint = colors.foregroundMuted)
            }
        }
    }
}

internal val titleStyle = TextStyle(fontSize = 12.sp, fontWeight = FontWeight.Medium, lineHeight = 16.sp)
private val statusStyle = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium, lineHeight = 14.sp)

/** "Finished" or "Xh Ym left" label for a book, based on the user's progress. */
@Composable
internal fun FeedBookStatus(book: Book) {
    val listened = AppServices.repository.user.progress[book.id] ?: 0
    val colors = AppTheme.colors
    when {
        listened >= book.durationSeconds -> Row(
            horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            val green = p3Hex("#059669")
            KitIcon("checkmark", size = 12.dp, tint = green)
            Text("Finished", style = statusStyle, color = green)
        }
        listened > 0 -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            LinearProgressIndicator(
                progress = { (listened.toFloat() / book.durationSeconds).coerceIn(0f, 1f) },
                modifier = Modifier.width(100.dp),
                color = colors.primary,
                trackColor = colors.foreground(0.15f),
                gapSize = 0.dp,
                drawStopIndicator = {},
            )
            Text("${Format.duration(book.durationSeconds - listened)} left", style = statusStyle, color = colors.foreground(0.6f))
        }
        else -> Text(Format.duration(book.durationSeconds), style = statusStyle, color = colors.foreground(0.6f))
    }
}

// endregion

// region Segmented control

/** Native segmented control used for the profile tabs and the book picker scope. */
@Composable
internal fun <T> FeedSegmented(
    options: List<T>,
    title: (T) -> String,
    selection: T,
    modifier: Modifier = Modifier,
    onSelect: (T) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    SingleChoiceSegmentedButtonRow(modifier.fillMaxWidth()) {
        options.forEachIndexed { index, option ->
            SegmentedButton(
                selected = option == selection,
                onClick = {
                    if (option != selection) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSelect(option)
                },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
                icon = {},
                colors = SegmentedButtonDefaults.colors(
                    activeContainerColor = colors.muted,
                    activeContentColor = colors.foreground,
                    activeBorderColor = colors.border,
                    inactiveContainerColor = Color.Transparent,
                    inactiveContentColor = colors.foreground(0.7f),
                    inactiveBorderColor = colors.border,
                ),
                label = {
                    Text(title(option), style = AppTheme.type.smMedium, maxLines = 1, overflow = TextOverflow.Ellipsis)
                },
            )
        }
    }
}

// endregion

// region Search

/** Rounded search field with a magnifying glass. */
@Composable
internal fun FeedSearchField(
    query: String,
    onQueryChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    background: Color = AppTheme.colors.elevated,
    bordered: Boolean = true,
    focusRequester: FocusRequester = remember { FocusRequester() },
    onFocusChange: (Boolean) -> Unit = {},
) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.md)
    Row(
        modifier
            .height(40.dp)
            .background(background, shape)
            .then(if (bordered) Modifier.border(0.5.dp, colors.border, shape) else Modifier)
            .padding(horizontal = Spacing.sm),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitIcon("magnifyingglass", size = 16.dp, tint = colors.foregroundMuted)
        Box(Modifier.weight(1f), contentAlignment = Alignment.CenterStart) {
            if (query.isEmpty()) Text("Search", style = AppTheme.type.base, color = colors.foregroundMuted)
            BasicTextField(
                value = query,
                onValueChange = onQueryChange,
                singleLine = true,
                textStyle = AppTheme.type.base.copy(color = colors.foreground),
                cursorBrush = SolidColor(colors.foreground),
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                keyboardActions = KeyboardActions(onSearch = {}),
                modifier = Modifier
                    .fillMaxWidth()
                    .focusRequester(focusRequester)
                    .onFocusChanged { onFocusChange(it.isFocused) },
            )
        }
    }
}

/** Empty search result message. */
@Composable
internal fun FeedSearchEmpty(query: String, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Column(
        modifier.fillMaxWidth().padding(vertical = Spacing.xl, horizontal = Spacing.lg),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("magnifyingglass", size = 40.dp, tint = colors.foregroundMuted)
        Text("No Results for “$query”", style = AppTheme.type.xlSemibold, color = colors.foreground)
        Text("Check the spelling or try a new search.", style = AppTheme.type.base, color = colors.foregroundMuted)
    }
}

// endregion

// region Platform helpers

/** Opens the Android share sheet with plain text. */
internal fun shareText(context: Context, text: String) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
    }
    context.startActivity(Intent.createChooser(send, null))
}

internal fun copyToClipboard(context: Context, text: String) {
    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    clipboard.setPrimaryClip(ClipData.newPlainText("Text", text))
    toast(context, "Copied")
}

internal fun toast(context: Context, message: String) {
    Toast.makeText(context, message, Toast.LENGTH_SHORT).show()
}

/** Loads a device photo (content or file URI), downsampled to [maxSize] pixels. */
@Composable
internal fun rememberUriBitmap(uri: String, maxSize: Int = 1600): ImageBitmap? {
    val context = LocalContext.current
    val bitmap by produceState<ImageBitmap?>(null, uri) {
        value = withContext(Dispatchers.IO) {
            runCatching {
                val source = ImageDecoder.createSource(context.contentResolver, Uri.parse(uri))
                ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                    val largest = max(info.size.width, info.size.height)
                    var sample = 1
                    while (largest / (sample * 2) >= maxSize) sample *= 2
                    decoder.setTargetSampleSize(sample)
                }.asImageBitmap()
            }.getOrNull()
        }
    }
    return bitmap
}

/** A device photo cropped to fill [modifier]'s bounds. */
@Composable
internal fun UriImage(uri: String, modifier: Modifier = Modifier, contentScale: ContentScale = ContentScale.Crop) {
    val bitmap = rememberUriBitmap(uri)
    if (bitmap != null) {
        Image(bitmap, contentDescription = null, modifier = modifier, contentScale = contentScale)
    } else {
        Box(modifier.background(AppTheme.colors.card))
    }
}

// endregion
