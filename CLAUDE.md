# pvr.iptvsimple fork

Fork of kodi-pvr/pvr.iptvsimple. What the fork adds and why: `.github/README.md`.
Upstream's `README.md` stays untouched.

- `integration/prod` is the branch the homeserver runs. Every push builds and publishes a
  `kodi-prod-*` release (`.github/workflows/kodi-prod.yml`). The server pins one release by
  sha256. Pushes that only touch `*.md` are skipped.
- Upstream PRs come from their own branches (`feature/resolver-catchup-mode`,
  `fix/shutdown-race-and-missing-lock`), never from `integration/prod`. Opening, updating or
  commenting on them upstream needs the user's consent to the exact text.
- Remotes: `origin` = hkoeck fork, `upstream` = kodi-pvr. Both use HTTPS with the `gh` credential helper.

## Local build and test

Binary addons load only in the Kodi build they were compiled for. Build against the commit in
`kodi-prod-xbmc-commit`, which is the Flathub `tv.kodi.Kodi` beta build the server runs:

```sh
scripts/build-kodi-prod.sh "$(cat kodi-prod-xbmc-commit)"
```

It needs no local xbmc checkout. It fetches a fresh shallow one into
`~/.cache/pvr.iptvsimple-build/` (override with `WORK=`), refuses uncommitted tracked
changes, and prints the path of a `.tar.gz` holding the addon directory as Kodi loads it.

To try it, use the laptop's Kodi, which is the same Flatpak as the server's (`tv.kodi.Kodi//beta` from
flathub-beta, `--user`). Unpack the tarball into `~/.var/app/tv.kodi.Kodi/data/addons/`.
A user addon with a higher version than the bundled one wins (`22.6.5.2` > `22.6.5`).
Then restart Kodi and check `~/.var/app/tv.kodi.Kodi/data/temp/kodi.log`. An ABI mismatch
shows up there as a crash at addon load.

Catch-up via resolver needs the resolver from kodi-magenta-at (`plugin.video.magenta-at`
service, `127.0.0.1:8097`), see that repo's README, "Local testing".
