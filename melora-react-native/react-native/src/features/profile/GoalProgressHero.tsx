import { LinearGradient } from 'expo-linear-gradient';
import { memo } from 'react';
import { StyleSheet, View } from 'react-native';
import Svg, { Defs, Ellipse, Path, RadialGradient, Stop } from 'react-native-svg';

import { Radius, useColors } from '@/theme';
import { AppText, KitImage } from '@/ui';

import { useTween } from './shared';

const WIDTH = 370;
const HEIGHT = 198;
const CENTER = { x: 189, y: 169.5 };
const RING_CENTER = { x: 189, y: 176.5 };
const ARC_RADIUS = 95.5;
const ARC_LENGTH = Math.PI * ARC_RADIUS;

const covers = [
  { name: 'cover-1984', w: 84, h: 100, angle: 22, x: 321, y: 102 },
  { name: 'cover-dune', w: 96, h: 114, angle: 12, x: 229.5, y: 82 },
  { name: 'cover-the-two-towers', w: 88, h: 112, angle: -14, x: 148.5, y: 97.5 },
  { name: 'cover-ikigai', w: 80, h: 100, angle: -20, x: 92.5, y: 138 },
];

const emojis = [
  { text: '\u{1F4EE}', size: 34, x: 36, y: 131 },
  { text: '\u{1F9E0}', size: 28, x: 84, y: 46 },
  { text: '\u{1F516}', size: 28, x: 339, y: 111 },
  { text: '\u{1F4D5}', size: 28, x: 280, y: 47 },
];

const glows = [
  { color: '#F472B6', x: 10, y: 103, w: 146, h: 122 },
  { color: '#38BDF8', x: 117, y: 9, w: 132, h: 64 },
  { color: '#FB923C', x: 227, y: 83, w: 116, h: 95 },
];

const rings = [
  { diameter: 435, width: 34 },
  { diameter: 363, width: 28 },
];

/**
 * Half-arc progress hero: translucent rings, fanned book covers, emoji and soft
 * glows behind a dark core that shows the completed percentage. The artwork is
 * laid out on a 370 pt canvas and stays centered while the card fills the width.
 */
export function GoalProgressHero({ progress }: { progress: number }) {
  const colors = useColors();
  const fill = colors.isDark ? '#1A1B1F' : '#FFFFFF';
  const clear = colors.isDark ? 'rgba(26,27,31,0)' : 'rgba(255,255,255,0)';
  return (
    <View
      accessible
      accessibilityLabel="Goal progress"
      accessibilityValue={{ text: `${Math.round(progress * 100)}%` }}
      style={{
        width: '100%',
        height: HEIGHT,
        alignItems: 'center',
        overflow: 'hidden',
        borderRadius: Radius.lg,
        backgroundColor: fill,
        borderWidth: StyleSheet.hairlineWidth,
        borderColor: colors.border,
      }}>
      <Art ringColor={colors.fg(0.1)} />
      <Core progress={progress} />
      <LinearGradient colors={[clear, fill]} style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 80 }} pointerEvents="none" />
    </View>
  );
}

const Art = memo(function Art({ ringColor }: { ringColor: string }) {
  return (
    <View style={{ width: WIDTH, height: HEIGHT }}>
      <Svg width={WIDTH} height={HEIGHT} style={StyleSheet.absoluteFill}>
        <Defs>
          {glows.map((g, i) => (
            <RadialGradient key={i} id={`glow${i}`} cx="50%" cy="50%" rx="50%" ry="50%">
              <Stop offset="0" stopColor={g.color} stopOpacity={0.5} />
              <Stop offset="0.55" stopColor={g.color} stopOpacity={0.3} />
              <Stop offset="1" stopColor={g.color} stopOpacity={0} />
            </RadialGradient>
          ))}
        </Defs>
        {glows.map((g, i) => (
          <Ellipse key={i} cx={g.x + g.w / 2} cy={g.y + g.h / 2} rx={g.w / 2 + 20} ry={g.h / 2 + 20} fill={`url(#glow${i})`} />
        ))}
      </Svg>

      {rings.map((r) => (
        <Ring key={r.diameter} diameter={r.diameter} width={r.width} color={ringColor} />
      ))}

      {emojis.map((e) => (
        <AppText
          key={e.text}
          style={{
            position: 'absolute',
            left: e.x - e.size,
            top: e.y - e.size,
            width: e.size * 2,
            height: e.size * 2,
            lineHeight: e.size * 2,
            fontSize: e.size,
            textAlign: 'center',
          }}>
          {e.text}
        </AppText>
      ))}

      {covers.map((c) => (
        <View
          key={c.name}
          style={{
            position: 'absolute',
            left: c.x - c.w / 2,
            top: c.y - c.h / 2,
            width: c.w,
            height: c.h,
            borderRadius: 6,
            overflow: 'hidden',
            transform: [{ rotate: `${c.angle}deg` }],
          }}>
          <KitImage name={c.name} style={{ width: c.w, height: c.h }} />
        </View>
      ))}

      <Ring diameter={305} width={22} color={ringColor} />

      <View
        style={{
          position: 'absolute',
          left: CENTER.x - 86.5,
          top: CENTER.y - 86.5,
          width: 173,
          height: 173,
          borderRadius: 86.5,
          backgroundColor: 'rgba(0,0,0,0.88)',
        }}
      />
    </View>
  );
});

function Ring({ diameter, width, color }: { diameter: number; width: number; color: string }) {
  return (
    <View
      pointerEvents="none"
      style={{
        position: 'absolute',
        left: RING_CENTER.x - diameter / 2,
        top: RING_CENTER.y - diameter / 2,
        width: diameter,
        height: diameter,
        borderRadius: diameter / 2,
        borderWidth: width,
        borderColor: color,
      }}
    />
  );
}

/** The percentage and the animated half-arc, drawn above the core. */
function Core({ progress }: { progress: number }) {
  const shown = useTween(Math.min(1, Math.max(0, progress)), 200, 1000);
  const arc = `M ${CENTER.x - ARC_RADIUS} ${CENTER.y} A ${ARC_RADIUS} ${ARC_RADIUS} 0 0 1 ${CENTER.x + ARC_RADIUS} ${CENTER.y}`;
  return (
    <View style={{ position: 'absolute', width: WIDTH, height: HEIGHT, top: 0 }} pointerEvents="none">
      <View style={{ position: 'absolute', left: CENTER.x - 60, width: 120, top: 144 - 27, alignItems: 'center', gap: 4 }}>
        <AppText style={{ color: '#FFFFFF', fontSize: 28, fontWeight: '600', fontVariant: ['tabular-nums'] }}>
          {`${Math.round(shown * 100)}%`}
        </AppText>
        <AppText variant="xs" color="rgba(255,255,255,0.7)">
          Completed
        </AppText>
      </View>
      <Svg width={WIDTH} height={HEIGHT} style={StyleSheet.absoluteFill}>
        <Path d={arc} stroke="rgba(255,255,255,0.22)" strokeWidth={6} strokeLinecap="round" fill="none" />
        {shown > 0.001 ? (
          <Path
            d={arc}
            stroke="#FFFFFF"
            strokeWidth={6}
            strokeLinecap="round"
            fill="none"
            strokeDasharray={`${ARC_LENGTH} ${ARC_LENGTH}`}
            strokeDashoffset={ARC_LENGTH * (1 - shown)}
          />
        ) : null}
      </Svg>
    </View>
  );
}
