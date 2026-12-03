---
name: "Ryoku Overview: City Pop Sleeve"
description: "The workspace overview as a 1980s Japanese city pop album sleeve: a sky that keeps the time over a pool-aqua sea, workspaces standing on the horizon as postcards."
colors:
  coral: "#f08c78"
  peach: "#f6c7a6"
  aqua: "#62d6cf"
  foam: "#bff4ef"
  lavender: "#9b8fd6"
  cobalt: "#2f53c4"
  navy: "#0e1638"
  chrome: "#f7f4ee"
  tile-bg: "#17204a"
  ink-soft: "#0e1638d9"
  shadow-ink: "#0e163833"
  navy-veil: "#0e16388c"
  navy-veil-strong: "#0e1638b8"
  chrome-soft: "#f7f4eedb"
  chrome-subtle: "#f7f4eec7"
  chrome-line: "#f7f4ee57"
  chrome-line-strong: "#f7f4ee99"
typography:
  display:
    fontFamily: "Michroma"
    fontSize: "10.5vh"
    fontWeight: 400
    lineHeight: 1
    letterSpacing: "0px"
  headline:
    fontFamily: "Zen Maru Gothic"
    fontSize: "24px"
    fontWeight: 500
    lineHeight: 1.3
  numeral:
    fontFamily: "Michroma"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: 1
  title:
    fontFamily: "Zen Maru Gothic"
    fontSize: "18px"
    fontWeight: 400
    lineHeight: 1.3
  body:
    fontFamily: "Zen Maru Gothic"
    fontSize: "15px"
    fontWeight: 500
    lineHeight: 1.3
  small:
    fontFamily: "Zen Maru Gothic"
    fontSize: "13px"
    fontWeight: 400
    lineHeight: 1.3
  arc-hour:
    fontFamily: "Michroma"
    fontSize: "10px"
    fontWeight: 400
    letterSpacing: "1px"
  label:
    fontFamily: "Michroma"
    fontSize: "10px"
    fontWeight: 400
    letterSpacing: "2.4px"
rounded:
  tile: "6px"
  card: "18px"
  frame: "24px"
  pill: "9999px"
spacing:
  hairline: "4px"
  frame: "6px"
  tight: "10px"
  caption-drop: "20px"
  rail-gap: "28px"
  margin: "40px"
  card-gap: "40px"
components:
  workspace-card:
    backgroundColor: "{colors.navy}"
    rounded: "{rounded.card}"
    width: "29vw"
  postcard-frame:
    backgroundColor: "{colors.chrome}"
    rounded: "{rounded.frame}"
    padding: "6px"
  window-tile:
    backgroundColor: "{colors.tile-bg}"
    rounded: "{rounded.tile}"
  window-title-pill:
    backgroundColor: "{colors.navy-veil-strong}"
    textColor: "{colors.chrome}"
    typography: "{typography.small}"
    rounded: "{rounded.pill}"
  window-close:
    backgroundColor: "{colors.navy-veil-strong}"
    textColor: "{colors.chrome}"
    rounded: "{rounded.pill}"
    size: "24px"
  window-close-hover:
    backgroundColor: "{colors.coral}"
    textColor: "{colors.chrome}"
    rounded: "{rounded.pill}"
    size: "24px"
  desktop-pill:
    textColor: "{colors.chrome}"
    typography: "{typography.body}"
    rounded: "{rounded.pill}"
    height: "34px"
    padding: "0 12px"
  desktop-pill-viewed:
    backgroundColor: "{colors.chrome}"
    textColor: "{colors.navy}"
    typography: "{typography.body}"
    rounded: "{rounded.pill}"
    height: "34px"
  app-chip:
    backgroundColor: "{colors.chrome}"
    rounded: "{rounded.pill}"
    size: "28px"
  arc-hour-chip:
    backgroundColor: "{colors.navy-veil}"
    textColor: "{colors.chrome}"
    typography: "{typography.arc-hour}"
    rounded: "{rounded.pill}"
    padding: "3px 6px"
  arc-end-chip:
    backgroundColor: "{colors.navy-veil-strong}"
    textColor: "{colors.chrome}"
    typography: "{typography.arc-hour}"
    rounded: "{rounded.pill}"
    padding: "3px 6px"
  weather-chip:
    backgroundColor: "{colors.navy-veil}"
    textColor: "{colors.chrome}"
    typography: "{typography.body}"
    rounded: "{rounded.pill}"
    padding: "6px 14px"
  stat-item:
    textColor: "{colors.chrome}"
    typography: "{typography.body}"
    width: "132px"
  play-button:
    backgroundColor: "{colors.navy}"
    textColor: "{colors.chrome}"
    rounded: "{rounded.pill}"
    size: "46px"
  play-button-hover:
    backgroundColor: "{colors.coral}"
    textColor: "{colors.chrome}"
    rounded: "{rounded.pill}"
    size: "46px"
  record-cover:
    backgroundColor: "{colors.navy}"
    rounded: "{rounded.tile}"
    size: "56px"
