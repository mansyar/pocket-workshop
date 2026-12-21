# Phase 2 Verification — Garden Shed settings page, audio buses, and display integration

- **Track:** 20261222-signal-garden-profile-postcards — Add versioned profile save, resume, settings, and Postcards collection
- **Phase:** 2 — Garden Shed settings page, audio buses, and display integration
- **Date:** 2026-12-22
- **Branch:** feat/20261222-signal-garden-profile-postcards
- **Base commit (phase):** dc963617fc6d17f79a8f3cfd98becb503d164c8f
- **Head commit (code):** 87a4886 (P2.T2); P2.T1 is ce40ae0. This evidence file is committed in the following commit.
- **Result:** verified

## Commands

| Layer | Command | Exit | Summary |
| --- | --- | --- | --- |
| Verification (format/lint) | `gd-tools check --skip-test` (first link of the command below) | 0 | No lint issues; format passed; lint passed; tests skipped. |
| Verification (tests/coverage) | `gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered` (second link) | 0 | 318/318 tests passed in 4.92s; coverage 96.9% lines / 91.2% branches (thresholds 80% / 70%); 17 new Phase 2 tests (5 AudioDirector, 4 DisplayAdapter, 8 Garden Shed page). |
| Verification (import) | `godot --headless --path . --import` (third link) | 0 | Headless Godot 4.8 import completed; regenerated `common/i18n/sg_strings.en.translation` with the new keys and generated `.uid` sidecars for new scripts/tests. |
| Verification (exact command) | `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import` | 0 | Full chain passed synchronously in the foreground. |

Coverage detail: `games/signal_garden/ui/garden_shed_page.gd` reported only defensive/unreached UI branches/lines (246; 821-822, 825, 832-833, 894-899, 940-941, 945-946, 948) and still passed thresholds; overall coverage remains above both gates. `autoload/audio_director.gd`, `autoload/display_adapter.gd`, and `tests/**` are excluded from the coverage metric by `gd-tools.toml` but are directly covered by the headless tests listed below.

## Acceptance Criteria

| ID | Criterion | Evidence | Status |
| --- | --- | --- | --- |
| AC-5 | Settings persist immediately through ProfileStore and apply live: audio volumes/mute reach Master/SFX/Ambient buses, accessibility toggles persist, display mode persists and restores on Windows with safe headless/other-platform no-ops, and resetting progress preserves settings. | `default_bus_layout.tres`, `autoload/audio_director.gd`, `autoload/display_adapter.gd`, `games/signal_garden/ui/garden_shed_page.gd`, `tests/test_audio_director.gd`, `tests/test_display_shortcuts.gd`, `tests/test_garden_shed_page.gd`. | verified |
| FR-4 | Custom Storybook-styled Garden Shed page at 640×360 with 16px safe margin, 44×44 targets, visible focus ring, keyboard traversal, non-color state text, audio sliders + mute, reduced-motion/signal-label toggles, Windows-only display toggle, reset-progress confirmation, Resume and Back actions. | `games/signal_garden/ui/garden_shed_page.gd`, `tests/test_garden_shed_page.gd` (`test_page_builds_storybook_layout_targets_and_copy`, `test_open_close_focus_chain_and_navigation_signals`, `test_escape_cancels_dialog_or_requests_back`, `test_display_section_headless_hidden_and_override_persists`, `test_reset_confirmation_preserves_settings_and_clears_progress`). | verified |
| FR-5 | Master, SFX, and Ambient audio buses exist in the default layout; `AudioDirector` maps ProfileStore linear volume and mute to `AudioServer` and updates immediately on `settings_changed`, warning without crashing when a bus is missing. | `default_bus_layout.tres`, `project.godot` (`[audio] buses/default_bus_layout`, `AudioDirector` autoload), `autoload/audio_director.gd`, `tests/test_audio_director.gd` (all 5 tests). | verified |
| NFR-3 | Keyboard/accessibility: visible focus ring and shape/text markers on custom-drawn sliders and toggles, complete focus chain with dialog scoping and focus restoration, 44×44 minimum logical targets, custom Storybook theme variation controls only (no stock Slider/CheckButton/CheckBox). | `games/signal_garden/ui/garden_shed_page.gd` (`ShedSlider`, `ShedToggle`, `_refresh_focus_chain`, `_capture_focus`), `tests/test_garden_shed_page.gd` size/focus/copy assertions. | verified |
| NFR-4 | Robust headless/cross-platform behavior: AudioDirector and DisplayAdapter load and run in headless mode without display or audio assets; DisplayAdapter is a no-op unless non-headless Windows; missing audio buses are skipped safely; profile mutations use temporary test paths cleaned up after tests. | `tests/test_audio_director.gd` (missing busy helper, wiring), `tests/test_display_shortcuts.gd` (`test_headless_and_other_platforms_are_safe_noops`), `tests/test_garden_shed_page.gd` (headless display section hidden, temp profile cleanup). | verified |
| ProfileStore reuse | Garden Shed controls call existing ProfileStore setters immediately and reset confirmation calls `reset_progress()` while preserving every setting; UI syncs from `settings_changed` and on open. | `games/signal_garden/ui/garden_shed_page.gd` handlers/sync, `tests/test_garden_shed_page.gd` (`test_audio_controls_persist_and_sync_from_profile`, `test_accessibility_toggles_persist_and_sync`, `test_reset_confirmation_preserves_settings_and_clears_progress`). | verified |

