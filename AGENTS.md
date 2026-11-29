# AGENTS

## After making changes

Always rebuild and restart the app so the user sees the changes live:

1. Kill the running instance (`pgrep -x whodat | xargs -r kill`).
2. `make` — rebuilds `./build/whodat` (CGO + Qt6 sysroot via
   `LD_LIBRARY_PATH`).
3. Relaunch detached:
   ```sh
   LD_LIBRARY_PATH=$PWD/.sysroot-qt/usr/lib/x86_64-linux-gnu/ \
       setsid nohup ./build/whodat >/tmp/whodat.log 2>&1 < /dev/null &
   ```

   - Launch with the ambient env — the user runs qt6ct on purpose (font,
     palette, Adwaita style configured in qt6ct.conf). qt6ct reports
     `useHoverEffects=false` which once silently killed all hover visuals;
     the app now forces them on at startup, so qt6ct is safe to keep.
     If hover ever looks dead, suspect the platform theme chain
     (`QT_QPA_PLATFORMTHEME`, `QT_QPA_PLATFORMTHEME_QT6`,
     `XDG_CURRENT_DESKTOP`) before suspecting code.
   - `setsid` + `< /dev/null` keeps the app alive after the shell exits.
   - `pgrep -f`/`pkill -f 'build/whodat'` self-matches the shell's own
     cmdline — use `pgrep -x whodat` / `pkill -x whodat`, or the
     `'[b]uild'` bracket trick in a call that never contains the bare path.

## QML-only iteration

`WHODAT_QML_DIR=/path/to/qml ./build/whodat` runs the current binary with
QML files from a directory instead of the embedded copy — no rebuild needed.
Copy `~/.cache/whodat/qml/<hash>/` (the last extraction) as a base. Note
`QT_LOGGING_RULES=*.debug=false` is set in session env, so `console.log`
is invisible — use `console.warn` for diagnostics.

## Verify

- `go test ./...`
- `make qmllint` — QML syntax check (pre-existing `unqualified access`
  warnings on `App.`/`Theme.` are normal)
- `make lint` — gofmt + go vet

## i18n

- QML strings go through `qsTr("…")` (`.arg(x)` fills `%1`…); Go strings go
  through `i18n.T("…", args…)` / `i18n.Tc(ctx, …)` / `i18n.Tn(sing, plural, n)`
  from `internal/i18n` (Qt-free — safe to import anywhere).
- `make i18n` runs `tools/i18nextract`: rewrites `internal/qtui/i18n/whodat.ts`
  (English source template) and merges `whodat_<lang>.ts`, dropping dead
  strings and keeping finished translations.
- Translators are shipped inside `whodat_<lang>.ts` next to `whodat.ts`;
  adding a file there makes the language appear in Settings → Language.
- Locale pick order: `WHODAT_LANG` env → `language` pref → Qt system locale.
  `WHODAT_LANG=de ./build/whodat` for a quick check. Language applies on
  restart (Qt translators install before the QML engine loads).
- Errors that reach the UI must be built at return time
  (`errors.New(i18n.T(…))` or a small func like `errBusy()`), never as
  package-level `var` — package init runs before the catalog loads.

## House rules

- No commits — the user commits manually.
- Remote servers are read-only; deploys are done by the user.
- Never write bare `@word` tokens in markdown (CHANGELOG.md, README, release
  notes) — GitHub autolinks them as user mentions, which lists squatted
  accounts (@unknown, @name, @digits) as release contributors and pings them.
  Always wrap literal mention examples in backticks, e.g. `` `"@<digits>"` ``.
