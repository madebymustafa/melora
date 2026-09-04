package com.example.audiobook.feature.kids

import android.graphics.ImageDecoder
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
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
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.GlassButton
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.profile.KitSheet
import com.example.audiobook.feature.profile.SheetHeader
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

// region Models

/** A child profile created in Kids Mode (local only). */
internal data class KidProfile(
    val id: String = java.util.UUID.randomUUID().toString(),
    val name: String,
    val ageRange: KidAgeRange,
    val photo: ImageBitmap? = null,
)

internal enum class KidAgeRange(val label: String) { Toddler("3–5"), Kid("6–8"), Preteen("9–12") }

/** Round kid avatar: the kit's 3D ghost picture, or a picked photo. */
@Composable
private fun KidAvatar(size: Dp, photo: ImageBitmap? = null) {
    if (photo != null) {
        Image(
            photo, contentDescription = null, contentScale = ContentScale.Crop,
            modifier = Modifier
                .size(size)
                .clip(CircleShape)
                .border(0.5.dp, AppTheme.colors.border, CircleShape),
        )
    } else {
        KitImage("kid-avatar-ghost", Modifier.size(size), contentScale = ContentScale.Fit)
    }
}

// endregion

/**
 * Kids Mode entry: an empty state that leads to profile creation, then a list
 * of profiles with access to parental controls.
 */
@Composable
fun KidsModeScreen() {
    val nav = LocalNavigator.current
    val profiles = remember { mutableStateListOf<KidProfile>() }
    var showCreate by remember { mutableStateOf(false) }

    AppScreen(title = "Kids Mode", titleStyle = TitleStyle.Inline) { padding ->
        AnimatedContent(
            targetState = profiles.isEmpty(),
            transitionSpec = { fadeIn(tween(Motion.SMOOTH)) togetherWith fadeOut(tween(Motion.SMOOTH / 2)) },
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
            label = "kids",
        ) { empty ->
            if (empty) {
                EmptyState(onAdd = { showCreate = true })
            } else {
                ProfileList(
                    profiles = profiles,
                    onParental = { nav.push(ParentalControlRoute) },
                    onAdd = { showCreate = true },
                )
            }
        }
    }

    if (showCreate) {
        KitSheet(onDismiss = { showCreate = false }) { dismiss ->
            CreateKidProfile(onCreate = { profiles.add(it) }, onClose = dismiss)
        }
    }
}

// region Empty

@Composable
private fun EmptyState(onAdd: () -> Unit) {
    Column(
        Modifier
            .fillMaxSize()
            .padding(start = Spacing.lg, end = Spacing.lg, bottom = Spacing.xs),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
    ) {
        Spacer(Modifier.weight(1f))
        StackedCards(Modifier.height(170.dp).appear())
        Column(
            Modifier.appear(100),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Text("No profiles yet", style = AppTheme.type.baseMedium, color = AppTheme.colors.foreground)
            Text(
                "Set a PIN and create your child's profile to use Kids Mode.",
                style = AppTheme.type.xs,
                color = AppTheme.colors.foregroundMuted,
                textAlign = TextAlign.Center,
            )
        }
        Spacer(Modifier.weight(1f))
        PrimaryButton("Add Profile", Modifier.appear(200), onClick = onAdd)
    }
}

@Composable
private fun StackedCards(modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    Box(modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
        for (index in 0 until 3) {
            Box(
                Modifier
                    .offset(y = ((index - 2) * 30 + 30).dp)
                    .alpha(1f - index * 0.25f)
                    .width((260 - index * 30).dp)
                    .height(64.dp)
                    .background(colors.card, shape)
                    .border(0.5.dp, colors.border, shape),
            )
        }
        Row(
            Modifier
                .width(280.dp)
                .height(72.dp)
                .background(colors.elevated, shape)
                .border(0.5.dp, colors.border, shape)
                .padding(horizontal = Spacing.md),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            KitIcon("lucide-baby", size = 20.dp, tint = colors.foreground(0.7f))
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                Box(Modifier.size(90.dp, 6.dp).background(colors.foreground(0.4f), CircleShape))
                Box(Modifier.size(140.dp, 6.dp).background(colors.foreground(0.2f), CircleShape))
            }
        }
    }
}

// endregion

// region Profiles

