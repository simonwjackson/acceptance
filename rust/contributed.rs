//! Acceptance, Simon's design language, as a theme for Denial's apps: one
//! focal point, tone rather than lines, two tiers of fill, two weights, one
//! spacing unit, radii from one base, and the accent only on what is on.
//! Neutrals are the shell's cool family (`ShellColorScheme`), opaque. Sizes
//! are the shell's logical pixels as the spec gives them (touch, then
//! pointer), turned into an app's own units at the theme's app text
//! ratio ([`APP_TEXT_RATIO`]) by `Metric::shell_at` and `shell_length`.
//!
//! This file is denial-look's `src/contributed.rs`: a build copies it over
//! the fork's empty one (recompithecus/nutus), so it compiles as a module of
//! denial-look. `appearance.theme: design-language` picks it.

use crate::palette::Palette;
use crate::spring::springs;
use crate::theme::{
    AccentRule, Elevation, Fill, MarkGround, Metric, PictureMark, Radii, Shadow, Sizes, Space,
    States, Steps, Theme, Tier, Timing, TypeScale, Weights,
};

/// The build's themes: Acceptance.
pub const THEMES: &[&Theme] = &[&THEME];

/// The accent colours Settings offers besides the wallpaper's and a custom
/// one, as Denial keeps them: ARGB. First six at one quiet tone, hues round
/// the wheel and no saturated blue; then the six Settings offered before.
pub const ACCENTS: [(&str, u32); 12] = [
    ("Lavender", 0xFFC7B7FA),
    ("Mist", 0xFFA9BFD8),
    ("Sage", 0xFFA9C8A2),
    ("Sand", 0xFFD8C39C),
    ("Clay", 0xFFE0AD9F),
    ("Rose", 0xFFE2ADC6),
    ("Lavender, bright", 0xFFD0BCFF),
    ("Blue", 0xFF8AB4F8),
    ("Teal", 0xFF5EC4C0),
    ("Green", 0xFF8FD9A8),
    ("Amber", 0xFFF2B35E),
    ("Rose, bright", 0xFFF28AA8),
];

/// An app title of 20 spec lp is as large as a web page's 16 px title.
const APP_TEXT_RATIO: f32 = 20.0 / 16.0;

/// A length the spec gives in shell lp (touch, then pointer), in an app's
/// own units at [`APP_TEXT_RATIO`].
const fn lp(touch: f32, pointer: f32) -> Metric {
    Metric::shell_at(touch, pointer, APP_TEXT_RATIO)
}

/// The spacing unit: the grid gutter, the grid inset and a menu's side
/// padding.
const UNIT: Metric = lp(22.0, 12.0);
const STEP: Steps = Steps::of(UNIT);

pub const DARK: Palette = Palette {
    canvas: 0x14171D,
    raised: 0x22262D,
    control: 0x343A45,
    glass: 0x000000,
    foreground: 0xF4EFF4,
    secondary: 0xCAC4D0,
    tertiary: 0xA9A3AF,
    panel: 0x1B1F27,
    separator: 0x938F99,
    separator_alpha: 0.24,
    error: 0xFF8A80,
    success: 0x81C995,
    group_floor: 0.30,
    chip_floor: 0.50,
    island_floor: 0.72,
    pane_lift: 0.0,
    ground_floor: 0.77,
    shadow_alpha: 0.42,
    edge_alpha: 0.0,
    island_edge_alpha: 0.0,
};

pub const LIGHT: Palette = Palette {
    canvas: 0xF5F5F9,
    raised: 0xEBEBF2,
    control: 0xDCDCE6,
    glass: 0xFFFFFF,
    foreground: 0x1B1B21,
    secondary: 0x45454F,
    tertiary: 0x686873,
    panel: 0xEEEEF4,
    separator: 0x686873,
    separator_alpha: 0.32,
    error: 0xB3261E,
    success: 0x188038,
    group_floor: 0.50,
    chip_floor: 0.70,
    island_floor: 0.86,
    pane_lift: 0.0,
    ground_floor: 0.0,
    shadow_alpha: 0.18,
    edge_alpha: 0.0,
    island_edge_alpha: 0.0,
};

