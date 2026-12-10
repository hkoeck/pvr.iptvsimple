# Changelog of this fork

Changes of the fork on top of upstream's addon; upstream's own changes are in
[`pvr.iptvsimple/changelog.txt`](../pvr.iptvsimple/changelog.txt). Fork versions are
`<major>.<100 + upstream minor>.<upstream patch>.<fork release>` (see [README.md](README.md), "Releases"). Each
entry becomes the notes of the release with the same tag.

## 22.106.5.4

Same addon code as 22.6.5.3 (upstream 22.6.5, Piers), rebuilt for the current Kodi on Flathub beta and released
under a new version scheme.

Upgrade notes:

- New version scheme: upstream 22.6.5 plus fork release 4 is `22.106.5.4`. Upstream 22.7.1 is in Kodi's official
  repository for Android, and Kodi takes the highest version any repository offers, so `22.6.5.3` would lose to it
  on the Fire TV. No upstream 22.x release can overtake `22.1xx`.
- This cannot be undone: Kodi never downgrades, so returning to upstream's addon needs an uninstall on each device.
  A device that already updated to upstream 22.7.1 from the official repository may not offer the fork as an
  update on its own; install it once from the internal repository.
- Built against xbmc/xbmc `7897462f7ca46d893510ded3104aa73a95c07375`, the Kodi Flatpak on Flathub beta since
  2026-12-07 (was `d686683a`). Update the Kodi Flatpak and this addon together.

## 22.6.5.3

First release published from a version tag, based on upstream 22.6.5 (Piers). The addon code is the same as in
the `kodi-prod-22.6.5.2-9655dd1` builds. Compared with upstream, the fork:

- Adds catch-up through a resolver (`catchup="resolver"`): for a past programme the addon asks a local service
  for the stream URL and stream properties, such as the DRM licence for `inputstream.adaptive`.
- Fetches missing programme descriptions from the resolver (`/epg-plot`), only for guide entries Kodi shows.
- Fixes an empty channel list or guide after start-up: it reports itself ready only after the first load, locks
  the channel lists while filling them, initialises the instance Kodi re-creates after a settings migration, and
  stops its threads in order on shutdown.
- Reloads the guide when a local XMLTV file changes, on by default, so a guide file rewritten shortly after
  start-up is picked up.

Upgrade notes:

- Release assets are now Kodi-installable zips, one per platform: `pvr.iptvsimple-<version>-linux.zip` (Flatpak
  `tv.kodi.Kodi`, x86_64) and `pvr.iptvsimple-<version>-android-armv7.zip` (Fire TV). Each has a `.sha256` file.
  The Linux tarball is gone.
- One release per version, tagged with the version itself. The `kodi-prod-*` releases stay for existing pins but
  get no successors.
- Built against xbmc/xbmc `d686683a55d50e576dd282f53fb2bf9914931b38` (Kodi 22.0 RC2 on Flathub beta); like
  every binary addon it loads only in that Kodi build.