@Composable
private fun ProfileList(profiles: List<KidProfile>, onParental: () -> Unit, onAdd: () -> Unit) {
    Column(
        Modifier
            .fillMaxSize()
            .padding(start = Spacing.lg, end = Spacing.lg, bottom = Spacing.xs),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        LazyColumn(
            Modifier.weight(1f),
            contentPadding = PaddingValues(top = Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            itemsIndexed(profiles, key = { _, p -> p.id }) { index, profile ->
                Row(
                    Modifier
                        .appear(index * Motion.STAGGER)
                        .fillMaxWidth()
                        .background(AppTheme.colors.card, RoundedCornerShape(Radius.lg))
                        .padding(Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                ) {
                    KidAvatar(56.dp, profile.photo)
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(profile.name, style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground)
                        Text("Ages ${profile.ageRange.label}", style = AppTheme.type.sm, color = AppTheme.colors.foregroundMuted)
                    }
                }
            }
        }
        GlassButton("Parental Controls", Modifier.fillMaxWidth(), onClick = onParental)
        PrimaryButton("Add Profile", onClick = onAdd)
    }
}

// endregion

// region Create profile

/** Sheet content to create a child profile: picture, name and age range. */
@Composable
private fun CreateKidProfile(onCreate: (KidProfile) -> Unit, onClose: () -> Unit) {
    val context = LocalContext.current
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var name by remember { mutableStateOf("") }
    var age by remember { mutableStateOf<KidAgeRange?>(null) }
    var ageMenu by remember { mutableStateOf(false) }
    var photoUri by remember { mutableStateOf<Uri?>(null) }
    var photo by remember { mutableStateOf<ImageBitmap?>(null) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { if (it != null) photoUri = it }
    LaunchedEffect(photoUri) {
        val uri = photoUri ?: return@LaunchedEffect
        photo = withContext(Dispatchers.IO) {
            runCatching {
                ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.contentResolver, uri)) { decoder, _, _ ->
                    decoder.setTargetSize(192, 192)
                }.asImageBitmap()
            }.getOrNull()
        }
    }
    val canCreate = name.isNotBlank() && age != null
    val shape = RoundedCornerShape(Radius.md)

    Column(
        Modifier
            .fillMaxWidth()
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        SheetHeader("Create Profile", onClose)

        Column(
            Modifier.pressable { picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            KidAvatar(64.dp, photo)
            Text("Add Profile Picture", style = AppTheme.type.xs, color = colors.foreground(0.7f))
        }

        Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
            BasicTextField(
                value = name,
                onValueChange = { name = it },
                singleLine = true,
                textStyle = AppTheme.type.sm.copy(color = colors.foreground),
                cursorBrush = SolidColor(colors.foreground),
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words, imeAction = ImeAction.Done),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(40.dp)
                    .background(colors.cardInner, shape),
                decorationBox = { inner ->
                    Box(Modifier.padding(horizontal = Spacing.md), contentAlignment = Alignment.CenterStart) {
                        if (name.isEmpty()) Text("Name", style = AppTheme.type.sm, color = colors.foreground(0.7f))
                        inner()
                    }
                },
            )
            Box {
                Row(
                    Modifier
                        .fillMaxWidth()
                        .height(40.dp)
                        .pressable { ageMenu = true }
                        .background(colors.cardInner, shape)
                        .padding(horizontal = Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        age?.label ?: "Age",
                        style = AppTheme.type.sm,
                        color = if (age == null) colors.foreground(0.7f) else colors.foreground,
                        modifier = Modifier.weight(1f),
                    )
                    KitIcon("lucide-chevron-down", size = 16.dp, tint = colors.foreground(0.7f))
                }
                DropdownMenu(expanded = ageMenu, onDismissRequest = { ageMenu = false }, containerColor = colors.elevated) {
                    KidAgeRange.entries.forEach { option ->
                        DropdownMenuItem(
                            text = { Text(option.label, style = AppTheme.type.base) },
                            trailingIcon = if (option == age) ({ KitIcon("checkmark", size = 18.dp) }) else null,
                            onClick = {
                                ageMenu = false
                                haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                age = option
                            },
                        )
                    }
                }
            }
        }

        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Box(
                Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable(enabled = canCreate) {
                        onCreate(KidProfile(name = name.trim(), ageRange = age ?: KidAgeRange.Kid, photo = photo))
                        onClose()
                    }
                    .background(colors.primary.copy(alpha = if (canCreate) 1f else 0.5f), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text("Create Profile", style = AppTheme.type.smMedium, color = colors.primaryForeground)
            }
            Box(
                Modifier
                    .height(40.dp)
                    .pressable(onClick = onClose)
                    .padding(horizontal = Spacing.md),
                contentAlignment = Alignment.Center,
            ) {
                Text("Cancel", style = AppTheme.type.smMedium, color = colors.foreground)
            }
        }
    }
}

// endregion
