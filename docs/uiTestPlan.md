# UI test plan: automatic walk of the PoB2 app (views, buttons, screenshots)

Status: **plan, not started** (2026-12-17). Owner: whoever picks up increment UI0.
Goal: one command launches PoB2, opens every view (build list, all 10 build tabs, every popup it
can reach), waits until each view has finished loading, takes a screenshot, exercises every
interactive control, and reports Lua errors, dead controls, layout faults and visual changes.

## 1. How the app works (facts the design rests on)

- **Entry**: `runtime/Path{space}of{space}Building-PoE2.exe` runs `src/Launch.lua`; `launch` is the
  main object (`SetMainObject`). Running from the repo sets `devMode` → user path = `src/`, so
  `src/Settings.xml` and `src/Builds/` (both gitignored) are what the app reads and writes.
- **Errors are already trapped**: every `OnFrame`/`OnKeyDown`/`OnKeyUp`/`OnChar` call goes through
  `PCall`, and a failure becomes `launch:ShowErrMsg` → `launch.promptMsg` ("^1Error: …").
  `launch.promptMsg` is therefore the main pass/fail oracle (`Launch.lua:111-197, 380-387`).
- **Input is an event queue**: `main:OnKeyDown/OnKeyUp/OnChar` append
  `{type="KeyDown", key="LEFTBUTTON"}` etc. to `main.inputEvents`; `main:OnFrame` hands them to the
  top popup or to `ProcessControlsInput`, which hit-tests with the global `GetCursorPos()`
  (`Main.lua:375-405, 524-552`, `ControlHost.lua:31-100`). Overriding `GetCursorPos` (a plain Lua
  global, also in the real exe) and pushing events = a real click. Specs already do this
  (`TestItemListControl_spec.lua:82-87, 241`; `CompareTab.lua:3408` swaps it at runtime).
- **Controls**: `Control.lua` gives `GetPos/GetSize/IsShown/IsEnabled`; hosts keep them in a
  `controls` table. Construction sites in `Classes/` + `Modules/`: ~281 ButtonControl,
  158 DropDownControl, 102 EditControl, 61 CheckBoxControl, 13 SliderControl, plus list controls;
  59 `OpenPopup(` sites in 18 files.
- **Views**: modes `LIST` and `BUILD` (`Main.lua:55`); build tabs (`Build.lua:326-365`, `viewMode`):
  IMPORT, NOTES, CONFIG, TREE, SKILLS, ITEMS, CALCS, PARTY, COMPARE, OPTIMIZER. Main popups:
  Options, About, Update, Path, Confirm, Message, NoteEdit, NewFolder, CloudError; tab popups in
  ItemsTab, SkillsTab, TreeTab, ConfigTab, TradeQuery, CompareTab, set-list controls, ConfigModBrowser.
- **Screenshots**: SimpleGraphic has `TakeScreenshot()` (bound to Ctrl+PrintScreen in
  `Launch.lua:161`); format from `r_screenshotFormat` (currently `jpg` in
  `runtime/SimpleGraphic/SimpleGraphic.cfg`). The output folder is **unverified** (UI0 finds it).
  Also relevant there: `r_elideFrames "1"` (may skip redraws) and `vid_last` (window geometry,
  currently the 4K desktop).
- **Headless**: `src/HeadlessWrapper.lua` stubs the SimpleGraphic API (`_SimpleGraphic.def.lua`:
  screen 1920×1080, `GetAsyncCount()` = 0, draw calls no-ops) and exposes `runCallback`. The busted
  toolchain (`AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/`) runs specs on it.
- **Undo**: ItemsTab, SkillsTab, CalcsTab, ConfigTab, PassiveSpec and EditControl use
  `UndoHandler`; other state changes have no undo.

## 2. Design

**One driver, two hosts.** A single Lua driver walks the UI from *inside* the app. It runs:
- **headless** (HeadlessWrapper + luajit), for speed and every-commit use: errors, coverage,
  dead controls and layout lint, no pixels;
- **in the real exe** (Windows, GPU), on demand: the same walk plus screenshots and visual diff.

In-process driving is preferred over OS-level mouse automation (pyautogui / computer-use):
deterministic, no window focus races, it knows control identities, and it can wait on app state
instead of sleeping. The OS layer only launches the exe, enforces a timeout and detects crashes.

### 2.1 Files (fewest possible)