## Evidence paths

- `default_bus_layout.tres`
- `project.godot`
- `autoload/audio_director.gd`
- `autoload/display_adapter.gd`
- `games/signal_garden/ui/garden_shed_page.gd`
- `common/i18n/sg_strings.csv`
- `common/i18n/sg_strings.en.translation`
- `tests/test_audio_director.gd`
- `tests/test_display_shortcuts.gd`
- `tests/test_garden_shed_page.gd`
- Run artifact: `.gd-tools/artifacts/5b494fb279ac420d86b70369ac36ac72/artifacts.json` (gitignored)

## Deviations

| File | Reason |
| --- | --- |
| `autoload/audio_director.gd.uid` | Godot 4.8 generates `.uid` sidecars for new scripts during `godot --headless --path . --import`; committed alongside the script. |
| `games/signal_garden/ui/garden_shed_page.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_audio_director.gd.uid` | Same Godot-generated `.uid` sidecar. |
| `tests/test_garden_shed_page.gd.uid` | Same Godot-generated `.uid` sidecar. |

No other files outside the phase Touches were changed. No new binary art was added; the page reuses `res://common/ui/storybook_theme.tres`, `WarmGardenPalette`, and `res://assets/art/ui/ui_icon_reset.png`.

## Notes — public API and signals

### `AudioDirector` (`autoload/audio_director.gd`, autoload `AudioDirector="*res://autoload/audio_director.gd"` after `ProfileStore` and `DisplayAdapter`)

- Extends `Node`; headless-safe and idempotent.
- Constants: `PROFILE_STORE_PATH = "/root/ProfileStore"`, `MASTER_BUS = "Master"`, `SFX_BUS = "SFX"`, `AMBIENT_BUS = "Ambient"`, `BUS_NAMES = ["Master", "SFX", "Ambient"]`, `MIN_VOLUME_DB = -80.0`, `DEFAULT_VOLUME = 1.0`.
- Public methods:
  - `bind_profile_store(store: Node) -> void` — binds/rebinds a ProfileStore-compatible node and deduplicates `settings_changed`.
  - `apply_profile_audio() -> void` — reads `get_master_volume()`, `get_sfx_volume()`, `get_ambient_volume()`, `is_muted()` and applies them.
  - `apply_audio(master: float, sfx: float, ambient: float, muted: bool) -> void` — applies linear volumes and shared mute to all three buses.
  - `apply_bus_volume(bus_name: String, volume: float, muted: bool) -> bool` — warns and returns `false` if the bus is missing; otherwise sets dB and mute on the bus.
  - `static clamp_volume(linear: float) -> float` — clamps to 0..1; non-finite input falls back to 1.0.
  - `static linear_to_db_safe(linear: float) -> float` — floors zero/silence at -80 dB.
- `_ready()` binds `/root/ProfileStore` and applies audio; `_exit_tree()` disconnects; `settings_changed` triggers immediate re-application.
- `default_bus_layout.tres` defines `Master` (0 dB, no send), `SFX` and `Ambient` (0 dB, send `Master`); `project.godot` sets `audio/buses/default_bus_layout="res://default_bus_layout.tres"`.

### `DisplayAdapter` (`autoload/display_adapter.gd`, autoload `DisplayAdapter="*res://autoload/display_adapter.gd"` after `ProfileStore`)

