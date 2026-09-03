package com.example.audiobook.feature.explore

import com.example.audiobook.designsystem.components.AppRangeSlider
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.RadioButton
import androidx.compose.material3.RadioButtonDefaults
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.roundToInt

/** Centered sheet title with a trailing round close button. */
@Composable
private fun ExploreSheetHeader(title: String, onClose: () -> Unit) {
    val colors = AppTheme.colors
    Box(Modifier.fillMaxWidth().height(40.dp), contentAlignment = Alignment.Center) {
        Text(title, style = AppTheme.type.baseMedium, color = colors.foreground)
        Box(
            Modifier
                .align(Alignment.CenterEnd)
                .size(40.dp)
                .semantics { contentDescription = "Close" }
                .pressable(onClick = onClose)
                .background(colors.muted, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("icon-close", size = 16.dp, tint = colors.foreground)
        }
    }
}

/** Filter sheet for book results. Edits a draft and applies it on confirm. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ExploreFilterSheet(filter: ExploreFilter, onApply: (ExploreFilter) -> Unit, onDismiss: () -> Unit) {
    val repo = AppServices.repository
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()
    var draft by remember { mutableStateOf(filter) }
    val languages = remember { repo.books.map { it.language }.distinct().sorted() }

    fun update(value: ExploreFilter) {
        if (value != draft) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
        draft = value
    }

    fun close(then: () -> Unit = {}) {
        scope.launch { sheetState.hide() }.invokeOnCompletion { then(); onDismiss() }
    }

    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = sheetState, containerColor = colors.elevated) {
        Column(
            Modifier
                .fillMaxWidth()
                .fillMaxHeight()
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            ExploreSheetHeader("Filter") { close() }
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(Spacing.lg),
            ) {
                MenuField(
                    title = "Category",
                    value = draft.categoryId?.let { repo.category(it)?.name },
                    options = listOf<Pair<String, String?>>("Any" to null) + repo.categories.map { it.name to it.id },
                    onSelect = { update(draft.copy(categoryId = it)) },
                )
                MenuField(
                    title = "Language",
                    value = draft.language,
                    options = listOf<Pair<String, String?>>("Any" to null) + languages.map { it to it },
                    onSelect = { update(draft.copy(language = it)) },
                )
                FormatPicker(draft.format) { update(draft.copy(format = it)) }
                LengthSection(draft.lengthHours) { update(draft.copy(lengthHours = it)) }
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    ToggleRow("Friends are Reading", draft.friendsReading) { update(draft.copy(friendsReading = it)) }
                    ToggleRow("Most Listened", draft.mostListened) { update(draft.copy(mostListened = it)) }
                }
            }
            ExplorePillButton("Filter", height = 48.dp, fillsWidth = true) {
                close { onApply(draft) }
            }
        }
    }
}

@Composable
private fun MenuField(title: String, value: String?, options: List<Pair<String, String?>>, onSelect: (String?) -> Unit) {
    val colors = AppTheme.colors
    var expanded by remember { mutableStateOf(false) }
    Box {
        Row(
            Modifier
                .fillMaxWidth()
                .height(40.dp)
                .background(colors.background, RoundedCornerShape(Radius.lg - 4.dp))
                .pressable { expanded = true }
                .padding(horizontal = Spacing.sm),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                value ?: title,
                style = AppTheme.type.base,
                color = if (value != null) colors.foreground else colors.foregroundMuted,
                modifier = Modifier.weight(1f),
            )
            KitIcon("icon-chevron-down", size = 16.dp, tint = colors.foregroundMuted)
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }, containerColor = colors.elevated) {
            options.forEach { (label, id) ->
                DropdownMenuItem(
                    text = { Text(label, style = AppTheme.type.base, color = colors.foreground) },
                    onClick = { expanded = false; onSelect(id) },
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FormatPicker(selection: ExploreFormat, onSelect: (ExploreFormat) -> Unit) {
    val colors = AppTheme.colors
    SingleChoiceSegmentedButtonRow(Modifier.width(237.dp)) {
        ExploreFormat.entries.forEachIndexed { index, format ->
            SegmentedButton(
                selected = format == selection,
                onClick = { onSelect(format) },
                shape = SegmentedButtonDefaults.itemShape(index, ExploreFormat.entries.size),
                icon = {},
                colors = segmentedColors(),
                label = { Text(format.title, style = AppTheme.type.smMedium, maxLines = 1) },
            )
        }
    }
}

/** Segmented button colors shared by the Explore and Bookshelf pickers. */
@Composable
internal fun segmentedColors() = SegmentedButtonDefaults.colors(
    activeContainerColor = AppTheme.colors.muted,
    activeContentColor = AppTheme.colors.foreground,
    activeBorderColor = AppTheme.colors.border,
    inactiveContainerColor = Color.Transparent,
    inactiveContentColor = AppTheme.colors.foreground(0.7f),
    inactiveBorderColor = AppTheme.colors.border,
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun LengthSection(range: ClosedFloatingPointRange<Float>, onChange: (ClosedFloatingPointRange<Float>) -> Unit) {
    val colors = AppTheme.colors
    val bounds = ExploreFilter.LENGTH_BOUNDS
    val upper = range.endInclusive.roundToInt()
    val top = if (range.endInclusive >= bounds.endInclusive) "$upper+" else "$upper"
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
        Row {
            Text("Length", style = AppTheme.type.sm, color = colors.foreground, modifier = Modifier.weight(1f))
            Text("${range.start.roundToInt()} - $top hour", style = AppTheme.type.sm, color = colors.foreground)
        }
        AppRangeSlider(
            value = range,
            onValueChange = { new ->
                val low = new.start.roundToInt().toFloat()
                val high = new.endInclusive.roundToInt().toFloat()
                if (high - low >= 1f) onChange(low..high)
            },
            valueRange = bounds,
            steps = (bounds.endInclusive - bounds.start).toInt() - 1,
            color = colors.primary,
            trackColor = colors.muted,
        )
    }
}

@Composable
private fun ToggleRow(title: String, checked: Boolean, onChange: (Boolean) -> Unit) {
    val colors = AppTheme.colors
    Row(Modifier.fillMaxWidth().height(36.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(title, style = AppTheme.type.sm, color = colors.foreground, modifier = Modifier.weight(1f))
        Switch(
            checked = checked,
            onCheckedChange = onChange,
            colors = SwitchDefaults.colors(
                checkedTrackColor = colors.primary,
                checkedThumbColor = colors.primaryForeground,
                checkedBorderColor = colors.primary,
                uncheckedTrackColor = colors.muted,
                uncheckedThumbColor = colors.foreground(0.6f),
                uncheckedBorderColor = colors.border,
            ),
        )
    }
}

/** Sort sheet with a single-selection radio list. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ExploreSortSheet(sort: ExploreSort, onSelect: (ExploreSort) -> Unit, onDismiss: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()

    fun close() {
        scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
    }

    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = sheetState, containerColor = colors.elevated) {
        Column(
            Modifier.fillMaxWidth().padding(PaddingValues(start = Spacing.md, end = Spacing.md, bottom = Spacing.md)),
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            ExploreSheetHeader("Sort by") { close() }
            Column(Modifier.selectableGroup()) {
                ExploreSort.entries.forEach { option ->
                    val selected = option == sort
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .height(48.dp)
                            .selectable(selected = selected, role = Role.RadioButton) {
                                if (!selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                onSelect(option)
                                scope.launch {
                                    delay(250)
                                    close()
                                }
                            },
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                    ) {
                        RadioButton(
                            selected = selected,
                            onClick = null,
                            colors = RadioButtonDefaults.colors(
                                selectedColor = colors.primary,
                                unselectedColor = colors.foreground(0.4f),
                            ),
                        )
                        Text(option.title, style = AppTheme.type.sm, color = colors.foreground)
                    }
                }
            }
            Spacer(Modifier.height(Spacing.xs))
        }
    }
}