| File | Purpose |
|---|---|
| `tests/ui/UIWalker.lua` | the driver: coroutine runner, input injection, waits, walker, oracles, trace |
| `tests/ui/policy.lua` | denylist, no-effect allowlist, overlap allowlist, masks, sample caps (data only) |
| `tests/ui/run_ui.py` | host runner: headless or exe, timeout, collect artefacts, diff, report |
| `tests/ui/fixtures/*.xml` | synthetic builds (empty, mid, big with jewels/minions, trap, minion) |
| `src/Launch.lua` | **3-line hook**: if `os.getenv("POB_UI_TEST")` then `dofile` it after `OnInit` (fork-marked) |

Artefacts (screenshots, traces, reports, golden images) live **outside the repo** in
`AIProgressFolder/PathOfBuilding-PoE2/ui-test/<run-id>/`; only code, policy and fixtures are committed.

### 2.2 Driver mechanics

- **Frame-driven coroutine.** The driver wraps `launch.OnFrame`; each frame it resumes one
  coroutine. Script steps call `waitFrames(n)` / `waitIdle()` and yield; nothing sleeps.
- **Input injection.** `click(ctrl)` = set cursor to the control's centre (override `GetCursorPos`),
  push `KeyDown LEFTBUTTON`, one frame, `KeyUp LEFTBUTTON`, one frame. Also `hover`, `key`
  (with `IsKeyDown` override for CTRL/SHIFT/ALT), `type(text)` via `Char` events, `wheel`, `drag`.
- **waitIdle()** (the "wait for loads"): loop until all hold, then 2 more frames with an unchanged
  state fingerprint; timeout → failure "view never settled":
  - `main.newMode == nil` (mode switch finished),
  - no pending entries in `launch.subScripts` (downloads, optimizer subscript),
  - `GetAsyncCount() == 0` (async texture loads; real exe only),
  - the build is not mid-recalculation (`build.buildFlag` false) and `main.popups` is stable.
- **Control discovery.** Walk `main.controls`, the current mode's `controls`, the active tab's
  `controls` (and nested section hosts in CalcsTab/ConfigTab), and `main.popups[1].controls`.
  Each control gets a **stable path id** from table keys, e.g. `BUILD/ITEMS/craftDisplayItem`,
  falling back to index + label. Only `IsShown()` controls are acted on; disabled ones are clicked
  once to prove they ignore input.
- **Per-type actions** (caps in `policy.lua`):

  | Type | Actions | Restore |
  |---|---|---|
  | Button | click; if a popup opens it is a new view (screenshot, walk, close by ESCAPE/escapeControl) | undo / reload |
  | CheckBox | toggle, toggle back | n/a |
  | DropDown | open, select each entry (lists > 20: first, middle, last), screenshot open list once | reselect original |
  | Edit | focus, type sample text, Enter; one over-long paste | restore text |
  | Slider | 0, 0.5, 1 | original value |
  | Lists | select first/last row, wheel scroll, double-click first row | reselect |
  | Tree view | wheel zoom, drag pan, click one node, hover one notable | undo |
  | Hover | tooltip for each control; screenshot a sample (items, gems, tree nodes, calc rows) | n/a |

- **Reset.** Use `UndoHandler` when the tab has it. Otherwise reload the fixture XML only when
  the build fingerprint changed. Never reload per action, because a big build takes seconds to load.

### 2.3 Oracles (what "working" means)

| # | Oracle | Severity |
|---|---|---|
| O1 | `launch.promptMsg` set after an action (a Lua error caught by PCall): record message, control path, action trace, screenshot; dismiss with ESCAPE and continue | **fail** |
| O2 | Console error lines (wrap `ConPrintf`: "error", "stack traceback") | **fail** |
| O3 | View never settles within its timeout (O3 = hang / endless load) | **fail** |
| O4 | Exe crash or heartbeat missing (runner checks exit code + heartbeat file) | **fail** |
| O5 | Dead control: an enabled click changes nothing in the fingerprint (mode, viewMode, popups, focus, control values, build XML hash) | review list |
| O6 | Layout lint (headless draw recorder): shown control outside viewport, zero size, label wider than control (`DrawStringWidth`), overlap of interactive siblings | review list (fail once baselined) |
| O7 | Frame time > budget after idle (default 250 ms) | review list |
| O8 | Visual: blank/uniform screenshot, or diff vs golden above threshold outside masks | review list (fail once baselined) |

Review lists are triaged into `policy.lua` (allowlist with a reason) or fixed; the gate fails only on
**new** entries, so the first run is a baseline and later runs show regressions.

### 2.4 Safety and isolation (non-negotiable)

- **Disposable worktree.** Runs happen in a throwaway `git worktree` with fixture `Settings.xml` and
  `Builds/` copied in, so the real user path, builds and the other agents' tree are never touched.
  Others work on this repo; never run in the main tree.