---

# Design System: Ryoku Overview, City Pop Sleeve

> **Scope.** This file records the visual world of ONE surface: the full-screen workspace overview (`ryoku/shell/quickshell/shell/modules/overview/`). The rest of the Ryoku desktop keeps its own house style, described in `docs/ui-ux.md`; this file does not replace it and nothing here applies outside the overview. The overview still borrows the house motion tokens and spacing primitives (`Ryoku.Ui.Singletons.Tokens`) so it opens and glides like the rest of the desktop.
>
> **Platform.** Native Qt Quick / QML on Quickshell, not web. The source of truth is `Singletons/Theme.qml` (palette, faces, type ramp, geometry), `Singletons/Daylight.qml` (sky and sea by hour) and `Singletons/Motion.qml`. There are no CSS custom properties; the values below are the QML values. Every pixel value is multiplied at runtime by the surface scale `s` (monitor scale × font scale × UI scale), so read "15px" as `15 * s`. Sizes written in `vh`/`vw` are fractions of the monitor (`height * 0.105`, `width * 0.29`). Colors with an 8-digit hex carry the alpha the QML sets with `Qt.alpha()`.

## Overview

**Creative North Star: "The City Pop Sleeve"**

The workday set as a 1980s Japanese city pop album sleeve. An airbrushed sky runs cobalt to lavender to peach by day and navy by night, meets a pool-aqua sea at one chrome-white horizon (the sea deepening toward the viewer), and a coral sun on a half-circle arc keeps the time from 06 to 18 (a chrome crescent walks the same arc at night). Every workspace is a postcard in a chrome frame, standing on the horizon and casting a hard flat shadow on the water away from the sun. The sky is the clock: its gradient and the sun's place follow the real hour.

Density is low and the hierarchy comes from scale contrast alone. The clock is the one large thing on screen; everything else is set small, in two faces. The scene is the background; there is no blurred wallpaper, no glass, no grid of thumbnails. Selection is light, not chrome: the centred card is the one the sun's coral rim touches, and side cards sink back under a navy haze.

Confirmed rejections (from the direction contract): the category default (a grid of thumbnails over a blurred wallpaper), blurred surfaces and shadows, neon.

**Key Characteristics:**
- One horizon at 58% of the screen height governs every element.
- Sky and sea colors are keyframed by the hour, never fixed; the sea's near band is always deep enough for chrome ink.
- Postcards: chrome 6px frame, 18px corners, flat unblurred shadows cast away from the sun, which `Daylight.sunSide` steers.
- Two faces: Michroma for the clock, numerals and tracked micro labels; Zen Maru Gothic for language.
- Coral sunlight is the single selection mark.
- A workspace that changed while unseen holds an aqua glow until looked at.

## Colors

A warm-and-cool sleeve palette: coral and peach sunlight against cobalt, lavender and aqua, held together by deep navy ink and a warm chrome white.