- Preserved API: `preferences: DisplayPreferences`, constants `TOGGLE_KEY = KEY_F11`, `TOGGLE_ALT_KEYS = [KEY_ENTER, KEY_KP_ENTER]`, static `is_headless() -> bool`, static `is_toggle_shortcut(event) -> bool`, static `shortcut_requests_toggle(event, os_name, is_headless_run) -> bool`, instance `can_toggle() -> bool`, `toggle() -> DisplayPreferences.Mode`, `apply_current_mode() -> void`; `_unhandled_input` still handles F11/Alt+Enter and marks input handled.
- Added public methods:
  - `static profile_mode_to_display(mode_text: String) -> DisplayPreferences.Mode` — `"windowed"` maps to `DisplayPreferences.Mode.WINDOWED`; anything else maps to `BORDERLESS_FULLSCREEN`.
  - `static display_mode_to_profile(mode: DisplayPreferences.Mode) -> String` — inverse mapping to ProfileSchema strings.
  - `load_preferences_from_store(store: Node) -> void` — copies persisted display mode into `preferences.mode` without touching `DisplayServer`.
  - `toggle_for_environment(os_name: String, is_headless_run: bool, store: Node = null) -> DisplayPreferences.Mode` — toggles for an explicit environment; persists through `store.set_display_mode(...)` (or `/root/ProfileStore`) only when the mode changes; applies through `DisplayServer` only when the environment is supported and runtime `can_toggle()` is true.
- Startup behavior: `_ready()` loads persisted mode from `/root/ProfileStore` on supported Windows desktop, connects to `settings_changed`, then calls `apply_current_mode()`. `_on_profile_settings_changed` applies external display-mode changes live on Windows. Headless, non-Windows, and unsupported environments remain no-ops; existing display shortcut tests stay green.

### `SgGardenShedPage` (`games/signal_garden/ui/garden_shed_page.gd`, `class_name SgGardenShedPage extends Control`)

- Signals: `resume_requested`, `back_requested`, `reset_confirmed`, `closed`.
- Public methods:
  - `open_page() -> void` — captures external focus, shows page, syncs from ProfileStore, builds focus chain, focuses first interactive control (`MasterSlider` in headless).
  - `close_page() -> void` — hides dialog/page, clears focus wiring, restores prior external focus when available, emits `closed`.
  - `is_open() -> bool`
  - `open_reset_confirm() -> void` — shows custom confirmation overlay, focuses `ResetCancelButton`.
  - `cancel_reset() -> void` — hides overlay without changing progress and restores previous focus (including page controls).
  - `confirm_reset() -> void` — calls `ProfileStore.reset_progress()` (settings kept), hides dialog, emits `reset_confirmed`, closes page (emits `closed`).
  - `is_reset_confirm_visible() -> bool`
  - `sync_from_profile() -> void` — refreshes all controls without emitting changes.
- `_init(display_supported_override: int = -1)` supports a test-only override (`-1` auto-detect via `DisplayPreferences.is_toggle_supported(OS.get_name(), DisplayAdapterScript.is_headless())`, `0` force unsupported, `1` force supported).
- UI structure: root `Dim`, `GardenShedPanel` (`StorybookPanel`) with `HeaderRow` (`TitleLabel`, `SubtitleLabel`), `BodyRow` audio column (`AudioTitle`, `MasterSlider/MasterValue`, `SfxSlider/SfxValue`, `AmbientSlider/AmbientValue`, `MuteToggle`), settings column (`AccessTitle`, `ReducedMotionToggle`, `SignalLabelsToggle`, `DisplaySection` with `DisplayTitle`, `DisplayModeToggle`, `DisplayHint`), `FooterRow` (`ResumeButton`, `BackButton`, `ResetProgressButton` with `ui_icon_reset.png`), and `ResetConfirmOverlay` (`ResetConfirmPanel`, `ResetTitleLabel`, `ResetBodyLabel`, `ResetCancelButton`, `ResetConfirmButton`).
- Custom-drawn inner controls: `ShedSlider` (signal `value_changed(value: float)`, `set_value`, `sync_value`; 0.05 keyboard step, mouse click/drag, Home/End/Left/Right/Up/Down, 44px target, focus border, filled bar + thumb) and `ShedToggle` (signal `toggled(on: bool)`, `set_copy(label_text, on_text, off_text)`, `set_on(on, emit_change = false)`, `toggle`; mouse click, Space/Enter/KP_Enter, slide switch shape plus text `ToggleStateLabel` `On`/`Off`, 44px target, focus border).
- Settings controls call ProfileStore setters immediately (`set_master_volume`, `set_sfx_volume`, `set_ambient_volume`, `set_muted`, `set_reduced_motion`, `set_signal_labels_enabled`, `set_display_mode`) and sync from `settings_changed`. Display section is hidden/disabled in headless and non-Windows; on supported Windows, toggling updates `ProfileStore.set_display_mode("windowed" | "borderless")` and DisplayAdapter applies it live. Escape closes the dialog if open, otherwise emits `back_requested`; Escape/keys ignored when closed. Resume and Back only emit signals (no gameplay navigation in Phase 2).
- No stock Godot Slider/HSlider/VSlider/CheckButton/CheckBox nodes; all controls use Storybook theme variations (`StorybookPanel`, `HeadingLabel`, `BodyLabel`, `SubtleLabel`, `PrimaryButton`, `SecondaryButton`) and `WarmGardenPalette` drawing colors.

