# Release process

Releases are made ONLY via `scripts/release.sh vX.Y "message"`; do not hand-roll tags or APK copies.

- Commit all changes first (the script refuses a dirty tree). Only commit when the user asks.
- The script builds a signed `assembleRelease`, verifies it with `apksigner`, copies it to
  `dist/work-contacts-sync-vX.Y.apk`, creates an annotated tag `vX.Y — <message>`, then
  asks for confirmation before pushing the branch + tag and running `gh release create`.
- Pushing and publishing are outward-facing: always get the user's explicit go-ahead before
  running the script past the tag step. Never push to main without being asked.
- Version names are tags (v1.4 -> v1.5, ...). `versionCode`/`versionName` in Gradle remain
  build-time derived; do not edit them.
- Signing secrets live in gitignored `keystore.properties` (or `KEYSTORE_*` env vars). Never
  print or commit them. A signed release APK cannot be installed over a debug-signed one
  (uninstall required, which wipes the app's sync DB) — warn the user.
- Requires `gh auth login` to have been done by the user.
