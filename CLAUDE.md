# pvr.iptvsimple fork

Fork of kodi-pvr/pvr.iptvsimple. What the fork adds and why: `.github/README.md`.
Upstream's `README.md` stays untouched.

- The fork's own changes go into `.github/CHANGELOG.md`, never into upstream's
  `pvr.iptvsimple/changelog.txt` on `integration/prod`, so upstream merges stay conflict-free.
- `integration/prod` is the branch the homeserver runs. A push there only builds
  (`.github/workflows/kodi-prod.yml`, zips as workflow artifacts; `*.md`-only pushes skipped).
- A release is a tag equal to the version in `pvr.iptvsimple/addon.xml.in` (`22.<100 + upstream
  minor>.<upstream patch>.<fork release>`, `22.106.5.4`; scheme and why: `.github/README.md`, "Releases"), on `integration/prod`. Release commit: bump that version and
  add a `## <version>` entry to `.github/CHANGELOG.md`; then push the tag. The workflow checks it
  first (`scripts/check-release-tag.sh`, also runnable locally) and publishes one release with the
  Linux and Android zips, their `.sha256` files and the changelog entry. The server pins it by sha256.
- Upstream PRs come from their own branches, never from `integration/prod`:
  `fix/shutdown-race-and-missing-lock` (#1034, Piers), `fix/shutdown-race-and-missing-lock-q` (#1065, Q),
  `feature/resolver-catchup-mode` (#1035, Q). Their version bumps and changelog entries follow upstream's
  rules. Opening, updating or commenting on them upstream needs the user's consent to the exact text.
- When an upstream release contains a fork change, merge that release into `integration/prod` and
  release the fork on its base (upstream 22.7.1 → fork 22.107.1.1). The version scheme keeps the fork
  above every upstream 22.x, which the Fire TV would otherwise take from Kodi's official repository.
  Never go back to three-part or `22.<minor below 100>` versions: Kodi does not downgrade.
- Remotes: `origin` = hkoeck fork, `upstream` = kodi-pvr. Both use HTTPS with the `gh` credential helper.

## Local build and test

Binary addons load only in the Kodi build they were compiled for. Build against the commit in
`kodi-prod-xbmc-commit`, which is the Flathub `tv.kodi.Kodi` beta build the server runs:

```sh
scripts/build-kodi-prod.sh "$(cat kodi-prod-xbmc-commit)"
```

It needs no local xbmc checkout. It fetches a fresh shallow one into
`~/.cache/pvr.iptvsimple-build/` (override with `WORK=`), refuses uncommitted tracked
changes, and prints the path of a zip holding the addon directory as Kodi loads it.

To try it, use the laptop's Kodi, which is the same Flatpak as the server's (`tv.kodi.Kodi//beta` from
flathub-beta, `--user`). Unpack the zip into `~/.var/app/tv.kodi.Kodi/data/addons/`.
A user addon with a higher version than the bundled one wins (`22.106.5.4` > `22.6.5`).
Then restart Kodi and check `~/.var/app/tv.kodi.Kodi/data/temp/kodi.log`. An ABI mismatch
shows up there as a crash at addon load.

Catch-up via resolver needs the resolver from kodi-magenta-at (`plugin.video.magenta-at`
service, `127.0.0.1:8097`), see that repo's README, "Local testing".
