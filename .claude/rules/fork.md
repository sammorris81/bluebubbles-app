# Fork Rules — sammorris81/bluebubbles-app

This file exists only on Sam's fork. Upstream's `CLAUDE.md` files were written
for the upstream project; where they conflict with this file, this file wins.
Keep fork-specific guidance here rather than editing upstream's files, so
upstream merges stay conflict-free.

## Target platform: web

This fork exists to build a working **web app**. Upstream's root `CLAUDE.md`
calls web "deprecated — do not design for it"; on this fork the opposite is
true. Web is the primary target, and changes should work on web
(`flutter run -d web-server`, see `.claude/WEB_CLIENT_DEBUGGING.md`) without
breaking Android or desktop.

## iOS and macOS: ignore

Don't design for, test on, or spend effort on iOS or macOS. `ios/CLAUDE.md`
and `macos/CLAUDE.md` come from upstream and can be skipped.

## Where PRs go

`origin` is the fork (push here); `upstream` is read-only. PRs target `master`
**on the fork**, never `BlueBubblesApp/bluebubbles-app`. "PRs target `master`"
in `.claude/CLAUDE.md` and `rules/git.md` means the fork's `master`.

## Deploying the web build

Sam runs this on the **app LXC** (where `~/bluebubbles-app` lives); the output is served at
`https://bluebubbles.samanvl.xyz/web/` (public, via the Cloudflare tunnel on the app LXC; `bb.samanvl.xyz`
still works on the home network only). No `--base-href` is needed because `web/index.html`
already hard-codes `<base href="/web/">`.

```
cd ~/bluebubbles-app && git checkout master && git pull \
  && rm -f .dart_tool/package_graph.json && flutter pub get && flutter build web --release \
  && rsync -a --delete build/web/ /var/www/bluebubbles/web/
```

The app LXC's Flutter (`~/flutter`, owned by Sam, no sudo needed) must match the
`FLUTTER_VERSION` in `.github/workflows/pr-check.yml` (3.50.x as of 2026-12). An older
Flutter rewrites `pubspec.lock` during `pub get`, which then blocks the next `git pull`.
When CI bumps Flutter, update the server with `cd ~/flutter && git fetch --tags && git checkout <version>`
and run `flutter --version` once.

To deploy a branch before it merges, swap `git checkout master && git pull` for
`git fetch origin && git checkout <branch> && git pull`.

The local nginx (`/etc/nginx/sites-available/bluebubbles`, port 8080 on the app LXC) sends
`Cache-Control: no-cache` for `index.html`, `main.dart.js`, `flutter_bootstrap.js`,
`flutter_service_worker.js`, `manifest.json` and `version.json`, so a normal reload picks up a
new deploy (no hard-reload needed). Cache headers belong there, not in Nginx Proxy Manager,
which runs on a separate LXC and passes them through.