### Primary
- **Sleeve Coral** (coral): the sun's disc, the rim light around the centred card (90% alpha, blurred 54px), the dot under the desktop pill that is on screen, the weather dot by day, and the fill a press target takes under the pointer (play button, window close). Coral is sunlight; it lands only where the sun would.
- **Haze Peach** (peach): the sun's radial haze (75% to 35% to 0 alpha over a 120px radius), the 2px border on the centred postcard's frame, and the sky's horizon band at dawn and noon.

### Secondary
- **Pool Aqua** (aqua): the noon sea top and the glow of a workspace that changed while unseen (an 18px blurred halo).
- **Sea Foam** (foam): the fill of that changed-workspace dot, ringed 2px in aqua.

### Tertiary
- **Sleeve Lavender** (lavender): the sky's middle band at dawn and the weather dot at night.
- **Sleeve Cobalt** (cobalt): the top of the noon sky (Daylight's 12:00 keyframe).

### Neutral
- **Midnight Navy** (navy): the ink for captions on the daytime sea, the card's base behind the wallpaper, the haze over side cards (32% alpha), dark discs (play button, record cover), and the source of every shadow tint.
- **Navy Veil** (navy-veil, navy at 55%): the capsule under small chrome text that sits on the sky and must hold at every hour: the 09, 12 and 15 hour chips on the arc and the weather chip.
- **Navy Veil Strong** (navy-veil-strong, navy at 72%): the heavier capsule for small chrome text over a busy ground: the 06 and 18 hour chips where they cross the sun's disc, the window title capsule and the window close disc over captures.
- **Sleeve Chrome** (chrome): the postcard frames, the horizon line (90%), the sun arc (85% solid for the day gone, 70% dotted for the day to come), the clock face, the night crescent, app chips, the viewed desktop pill, the ink on the sky, the ink of the captions on the night sea, and at every hour the ink of the bottom rail and now playing.
- **Chrome Soft** (chrome-soft, chrome at 86%): secondary text on the deep band of the sea (rail labels and notes, media times, "Paused"). Secondary caption ink on the night sea takes chrome at 90%.
- **Ink Soft** (ink-soft, navy at 85%): `Theme.inkSoft`, the components' default secondary ink only; the scene overrides it everywhere it draws. Secondary text on the daytime open sea (window counts, the focused app's name) is full navy, since a softened navy loses contrast on the noon aqua. Meter and progress tracks are not a token: each takes its own ink at 16%, so on the deep band they are chrome at 16%.
- **Shadow Ink** (shadow-ink, navy at 20%): every cast shadow: postcard shadows, the clock's shadow, the record cover's shadow.
- **Tile Night** (tile-bg): the fill behind a window tile before its capture lands, and the carried-window ghost.
- **Chrome Lines** (chrome-line, chrome-line-strong, chrome-subtle): hairlines and controls over window captures.

### Sky and sea keyframes

The sky (top, middle, horizon) and the sea (top, bottom) are mixed linearly between keyframes at 00, 05, 07, 12, 17, 19, 21 and 24 h; the full table is in the sidecar (`extensions.daylight`). Noon reads cobalt over peach above an aqua sea; 19:00 reads navy-purple over coral above teal; 21:00 to 05:00 is navy over a dark teal sea. The sea's gradient runs sea top at the horizon, sea bottom at half its depth, then `seaDeep` (sea bottom mixed 55% toward navy) from 72% to the screen's foot: the deep band the bottom rail stands on.

### Named Rules
**The Daylight Rule.** Sky and sea are never a fixed color. They come from Daylight's keyframes by the hour. Captions on the open sea are navy by day, secondary lines included, and flip to chrome from 19:00 to 06:00 (`darkSea`; secondary lines to chrome at 90%). Anything on the deep band (the bottom rail, its hairline, now playing) is inked in chrome at every hour.

