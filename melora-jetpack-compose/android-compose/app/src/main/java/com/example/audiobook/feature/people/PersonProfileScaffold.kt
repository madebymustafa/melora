package com.example.audiobook.feature.people

import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Text
import androidx.compose.material3.TextFieldDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateSet
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.reviews.PersonVerifiedBadge
import com.example.audiobook.feature.reviews.compactCount
import com.example.audiobook.feature.share.shareText

/**
 * Shared layout for author and narrator profiles: photo with role tag, name,
 * stat tags, expandable bio, optional author extras and a searchable list of titles.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun PersonProfileScaffold(
    name: String,
    roleLabel: String,
    avatarSymbol: String,
    avatarImage: String?,
    bio: String,
    followers: Int,
    books: List<Book>,
    caption: (Book) -> String,
    onAskAI: (() -> Unit)? = null,
    releaseNote: String? = null,
) {
    val colors = AppTheme.colors
    val context = LocalContext.current
    val nav = LocalNavigator.current
    var query by rememberSaveable { mutableStateOf("") }
    var sortAscending by rememberSaveable { mutableStateOf(false) }
    var isFollowing by rememberSaveable { mutableStateOf(false) }
    var bioExpanded by rememberSaveable { mutableStateOf(false) }
    val favorites = remember { SnapshotStateSet<String>() }

    val filtered = if (query.isEmpty()) books else books.filter { it.title.contains(query, ignoreCase = true) }
    val visible = if (sortAscending) filtered.sortedBy { it.title } else filtered

    AppScreen(
        title = "",
        titleStyle = TitleStyle.None,
        actions = {
            ToolbarIcon("square.and.arrow.up", contentDescription = "Share", size = 18.dp) { context.shareText(name) }
            FollowButton(isFollowing) { isFollowing = !isFollowing }
            Spacer(Modifier.width(Spacing.xs))
        },
    ) { padding ->
        LazyColumn(
            contentPadding = PaddingValues(
                top = padding.calculateTopPadding(),
                bottom = padding.calculateBottomPadding() + Spacing.xxl,
            ),
        ) {
            item(key = "header") {
                Column(
                    Modifier.padding(horizontal = Spacing.md),
                    verticalArrangement = Arrangement.spacedBy(Spacing.md),
                ) {
                    Header(name, roleLabel, avatarSymbol, avatarImage, followers, books.size)
                    Bio(bio, bioExpanded) { bioExpanded = !bioExpanded }
                    if (onAskAI != null) AskAIPill(onAskAI)
                    if (releaseNote != null) ReleaseBanner(releaseNote)
                }
            }
            item(key = "search") {
                SearchRow(
                    query = query,
                    onQuery = { query = it },
                    sortAscending = sortAscending,
                    onSort = { sortAscending = !sortAscending },
                    modifier = Modifier.padding(top = Spacing.lg, bottom = Spacing.md),
                )
            }
            itemsIndexed(visible, key = { _, book -> book.id }) { index, book ->
                ProfileBookRow(
                    book = book,
                    caption = caption(book),
                    isFavorite = book.id in favorites,
                    showsDivider = index < visible.size - 1,
                    onToggleFavorite = { if (!favorites.add(book.id)) favorites.remove(book.id) },
                    modifier = Modifier
                        .padding(horizontal = Spacing.md)
                        .animateItem()
                        .appear(minOf(index * Motion.STAGGER, 500)),
                    onClick = { nav.push(BookRoute(book.id)) },
                )
            }
        }
    }
}

@Composable
private fun Header(
    name: String,
    roleLabel: String,
    avatarSymbol: String,
    avatarImage: String?,
    followers: Int,
    titles: Int,
) {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Box(Modifier.padding(bottom = Spacing.xs).appear(), contentAlignment = Alignment.BottomCenter) {
            Avatar(image = avatarImage, symbol = avatarSymbol, size = 96.dp, seed = name)
            Box(
                Modifier
                    .offset(y = 12.dp)
                    .height(24.dp)
                    .glass(CircleShape)
                    .padding(horizontal = Spacing.xs),
                contentAlignment = Alignment.Center,
            ) {
                Text(roleLabel, style = AppTheme.type.xsMedium, color = colors.foreground)
            }
        }
        Column(
            Modifier.appear(100),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                Text(name, style = AppTheme.type.xlSemibold, color = colors.foreground)
                PersonVerifiedBadge()
            }
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                ProfileTag {
                    Text(compactCount(followers), style = AppTheme.type.xsMedium, color = colors.foreground(0.6f))
                    Text("Followers", style = AppTheme.type.xsMedium, color = colors.foreground)
                }
                ProfileTag {
                    Text(if (titles == 1) "1 Title" else "$titles Titles", style = AppTheme.type.xsMedium, color = colors.foreground(0.6f))
                }
            }
        }
    }
}

/** Outlined capsule tag, e.g. "24.1k Followers". */
@Composable
private fun ProfileTag(content: @Composable RowScope.() -> Unit) {
    val colors = AppTheme.colors
    Row(
        Modifier
            .height(24.dp)
            .background(colors.elevated, CircleShape)
            .border(1.dp, colors.border, CircleShape)
            .padding(horizontal = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        content = content,
    )
}

@Composable
private fun Bio(text: String, expanded: Boolean, onToggle: () -> Unit) {
    val colors = AppTheme.colors
    Column(
        Modifier
            .fillMaxWidth()
            .appear(200)
            .animateContentSize(spring(dampingRatio = 0.85f, stiffness = Spring.StiffnessMediumLow)),
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Text(
            text,
            style = AppTheme.type.sm,
            color = colors.foreground(0.9f),
            maxLines = if (expanded) Int.MAX_VALUE else 3,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            if (expanded) "Show less" else "See more",
            style = AppTheme.type.xsMedium,
            color = colors.foreground,
            modifier = Modifier.pressable(onClick = onToggle),
        )
    }
}

@Composable
private fun AskAIPill(onClick: () -> Unit) {
    val colors = AppTheme.colors
    Box(Modifier.fillMaxWidth().appear(250), contentAlignment = Alignment.Center) {
        Row(
            Modifier
                .height(40.dp)
                .pressable(onClick = onClick)
                .border(2.dp, colors.border, CircleShape)
                .padding(start = Spacing.lg - Spacing.xxs, end = Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Text("Ask the Author", style = AppTheme.type.smMedium, color = colors.foreground(0.9f))
            AIBadge()
        }
    }
}

/** Purple "✦ AI" capsule. */
@Composable
internal fun AIBadge() {
    Row(
        Modifier
            .height(24.dp)
            .background(hexColor("#4C2A9A"), CircleShape)
            .border(1.dp, hexColor("#7C5CE0").copy(alpha = 0.5f), CircleShape)
            .padding(horizontal = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        KitIcon("icon-sparkles", size = 14.dp, tint = androidx.compose.ui.graphics.Color.White)
        Text("AI", style = AppTheme.type.xsMedium, color = androidx.compose.ui.graphics.Color.White)
    }
}

@Composable
private fun ReleaseBanner(text: String) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    Row(
        Modifier
            .fillMaxWidth()
            .appear(300)
            .height(32.dp)
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(start = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("icon-feather-plus", size = 12.dp, tint = colors.foreground(0.9f))
        Text(text, style = AppTheme.type.xs, color = colors.foreground(0.9f), maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun SearchRow(
    query: String,
    onQuery: (String) -> Unit,
    sortAscending: Boolean,
    onSort: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    Row(
        modifier.padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        val interaction = remember { androidx.compose.foundation.interaction.MutableInteractionSource() }
        val fieldColors = TextFieldDefaults.colors(
            focusedContainerColor = colors.elevated,
            unfocusedContainerColor = colors.elevated,
            focusedIndicatorColor = androidx.compose.ui.graphics.Color.Transparent,
            unfocusedIndicatorColor = androidx.compose.ui.graphics.Color.Transparent,
            cursorColor = colors.foreground,
            focusedTextColor = colors.foreground,
            unfocusedTextColor = colors.foreground,
        )
        BasicTextField(
            value = query,
            onValueChange = onQuery,
            singleLine = true,
            textStyle = AppTheme.type.base.copy(color = colors.foreground),
            cursorBrush = SolidColor(colors.foreground),
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            interactionSource = interaction,
            modifier = Modifier
                .weight(1f)
                .height(40.dp),
        ) { inner ->
            TextFieldDefaults.DecorationBox(
                value = query,
                innerTextField = inner,
                enabled = true,
                singleLine = true,
                visualTransformation = VisualTransformation.None,
                interactionSource = interaction,
                placeholder = { Text("Search", style = AppTheme.type.base, color = colors.foregroundMuted) },
                leadingIcon = { KitIcon("icon-search", size = 16.dp, tint = colors.foregroundMuted) },
                shape = RoundedCornerShape(Radius.xl / 2),
                colors = fieldColors,
                contentPadding = PaddingValues(horizontal = 0.dp, vertical = 0.dp),
                container = {
                    Box(
                        Modifier
                            .fillMaxWidth()
                            .height(40.dp)
                            .background(colors.elevated, RoundedCornerShape(Radius.xl / 2)),
                    )
                },
            )
        }
        Box(
            Modifier
                .size(32.dp)
                .pressable {
                    haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSort()
                },
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("icon-sort", size = 16.dp, tint = if (sortAscending) colors.foreground else colors.foreground(0.7f))
        }
    }
}

/** Follow / Following pill in the top bar. */
@Composable
private fun FollowButton(isFollowing: Boolean, onToggle: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    Row(
        Modifier
            .height(34.dp)
            .pressable {
                haptics.performHapticFeedback(if (isFollowing) HapticFeedbackType.ToggleOff else HapticFeedbackType.ToggleOn)
                onToggle()
            }
            .then(if (isFollowing) Modifier.glass(CircleShape) else Modifier.background(colors.primary, CircleShape))
            .padding(horizontal = Spacing.md)
            .animateContentSize(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        if (!isFollowing) KitIcon("icon-plus", size = 14.dp, tint = colors.primaryForeground)
        Text(
            if (isFollowing) "Following" else "Follow",
            style = AppTheme.type.baseMedium,
            color = if (isFollowing) colors.foreground else colors.primaryForeground,
        )
    }
}

/** Tappable book row: cover, title, a caption line, duration and a favorite heart. */
@Composable
private fun ProfileBookRow(
    book: Book,
    caption: String,
    isFavorite: Boolean,
    showsDivider: Boolean,
    onToggleFavorite: () -> Unit,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    Box(modifier) {
        Row(
            Modifier
                .fillMaxWidth()
                .pressable(onClick = onClick)
                .padding(vertical = Spacing.sm),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            BookCover(book, width = 64.dp)
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
                    Text(
                        book.title,
                        style = AppTheme.type.smMedium,
                        color = colors.foreground,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.weight(1f),
                    )
                    KitIcon(
                        if (isFavorite) "icon-heart-filled" else "icon-heart",
                        size = 16.dp,
                        tint = if (isFavorite) colors.destructive else colors.foreground(0.7f),
                    )
                }
                Text(caption, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(Format.duration(book.durationSeconds), style = AppTheme.type.xs, color = colors.foreground(0.6f))
            }
        }
        // Larger hit target for the heart at the trailing top corner.
        Box(
            Modifier
                .align(Alignment.TopEnd)
                .size(44.dp)
                .pressable(role = androidx.compose.ui.semantics.Role.Checkbox) {
                    haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onToggleFavorite()
                },
        )
        if (showsDivider) {
            HorizontalDivider(
                Modifier
                    .align(Alignment.BottomStart)
                    .padding(start = 80.dp),
                thickness = 0.5.dp,
                color = colors.border,
            )
        }
    }
}