pub const THEME: Theme = Theme {
    id: "design-language",
    dark: DARK,
    light: LIGHT,
    states: States {
        control: Fill::Tier(Tier::Control),
        pressed: Fill::Tier(Tier::Control),
        hover: Fill::Ink(0.05),
        selected: Fill::Tier(Tier::Control),
        picked: Fill::Tier(Tier::Control),
        segment_track: Fill::Clear,
        quantity: Fill::Secondary,
        veil: Fill::Ink(0.16),
        disabled: 0.5,
    },
    type_scale: TypeScale {
        display: lp(34.0, 22.0),
        heading: lp(26.0, 17.0),
        title: lp(20.0, 14.0),
        body: lp(16.0, 12.0),
        caption: lp(14.0, 12.0),
    },
    weights: Weights {
        regular: 400.0,
        medium: 500.0,
        strong: 500.0,
    },
    space: Space {
        gutter: UNIT,
        edge: STEP.m,
        edge_tight: STEP.s,
        narrow: lp(400.0, 360.0),
        group_gap: STEP.m,
        inset: STEP.m,
        inset_y: STEP.m,
        label_above: STEP.xl,
        label_below: STEP.s,
        page_top: STEP.s,
        gap_glyph: STEP.sm,
        gap_line: STEP.xxs,
        gap_control: STEP.s,
        panel_pad: STEP.s,
        highlight: STEP.xs,
        // The switch and the inset above and below it.
        row_floor: lp(34.0 + 2.0 * 22.0, 20.0 + 2.0 * 12.0),
    },
    sizes: Sizes {
        target: lp(72.0, 32.0),
        glyph: lp(28.0, 18.0),
        plate: Metric::same(0.0),
        chevron: lp(28.0 * 0.72, 18.0 * 0.72),
        switch_width: lp(58.0, 34.0),
        switch_height: lp(34.0, 20.0),
        knob: lp(24.0, 14.0),
        rail: lp(6.0, 4.0),
        thumb: lp(28.0, 16.0),
        slider_hit: lp(48.0, 24.0),
        segment: lp(48.0, 32.0),
        field: lp(60.0, 36.0),
        bar: lp(88.0, 48.0),
        dot: lp(22.0, 14.0),
        option: lp(72.0, 38.0),
    },
    radii: Radii {
        // ShellRadii.chip: 21 at roundness 1.
        base: crate::theme::shell_length(21.0, APP_TEXT_RATIO),
        group_inset: 0.0,
        group_share: 1.0,
        nested_share: 0.55,
        min: crate::MIN_RADIUS,
        pointer_share: 0.5,
    },
    elevation: Elevation {
        island_shadow: false,
        floating: Shadow {
            offset: lp(10.0, 8.0),
            blur: lp(34.0, 26.0),
            alpha: 0.42,
        },
        hairline: crate::theme::shell_length(1.0, APP_TEXT_RATIO),
        row_dividers: false,
    },
    timing: Timing {
        launch_delay: 0,
        launch_step: 0,
        launch: 0,
        launch_rise: 0.0,
        // Beside the list: the old page fades in 60 ms, the new one in
        // 150 ms; one pane slides on the shared axis in 300 ms.
        out: 60,
        arrive: 90,
        arrive_step: 0,
        arrive_rise: 0.0,
        slide: 300,
        dim: 150,
        dim_alpha: 0.28,
        fade: 150,
        press_hold: 90,
        quick: 150,
        settle: 200,
        control: springs::SNAPPY,
    },
    accent: AccentRule::Floor { ratio: 4.5 },
    accents: &ACCENTS,
    fonts: &["Adwaita Sans", "Inter", "Noto Sans", "DejaVu Sans"],
    // Denial's own. What Acceptance changes in them, its package says
    // (themes/design-language).
    components: crate::theme::DENIAL.components,
    parts: crate::theme::DENIAL.parts,
    // A picked file's check (and a video's play glyph) on a dark disc in
    // both appearances, so it reads on any picture: the dark canvas at the
    // dark ground's floor, deep enough to keep the check at 4.5:1 over a
    // white picture. The disc is as wide as a switch is high.
    picture_mark: PictureMark {
        disc: lp(34.0, 20.0),
        ground: MarkGround::Dark {
            tier: Tier::Canvas,
            alpha: DARK.ground_floor,
        },
    },
    app_text_ratio: APP_TEXT_RATIO,
};

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{Appearance, Look, contrast};

    #[test]
    fn it_is_picked_by_its_id() {
        let look = Look::from_settings(&serde_json::json!({
            "appearance": {"theme": "design-language", "transparencyMode": "off"}
        }));
        assert_eq!(look.theme.id, "design-language");
        assert_eq!(look.palette.canvas, 0x14171D);
        assert_eq!(look.island_fill(), (0x22262D, 1.0));
        // R = 21 x roundness 1.2 in shell lp, R/2 for the pointer.
        let touch = crate::theme::as_shell_length(
            look.group_radius_for(crate::Input::Touch),
            APP_TEXT_RATIO,
        );
        assert!((touch - 25.2).abs() < 1e-3, "{touch}");
        let pointer = crate::theme::as_shell_length(
            look.group_radius_for(crate::Input::Pointer),
            APP_TEXT_RATIO,
        );
        assert!((pointer - 12.6).abs() < 1e-3, "{pointer}");
    }

    #[test]
    fn simons_accent_keeps_its_value_and_a_deep_knob() {
        let look = Look::from_settings(&serde_json::json!({
            "appearance": {
                "theme": "design-language",
                "accentSource": "custom",
                "customAccentColor": 0xFFD0BCFFu32,
            }
        }));
        assert_eq!(look.accent, 0xD0BCFF);
        assert!(contrast(look.accent, DARK.control) >= 4.5);
        assert!(contrast(look.on_accent, look.accent) >= 4.5);
        assert_eq!(look.appearance, Appearance::Dark);
    }

    #[test]
    fn spacing_is_steps_of_one_unit() {
        let inset = crate::theme::as_shell_length(THEME.space.inset.touch, APP_TEXT_RATIO);
        assert!((inset - 22.0).abs() < 1e-3);
        let floor = crate::theme::as_shell_length(THEME.space.row_floor.pointer, APP_TEXT_RATIO);
        assert!((floor - 44.0).abs() < 1e-3);
        // A highlight leaves u/2 between two highlighted neighbours.
        let between =
            2.0 * crate::theme::as_shell_length(THEME.space.highlight.touch, APP_TEXT_RATIO);
        assert!((between - 11.0).abs() < 1e-3);
    }

    #[test]
    fn a_row_title_is_as_large_as_a_web_title_at_every_app_size() {
        // The spec's 20 lp title is a web page's 16 px title at the
        // reference App size; Denial draws both at the App size.
        let title = THEME.type_scale.title.touch;
        assert!((crate::theme::as_shell_length(title, THEME.app_text_ratio) - 20.0).abs() < 1e-3);
        for apps_scale in [1.0, 1.25, 1.5, 2.0] {
            let app = title * crate::app_zoom(crate::Surface::Window) * apps_scale;
            let web = 16.0 * apps_scale;
            assert!(
                (app - web).abs() < 1e-3,
                "at {apps_scale}: {app} lp, web {web} lp"
            );
        }
    }

    #[test]
    fn every_preset_reads_on_the_control_tier() {
        for (name, argb) in ACCENTS {
            let ratio = contrast(argb & 0xFF_FFFF, DARK.control);
            assert!(ratio >= 4.5, "{name} reaches {ratio:.1}:1");
        }
    }

    #[test]
    fn a_picked_check_reads_on_a_white_picture_and_on_a_black_one() {
        for scheme in ["preferDark", "preferLight"] {
            let look = Look::from_settings(&serde_json::json!({
                "appearance": {"theme": "design-language", "colorSchemePreference": scheme}
            }));
            let mark = look.picture_mark();
            assert_eq!(mark.disc, (DARK.canvas, DARK.ground_floor));
            assert_eq!(mark.ink, DARK.foreground);
            for picture in [0xFFFFFF, 0x000000] {
                let ratio = contrast(mark.ink, mark.over(picture));
                assert!(ratio >= 4.5, "{scheme} over {picture:06X}: {ratio:.2}:1");
            }
        }
    }

    #[test]
    fn the_build_has_it_beside_denial_s_own() {
        let ids: Vec<_> = crate::theme::themes().map(|theme| theme.id).collect();
        assert_eq!(ids, ["denial", "design-language"]);
        assert_eq!(crate::theme::by_id("design-language"), Some(&THEME));
    }
}
