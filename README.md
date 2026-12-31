<div align="center">

English | [فارسی](README.FA.md)

# Media-Extension-Standardizer

**Rename every image extension to .jpg and every video extension to .mp4 — recursively.**

Two batch scripts walk the folder they sit in and **all its subfolders**, renaming recognized image files to `.jpg` (86 extensions: png, webp, heic, tiff, raw formats and more; `.gif` is deliberately skipped) and recognized video files to `.mp4` (44 extensions: mkv, mov, avi, webm and more). Name conflicts get a ` (1)`, ` (2)` suffix — nothing is overwritten or deleted.

[![offline 100%](https://img.shields.io/badge/offline-100%25-0b7d72)](#safety)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-2ea44f)](#requirements)
[![no telemetry](https://img.shields.io/badge/telemetry-none-0b7d72)](#safety)
[![Persian and English](https://img.shields.io/badge/i18n-fa%20%C2%B7%20en-d4a72c)](#features)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache--2.0-blue)](#license)

**Direct download (V6):** [Image.to.JPG.bat](https://github.com/Polaris-Void/Media-Extension-Standardizer/releases/download/V6/Image.to.JPG.bat) · [Video.to.MP4.bat](https://github.com/Polaris-Void/Media-Extension-Standardizer/releases/download/V6/Video.to.MP4.bat) · [Media-Extension-Standardizer.zip](https://github.com/Polaris-Void/Media-Extension-Standardizer/releases/download/V6/Media-Extension-Standardizer.zip)

</div>

---

## Features

- **Recursive** — script folder plus every subfolder
- **86 image extensions** → `.jpg`; `.jpg` and `.gif` are left alone
- **44 video extensions** → `.mp4`; `.mp4` is left alone
- **Conflict-safe** — `photo.png` next to an existing `photo.jpg` becomes `photo (1).jpg`
- Per-file `[OK]` / `[DUP]` / `[FAIL]` log and a final count summary
- File names containing `!` or a `%VAR%` pair survive intact, including in the conflict-suffix branch (delayed expansion stays off and names never pass through call arguments)
- **Counts and confirms first** — shows how many files will be renamed and asks `Y/N` before touching anything

## Requirements

Windows 10/11, standard user rights (administrator only if the files live in protected locations). No tools to install — pure batch `ren`.

## Usage

1. ⚠️ Read the warning below first. Then copy **`Image to JPG.bat`** and/or **`Video to MP4.bat`** into the top folder of the collection to rename.
2. Double-click the script. It first counts the matching files and shows the folder, the count and a warning, and renames **nothing** until you confirm with `Y` (answer `N` or close the window to cancel). The scripts live in the `Media-Extension-Standardizer` folder of this repository / ZIP; the single-file V6 assets are the same scripts named `Image.to.JPG.bat` and `Video.to.MP4.bat`.
3. Read the `[OK]/[DUP]/[FAIL]` log and the summary counts before the window closes (10 seconds).

## What it changes

<table width="100%">
<thead><tr><th align="left">Action</th><th align="left">Effect</th><th align="left">Undo</th></tr></thead>
<tbody>
<tr><td align="left">Rename</td><td align="left">Extension of every recognized image/video file in the tree becomes `.jpg` / `.mp4`; content untouched</td><td align="left">No undo log is kept — rename back manually, or restore from your backup</td></tr>
</tbody></table>


## Safety

- 🚨 **This renames extensions — it does NOT convert formats.** A PNG renamed to `.jpg` is still PNG data with a lying name. Many viewers sniff the real format and open it anyway; others, and most upload forms, editors and players, will reject or mishandle it. If you need real JPG/MP4 files, use a real format converter instead.
- ⚠️ **Confirmation first, but no undo.** The script counts the matching files and asks before renaming anything; counting and renaming are two walks, so a file added or removed in between changes the processed total — the summary says so when the numbers differ. Once you confirm, every matching file in the whole subtree is renamed and there is no undo log. Test on a copy of a small folder first, and keep a backup of anything irreplaceable.
- ⚠️ Subfolders are walked recursively; a junction inside the tree may be followed into its target, and hidden/system matching files may be skipped. Do not confirm in a tree containing junctions that point outside it.
- ⚠️ Do not run it in a folder tree containing app/game assets, photo libraries managed by software, or anything that references files by name — those references will break.
- Locked files or files without rename permission report `[FAIL]` (the message lists the possible causes) and the script exits non-zero if any file failed. A read-only attribute alone does **not** stop a rename — such files are renamed like any other. Exit codes: `0` success (including nothing to rename), `1` at least one file failed, `2` cancelled at the confirmation (nothing renamed).

## FAQ

**Will my PNG become a real JPG?**
No. Only the name changes; the bytes are identical. This tool standardizes names, not formats.

**Why is .gif skipped?**
Deliberately — renaming an animated GIF to .jpg would hide that it is animated. GIFs keep their extension.

**What if photo.jpg already exists?**
The incoming file becomes `photo (1).jpg` (then `(2)`, …). Nothing is ever overwritten.

## License

Released under the [Apache License 2.0](LICENSE). See [SECURITY.md](SECURITY.md) for the security policy and disclaimer.