### New localization keys (`common/i18n/sg_strings.csv`; regenerated `sg_strings.en.translation`)

- Reused existing keys: `SG_ACTION_RESUME` (`Resume`), `SG_ACCESS_TITLE` (`Comfort options`), `SG_ACCESS_REDUCED_MOTION` (`Reduce motion`), `SG_ACCESS_SIGNAL_LABELS` (`Show signal labels`).
- Added 21 keys:
  - `SG_SHED_TITLE` = `Garden shed`
  - `SG_SHED_SUBTITLE` = `Pause and settings`
  - `SG_SHED_AUDIO_TITLE` = `Sound`
  - `SG_SHED_MASTER` = `Master`
  - `SG_SHED_SFX` = `Sound effects`
  - `SG_SHED_AMBIENT` = `Ambience`
  - `SG_SHED_MUTE` = `Mute`
  - `SG_SHED_ON` = `On`
  - `SG_SHED_OFF` = `Off`
  - `SG_SHED_DISPLAY_TITLE` = `Display`
  - `SG_SHED_DISPLAY_MODE` = `Display mode`
  - `SG_SHED_DISPLAY_BORDERLESS` = `Borderless`
  - `SG_SHED_DISPLAY_WINDOWED` = `Windowed`
  - `SG_SHED_DISPLAY_HINT` = `F11 or Alt+Enter switches too`
  - `SG_SHED_RESET_PROGRESS` = `Reset progress`
  - `SG_SHED_RESET_TITLE` = `Reset progress?`
  - `SG_SHED_RESET_BODY` = `This clears your solved cards and postcards. Your settings are kept.`
  - `SG_SHED_RESET_CONFIRM` = `Reset progress`
  - `SG_SHED_CANCEL` = `Cancel`
  - `SG_SHED_BACK` = `Back`
  - `SG_SHED_PERCENT` = `%d%%`
- Copy check: plain sentence case, no exclamation marks, no `wrong`/`error`/`fail` substrings, and no banned jargon; all new keys resolve through the generated translation resource.

### Verification notes

- First full exact verification run passed without needing retries after two implementation adjustments made before the final run: custom dialog body label given an explicit minimum width so autowrap does not inflate the PanelContainer, dialog focus capture allows page descendants so cancel/escape restores the trigger control, and `_store_node()` guards out-of-tree calls. Earlier targeted page run failures were corrected in tests (hidden display toggle focus expectation and button focus setup) before the final exact verification chain.

## Primary verification

- **Date:** 2026-12-22
- **Branch:** `feat/20261222-signal-garden-profile-postcards`
- **Base:** `dc963617fc6d17f79a8f3cfd98becb503d164c8f`
- **Head:** `c70ed14a49684919cfec4abda55e0978a27eab69`
- **Command:** `gd-tools check --skip-test && gd-tools test --coverage --min 80 --min-branch 70 --show-uncovered && godot --headless --path . --import`
- **Exit code:** 0
- **Result:** PASS — format and lint clean; 318/318 tests passed in 4.97s; coverage 96.9% lines (min 80%) and 91.2% branches (min 70%); headless Godot 4.8 import clean. Guard checks confirm clean working tree, no state/secret violations, all changed files within Touches except four documented Godot-generated `.uid` sidecars, evidence present, and squash guard eligible for commits `ce40ae0`, `87a4886`, `c70ed14`.
