# 👾 Zen Pixel Font Control

**Fine-Grained Typography for Zen Browser**

*Make the browser interface fit your font — not the other way around.*

![Version | 1.0.0](https://img.shields.io/badge/Version-1.0.0-8b92c8) ![Status | Locally Validated](https://img.shields.io/badge/Status-Locally%20Validated-4c9a83) ![Target | Linux](https://img.shields.io/badge/Target-Linux-4c9a83) ![Windows | Beta](https://img.shields.io/badge/Windows-Beta-8b92c8)

**English** · [Português (Brasil)](README.pt-BR.md)

---

> **Standalone by Design.** Zen Pixel Font Control does **not** require Customize Font Size, any other Zen Mod, or the Pixel Code font. If you already have Customize Font Size installed, disable or remove it to prevent conflicting CSS rules. If you do not have it, skip that step entirely.
>
> **Locally Validated (v1.0.0):** installation, the six dropdown controls and font resizing were confirmed by a tester on Debian 13 / KDE Plasma. This is an unofficial local distribution, not an official marketplace release. Compatibility with other environments remains unverified.

## Windows 10/11 installer (beta)

[Download the Windows ZIP](Zen-Pixel-Font-Control-Windows-beta.zip) and extract the entire archive. In Zen, open **about:support**, find **Profile Folder**, and copy the folder path that contains **prefs.js**. Close Zen fully, then double-click **Setup-Windows.cmd**. Choose **Install**, **CSS fallback** (without the Zen Mods controls), or **Uninstall**, paste the profile path, and review the action before confirming. Enable **toolkit.legacyUserProfileCustomizations.stylesheets** in **about:config** if needed for the CSS customizations to load.

The installer needs no administrator privileges, Python, or internet access. It makes a **zpf-backup-…** folder inside the selected profile before editing. The launcher starts PowerShell with `-ExecutionPolicy Bypass` for that single run only, so Windows' default script policy does not block it and your system policy stays unchanged. The PowerShell lifecycle was tested on a disposable profile under PowerShell 7 on Linux; the Windows launcher, Windows PowerShell 5.1, and in-browser visuals have not been validated on a native Windows system.

For a **manual Windows fallback**, enable the stylesheet preference above, close Zen, and back up the existing CSS files. Append the contents of `fallback-chrome.css` to `<profile>/chrome/userChrome.css` and `internal-pages.css` to `<profile>/chrome/userContent.css`, creating the missing files if necessary. Do not overwrite existing rules or use the panel installation at the same time. This does not add the Zen Mods controls.

## 🖼️ Preview

![Zen Pixel Font Control v1.0.0 — font size settings in Zen Mods](assets/zen-mod-demo.png)

*Actual configuration dialog on Debian 13 / KDE Plasma, cropped to show only the mod. The interface uses the Pixel Code font (optional).*

---

## 📖 Contents

[Overview](#overview) · [Features](#features) · [Requirements](#requirements) · [Installation](#installation) · [Customization](#customization) · [Fallback](#fallback) · [Uninstallation](#uninstallation) · [Troubleshooting](#troubleshooting) · [Project Structure](#project-structure) · [Validation](#validation) · [Credits and References](#credits-and-references)

---

## Overview

Zen Pixel Font Control is a local customization for Zen Browser, designed to adjust the browser interface independently from the font size of websites. It is especially useful for pixel and monospace fonts, whose visual proportions can differ considerably from conventional interface fonts.

The package combines a local Zen Mod for the main browser interface with a separate stylesheet for selected internal pages. It also includes a direct CSS fallback that does not rely on the Zen Mods loader.

## Features

| Interface Area | Default | Adjustment |
| --- | ---: | --- |
| Tab Titles | 11 px | Mod Preferences |
| Workspace Title | 11 px | Mod Preferences |
| Find in Page | 11 px | Mod Preferences |
| Workspace Footer | 11 px | Mod Preferences |
| Menus and Panels | 11 px | Mod Preferences |
| Address Bar and Suggestions | 11 px | Mod Preferences |
| Internal Page Text | 11 px | Separate CSS |
| Internal Page Headings | 15 px | Separate CSS |

The six mod controls offer **8, 9, 10, 11, 12, 13, 14 and 16 px**. The internal stylesheet targets `about:preferences`, `about:config` and `about:addons` only.

**What Stays Untouched:** ordinary websites (including ChatGPT), browser zoom, proportional web font settings, system fonts, KDE settings, DPI and existing unrelated CSS rules. The package adjusts font sizes, not font families, colors, or the physical dimensions of SVG icons.

## Requirements

- Zen Browser on Linux (Debian 13 / KDE was the intended environment).
- Python 3 for the local installer; no additional Python packages.
- Access to your Zen profile folder as your normal user.

No `sudo`, APT packages, network access during installation, external mod dependencies or included font files. The installer uses Linux `/proc` and POSIX APIs; other platforms are not supported by this installer as tested.

---

## Installation

### 1. Prepare Zen

If installed, disable **Customize Font Size** under Zen Mods, or remove it yourself. The installer refuses to proceed if it finds that mod enabled in the registry; it does not remove the old mod or its `cfs.*` preferences.

Open `about:config`, search for the following preference, record its original value and set it to `true` if necessary:

```text
toolkit.legacyUserProfileCustomizations.stylesheets
```

### 2. Find Your Profile

Open `about:support`. Under Application Basics, choose **Open Folder** next to Profile Folder. Copy the absolute path to the folder containing `prefs.js`.

### 3. Extract the Package and Close Zen

Extract the distribution archive (or the repository ZIP), then open a terminal in the directory containing `manage.py`. **Close all Zen windows and instances** before proceeding. Keep these instructions available outside Zen.

Set the profile path, replacing the example with your actual path:

```bash
PROFILE='/absolute/path/to/your/profile'
```

### 4. Preview the Installation

```bash
python3 manage.py install "$PROFILE"
```

This is a dry run; it writes nothing. Verify that the reported profile and action are correct.

### 5. Apply the Installation

```bash
python3 manage.py install "$PROFILE" --apply
```

The installer creates a `zpf-backup-*` folder inside the profile, registers the local mod, and adds a delimited block to `userContent.css`. It preserves unrelated mod entries and CSS rules and does not write directly to `prefs.js`. Writes are atomic per file, not across the entire operation; if an error occurs, inspect the backup before continuing.

### 6. Enable and Verify

Reopen Zen, find **Zen Pixel Font Control** in Zen Mods, then toggle it off and on once if needed to regenerate the browser's mod stylesheet. Check tab titles, menus and internal settings pages. If the local mod is absent or ineffective, see the [fallback mode](#fallback).

---

## Customization

### Main Browser Interface

Use the six dropdowns in the local mod, or search for existing preferences in `about:config`:

| Preference | Area |
| --- | --- |
| `mod.zenpixel.size.tabs` | Tab Titles |
| `mod.zenpixel.size.workspace` | Workspace Title |
| `mod.zenpixel.size.find` | Find in Page |
| `mod.zenpixel.size.footer` | Workspace Footer |
| `mod.zenpixel.size.menus` | Menus and Panels |
| `mod.zenpixel.size.address` | Address Bar |

Choose one of the supported values, such as `10px`. Reopen Zen or toggle the mod if needed. If the preferences are missing, do not create them blindly; use the fallback instead.

### Internal Pages

The mod's preferences do not automatically propagate to separate internal documents. Edit the two variables in the **Zen Pixel Font Control managed block** of `<profile>/chrome/userContent.css`, or edit `internal-pages.css` before installation:

```css
--zpf-internal-size: 11px;
--zpf-internal-heading: 15px;
```

For a more compact interface, try `10px` and `14px`. Reopen the internal page or restart Zen. Reinstalling the package replaces its managed block, so keep a copy of any custom values.

## Fallback

If the mod does not load, the direct CSS mode provides the same default sizes without the Zen Mods preference system. Close Zen and make sure the original Customize Font Size is absent or disabled.

```bash
python3 manage.py fallback "$PROFILE"
python3 manage.py fallback "$PROFILE" --apply
```

This disables our registered mod if present and adds the browser-interface rules directly to `userChrome.css`. Internal pages remain controlled by `userContent.css`.

In the managed block of `<profile>/chrome/userChrome.css`, adjust `--zpf-tabs`, `--zpf-workspace`, `--zpf-find`, `--zpf-footer`, `--zpf-menus` and `--zpf-address` as desired. Restart Zen. The Zen Mods panel does not control this mode. Do not use both modes simultaneously.

## Uninstallation

Disable our mod in Zen Mods if present, close Zen, then run:

```bash
python3 manage.py uninstall "$PROFILE"
python3 manage.py uninstall "$PROFILE" --apply
```

The installer removes its own registry entry and marked CSS blocks and moves its local mod directory into a backup. Other mods and unrelated CSS remain. Residual `mod.zenpixel.size.*` preferences are not removed automatically; they are inert without the stylesheet and may be removed individually if desired.

Restore the original stylesheet preference only if no other custom CSS relies on it. Reopen Zen, and toggle an existing mod if the generated stylesheet needs to be rebuilt. **Do not delete the entire `chrome` directory.**

If an operation fails, close Zen and inspect the indicated backup before restoring affected files; avoid overwriting changes made after that backup.

---

## Troubleshooting

| Symptom | What to Check |
| --- | --- |
| Installer reports an invalid profile | Choose the folder containing `prefs.js` via `about:support`. |
| Installer reports Zen is running | Close all browser instances. |
| Installer reports conflicting mod | Disable/remove Customize Font Size only if installed. |
| Local mod is missing or settings do not apply | Try toggling the mod, restarting Zen, or using direct CSS fallback. |
| Settings page remains large | Check the stylesheet preference and the managed `userContent.css` block. |
| Some labels or icons remain unchanged | Some selectors, native controls and shadow DOM may vary by Zen version; SVG dimensions are outside the scope. |

## Project Structure

```text
.
├── README.md             # English guide
├── README.pt-BR.md       # Brazilian Portuguese guide
├── LICENSE.txt           # License and upstream notice
├── assets/
│   └── zen-mod-demo.png  # Actual configuration preview
├── manage.py             # Dry-run / apply installer
├── fallback-chrome.css   # Direct UI customization
├── internal-pages.css    # Scoped internal-page styles
└── mod/
    ├── chrome.css        # Main mod styles
    ├── preferences.json  # Six independent controls
    ├── readme.md         # Mod panel documentation
    └── theme.json        # Local registration metadata
```

## Validation

### Development Checks

The following results were recorded during development of v1.0.0:

| Check | Recorded Result |
| --- | --- |
| Python Installer Syntax | Passed |
| JSON Preferences | Six controls, eight sizes each; valid defaults and matching CSS rules |
| CSS Structure | Rules and declarations checked with tinycss2 |
| Mock Profile, Non-Root User | Dry run, installation, fallback, reinstallation and removal passed |
| Preservation of Existing Configuration | Unrelated CSS and mod entries preserved in the test |
| Backup Creation | Backups created for all four applied operations |

These are development test results, not an independent certification of browser compatibility.

### Real-Browser Testing

**Real-Browser Validation — 2026-12-13 (local date):** a tester on Debian 13 / KDE Plasma confirmed successful installation, recognition in Zen Mods, reduced internal-page text, and fully functional size adjustments after testing and restarting Zen. This is a user-reported result supported by the cropped configuration screenshot in the preview above; the exact browser version and per-control measurements were not recorded.

**Remaining Scope:** cross-version and cross-platform compatibility, independent replication, and marketplace-only installation. The separate internal-page CSS still requires local installation. Static CSS checks do not establish universal Gecko selector or media-query compatibility. Report the Zen version, OS and installation mode when describing a problem; avoid posting private profile files or personal screenshots.

## Credits and References

Inspired by [Customize Font Size](https://github.com/joadr/zen-customize-fonts-size) by **joadr**. This independent implementation uses its own CSS, local registration and preference namespace. The original mod had repeated labels, a mismatched footer variable (`--cfs-icon-size-footer` vs. `--cfs-font-size-footer`), and no rules for the internal settings page. The reason its original text inputs could not be edited was not reproduced.

Development and documentation were assisted by ChatGPT. The project is not affiliated with or endorsed by Zen Browser, Mozilla or the original mod author.

References:

- [Original mod in the Zen theme store](https://github.com/zen-browser/theme-store/tree/main/themes/d23733fa-983e-4680-8869-bf5b292d4fe6) · [Store license](https://github.com/zen-browser/theme-store/blob/main/LICENSE)
- [Zen Mod preferences](https://docs.zen-browser.app/themes-store/themes-marketplace-preferences) · [Live CSS editing](https://docs.zen-browser.app/guides/live-editing)
- [Zen Mods loader](https://github.com/zen-browser/desktop/blob/dev/src/zen/mods/ZenMods.mjs) · [Local mod discussion](https://github.com/zen-browser/desktop/discussions/14169)
- [Community local-mod tutorial](https://www.reddit.com/r/zen_browser/comments/1m1noft/guide_create_a_local_mod_to_customize_your/)
- [Firefox typography documentation](https://source.firefox.dev/docs/browser/components/storybook/docs/README.typography.stories.html) · [Firefox advanced customization](https://support.mozilla.org/en-US/kb/firefox-advanced-customization-and-configuration)

See [LICENSE.txt](LICENSE.txt) for the included MIT notice from the Zen theme store and the upstream credit. The original author's standalone repository did not show a separate license in the inspected listing. The four upstream selectors were verified against the MIT-licensed Zen theme store version; the standalone upstream repository is not being used as a separate license source.

---

*Small fonts. Big customization.* 👾