**The One Sun Rule.** Coral is sunlight. It marks the selected card's rim, the sun, the desktop on screen and a press target under the pointer, and nothing else. A second selection color is never added.

## Typography

**Display Font:** Michroma (vendored `fonts/Michroma-Regular.ttf`, SIL OFL)
**Body Font:** Zen Maru Gothic Regular and Medium (vendored `fonts/ZenMaruGothic-*.ttf`, SIL OFL)
**Label Font:** Michroma, tracked

**Character:** A wide geometric techno-grotesque for anything read as a number or a tag, against a soft rounded Gothic for anything read as language: the sleeve's credit block, set by a typesetter, not by a system UI.

### Hierarchy
- **Display** (Michroma 400, 10.5% of screen height, about 113px at 1080p): the clock only, in chrome, with its shadow. An AM/PM meridiem sits beside it in Michroma 18px tracked 2.4px.
- **Headline** (Zen Maru Gothic 500, 24px): the date under the clock, set large so it keeps 3:1 on the paler sky.
- **Numeral** (Michroma 400, 22px): the workspace number under each card.
- **Title** (Zen Maru Gothic 400, 18px): the "Empty workspace" line on a card.
- **Body** (Zen Maru Gothic 500, 15px): stat values, the focused window's title, the song credit, the weather, desktop pill numbers.
- **Small** (Zen Maru Gothic 400, 13px): window counts, notes ("charging"), the window title pill; "Paused" on the progress line takes it at Medium.
- **Arc hour** (Michroma 400, 10px, tracking 1px): the 06, 09, 12, 15, 18 labels on the sun arc, chrome on a navy capsule so they hold over any hour of the sky (navy veil for 09, 12 and 15; navy veil strong for 06 and 18, which cross the sun's disc).
- **Label** (Michroma 400, 10px, tracking 2.4px, uppercase text): rail labels (BATTERY, CPU, MEMORY, WI-FI, VOLUME), the DESKTOP tag, the focused app name, media times.

### Named Rules
**The Two Faces Rule.** Michroma sets the clock, numerals and tracked micro labels; Zen Maru Gothic sets language. Both ship with the module so the sleeve never falls back to the platform sans.

**The One Large Thing Rule.** The clock is the only display-size text. Every other line stays at 24px or below.

## Layout

The screen is cut by one horizon at 58% of its height (`horizonY = round(height * 0.58)`). Above it: the sky with the clock block top left (40px margin, 40px from the top), the desktop pills top right (48px from the top), and the sun arc: a full half circle centred on the horizon at the screen's middle, radius `horizonY - 64px`. The 09, 12 and 15 hour chips stand 30px outside the arc (`Sky.qml`); 06 and 18 sit centred on the arc's two ends, 8px above the horizon, and belong to the sun's layer (`Sun.qml`) so they read over the cards and over the sun's disc when it stands at either end. On it: the workspace postcards standing on their bottom edge. Below it: captions hang 20px under the horizon; the sun's glints (16 chrome dashes, 12px apart, tapering 40px to 16px) start 100px under the horizon so they run beneath the captions; on the deep band a chrome hairline (70%) runs 118px above the bottom edge between the 40px margins, and the bottom rail holds the status readings on the left (34px from the bottom, 28px apart, each 132px wide) and now playing on the right (30px from the bottom).

Stacking: sky and sea at the back, postcards (z 10 down by distance), the sun layer (the sun or moon and the 06 and 18 chips; fades in with the zoom), captions (15), then the clock, desktop pills and bottom rail (20). The sun layer sits at z 9.5 while the zoom runs (under the card growing back from the screen, over the side cards) and at z 12 once the row is at rest, above every card, so the time stays readable when the sun is low behind them.

The postcard row is a carousel along the horizon: the centred card is 29% of the screen width (aspect of the monitor), cards one place away and beyond are scaled to 0.46, with a 40px gap. Cards are laid out once at the large size and placed by scale, so the glide and the zoom never resize a clipped layer. Captions keep one size under every card so the row reads as a list.

### Named Rules
**The One Horizon Rule.** Everything stands on, hangs from or arcs over the horizon. A new element is placed relative to `horizonY`, never floated free in the sky or the sea.

## Elevation & Depth

Depth is a lit scene, not a stack of surfaces. Objects cast flat, hard-edged, unblurred shadows in shadow ink, steered by one value, `Daylight.sunSide` (-1 sun low on the left at 06:00, 0 overhead, 1 low on the right at 18:00), and hidden once the sun has set; and the only soft edges in the world belong to light: the sun's haze, the coral rim light and the aqua glow of an unseen change. Side cards recede under a navy haze (32% alpha × distance) instead of lifting the centre card.

### Shadow Vocabulary
- **Postcard cast shadow** (a flat parallelogram in shadow ink under the card's bottom edge; length `cardHeight * (0.10 + 0.22 * sunLow)`, skewed `-sunSide * length * 1.2`): long and raked when the sun is low, short at noon, gone after sunset.
- **Clock shadow** (the clock text repeated in shadow ink, offset `-sunSide * 3.5%` x and `+3.5%` y of the clock size, no blur; hidden after sunset).
- **Record cover shadow** (shadow ink rectangle offset `-sunSide * 4px` x, +4px y, no blur; hidden after sunset).
- **Sun rim light** (coral at 90%, blur 54px, spread 2px, offset `sunSide * 10px` x toward the sun and -8px y; no lean at night): the selection mark.
- **Unseen glow** (aqua, blur 18px, round, 22px): a changed workspace's dot.
- **Sun haze** (radial peach, 75% to 0 over 120px).

### Named Rules
**The Cast Shadow Rule.** A shadow is flat, unblurred, in shadow ink, falls away from the sun by `Daylight.sunSide`, and is gone after sunset. Blur belongs only to light (haze, rim, glow), never to a shadow or a surface.

## Shapes

Rounded rectangles and circles, nothing sharp and nothing pill-stretched on content. Postcards have 18px corners (three times the house radius) inside a chrome frame 6px thick, whose outer corner is 24px. Window tiles and the record cover use 6px. Everything interactive and small is a full circle or capsule: app chips, desktop pills, the weather chip, the arc's hour chips, the play button, the window close disc, meter tracks. Glyphs (plus, close cross, play triangle, pause bars, media mark) are drawn from rectangles and paths, never icon fonts. The sun arc is a 1.5px chrome stroke, solid for the day gone and dotted (dash 1, gap 5) for the day to come, with 10px ticks every three hours and 6px ticks every hour. The "new workspace" card is see-through: a dashed outline (dash 4, gap 3) in chrome at 75%, 2px, over a chrome 10% fill, with a drawn 3px plus. Centred, it goes full chrome at 3px over a chrome 20% fill; as a drop target it goes full chrome over the 20% fill at 2px.

## Components

### Workspace Postcard (signature)
- **Shape:** 18px corners on the face, 6px chrome frame at 24px outer corners.
- **Content:** the wallpaper cropped to the card, every window at its real place as a window tile.
- **Selected:** centred, full size, under the coral rim light, frame bordered 2px in peach. Its windows answer the pointer only once the open zoom has settled.
- **Side:** scaled to 0.46 and dimmed by the navy haze; a click brings it to the centre.
- **Drop target:** while a window is carried over it, the rim light turns chrome and the frame takes the peach border.
- **New workspace card:** takes no rim light, since the glow would fill its see-through face; its dashed outline carries the selection instead (see Shapes).
- **Changed:** a 22px foam dot ringed in aqua with an aqua glow on its top-right corner until the workspace is seen.
- **Motion:** open and close are one zoom: the current workspace shrinks from the whole screen into its card (600ms, standard curve) and grows back.

### Workspace Caption
The number in Michroma 22px, up to five circular 28px chrome app chips with 17px icons, and the window count right-aligned in Zen Maru 13px. Under the centred card only, a second line: the focused app's name as a tracked Michroma label and the window title in Zen Maru 15px Medium, fading in past half nearness.

### Window Tile
- **Rest:** a one-shot capture on a 6px-cornered tile; tile night with the app icon until the capture lands.
- **Hover:** scales to 1.025, takes a 2px chrome ring standing 4px off its edge, shows its title in a navy capsule (72%) with a chrome hairline, and reveals the close disc.
- **Close:** a 24px disc, navy 72% with a chrome-60% hairline and a drawn chrome cross; under the pointer it fills coral.
- **Drag:** the carried tile drops to 25% opacity and a 180px ghost with a 2px chrome ring follows the pointer.

### Desktop Pills
A tracked DESKTOP label, then 34px capsules with 1.5px chrome borders (75%). The viewed desktop is filled chrome with navy ink; hover fills chrome at 18%; the desktop on screen keeps a 6px coral dot beneath its pill; the trailing pill draws a plus.

### Sun Arc
The sky's clock face. A half circle on the horizon, solid chrome for the day gone and dotted for the day to come, with hour ticks and an hour chip every three hours: 09, 12 and 15 on the navy veil outside the arc, 06 and 18 on the strong veil at the arc's ends, drawn with the sun above the cards. The sun (a 52px coral disc in a 120px peach haze) rides it from 06 to 18; from 18 to 06 a 40px chrome crescent walks the same arc. Sun, moon and the end chips are their own layer (`Sun.qml`), below the zooming card while the zoom runs and above every postcard at rest; they fade in with the open zoom.

### Clock Block
The display clock with its cast shadow, the date in headline, and the weather on a navy capsule (55%) with a coral (day) or lavender (night) dot.

### Status Rail
Five readings on the deep band, inked in chrome: a tracked Michroma label in chrome soft, a Zen Maru value in chrome with an optional quiet note, and a 96 × 2.5px meter (track the ink at 16%, fill in full ink, width eased over 300ms).

### Now Playing
On the deep band, inked in chrome, with no label above it. A 56px navy record cover with its cast shadow (album art, or a plain media mark of three drawn chrome bars when the player sends none, never anything that could pass for art), the credit line (title, then artist), a progress line with Michroma times that the word "Paused" joins when paused, and a 46px navy play button that turns coral under the pointer.

## Do's and Don'ts

### Do:
- **Do** take every color, face and radius from `Theme.qml`, and the sky and sea from `Daylight.qml`; multiply every size by the surface scale `s`.
- **Do** place new elements relative to the horizon at 58% of the height.
- **Do** cast shadows flat and unblurred in shadow ink, offset by `Daylight.sunSide` away from the sun, and drop them after sunset.
- **Do** flip caption ink on the open sea from navy to chrome when the sea is dark (19:00 to 06:00); ink anything on the deep band in chrome at every hour.
- **Do** set small chrome text that sits on the sky over a navy-veil capsule (navy at 55%) when it must hold at every hour, as the arc hours and the weather do; step up to navy at 72% where it crosses the sun or a capture.
- **Do** keep the clock the only large type, and use Michroma only for numbers, the clock and tracked labels.
- **Do** draw glyphs from shapes; use real app icons only for apps.
- **Do** use the shared motion tokens via `Motion.qml` (140ms fast, 300ms standard, 90ms highlight, 400ms glide, 600ms zoom) and collapse them to 0 when reduced motion or power saving is on.

### Don't:
- **Don't** blur a shadow or a surface, or put the overview on a blurred wallpaper; soft edges are for light only.
- **Don't** add a second selection mark or a second accent; coral sunlight is the selection.
- **Don't** use neon or saturated glow outside the coral rim and the aqua unseen glow.
- **Don't** set language in Michroma or numbers in the platform sans.
- **Don't** apply this palette or these faces to the rest of the Ryoku desktop; the house style in `docs/ui-ux.md` governs everything outside the overview.