- **No network.** Stub `launch:DownloadPage`, `OpenURL`, `SpawnProcess` and the PoE API / OAuth path
  (`LaunchServer.lua` opens a browser and a local port). Trade query and import get canned
  responses; the stubs record calls and the run fails if anything bypasses them.
- **Denylist** (never clicked): Exit, Restart/F5, Update, "open folder", account login, delete
  outside the temp Builds dir. The optimizer is either skipped or run once with a quick budget
  and cancelled after N frames.
- **No personal data.** Fixtures are synthetic: no account or character names, no real
  import links. Screenshots can show local paths (Options → build path, which contains the
  Windows user name), so they stay local. Mask that region before anything is shared.
- **Determinism.** Pin the window size and DPI (`SetDPIScaleOverridePercent(100)`, size from UI0),
  `set r_elideFrames 0` and `set r_screenshotFormat png` at runtime via `ConExecute`. Never edit
  the user's `SimpleGraphic.cfg`. Mask volatile regions such as the version string and timers.

## 3. Increments

Each increment is small and verifiable on its own. Checks are planted faults that the
increment must catch, plus a clean run that must pass.

| Inc | Content | Size | Done when |
|---|---|---|---|
| **UI0** spike | Launch hook; in the real exe find: screenshot folder/name, PNG via `r_screenshotFormat`, window-size pinning, whether frames run unfocused/minimised, `GetAsyncCount` behaviour, clean `Exit()`. Record findings here | S | One scripted run saves a PNG of each of the 10 tabs of an empty build, and the process exits 0 |
| **UI1** driver core (headless) | Coroutine runner, input injection, `waitIdle`, walker + path ids, O1/O2/O3, JSONL action trace | M | A planted `error()` in one button's `onClick` is reported with its path id; a clean run passes |
| **UI2** view coverage | LIST mode + 10 tabs × fixtures; popup discovery (new popup → walk → close); coverage report per view and type (found / acted / skipped / denied) | M | Every tab and every popup reachable from a button appears in the report; counts are sane vs the construction-site numbers |
| **UI3** action semantics | Per-type actions + restore, undo/reload reset, policy file, network/OpenURL stubs, O5 dead-control list | M | Full walk on all fixtures finishes; stub log shows zero escaped calls; a planted no-op button lands on the O5 list |
| **UI4** layout lint | Headless draw recorder (wrap `DrawString/DrawImage/SetViewport`), O6, O7 | S | A planted over-long label and an off-screen control are detected |
| **UI5** exe host + screenshots | `run_ui.py` launches the exe in the worktree with `POB_UI_TEST`, timeout + heartbeat (O4), one screenshot per settled view/popup/open dropdown/tooltip sample, HTML contact sheet + JSON summary | M | End-to-end run on Windows; the report opens; a killed exe is reported as a crash |
| **UI6** golden + visual diff | Golden set per fixture × view, per-pixel tolerance + changed-area threshold, masks, O8 (use Pillow only if already installed, else a small stdlib PNG reader) | M | Three identical reruns: 0 diffs; a planted colour change in one tab is flagged |
| **UI7** wiring | When it runs: headless walk before every merge into `build-optimizer` and after UI-touching commits; exe walk before releases or large merges (e.g. Phase U). Doc in `AGENTS.md`, time budget recorded | S | A documented one-liner per mode; first baseline committed to policy |

Order: UI0 → UI1 → UI2 → UI3, then UI4 and UI5 in parallel → UI6 → UI7.
UI0 comes first because it settles the unknowns (screenshot path, window pinning, unfocused
frames) that decide whether the exe tier is practical at all.

## 4. First use

The Phase U merge (`sync-upstream-1.0`, D-069) changed UI code (PassiveTreeView, ConfigOptions,
CompareTab, item and skill data). After UI2, run a headless walk on that branch and on
`build-optimizer`, and diff the two reports. That gives an extra merge gate besides the spec suite.

## 5. Open decisions (user)

1. **Tiers**: build both (recommended), or headless only. The exe tier needs a desktop
   session and opens a window, so it can't run in Docker or while you are working in another app.
2. **Fixtures**: which builds count as "every view" coverage? The proposal is 5 synthetic builds.
   The current `src/Builds` reload-check fixtures would need a personal-data check before they
   are copied in.
3. **Optimizer tab**: skip its long-running buttons, or run one quick-budget optimisation per walk?
4. **Gate strictness**: fail only on O1–O4 at first, and promote O6/O8 to fail once baselines exist
   (recommended), or fail on everything from the start.
