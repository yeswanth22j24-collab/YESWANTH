# 📱 Common Prompt — Build an Expo Mobile App

> **Before pasting:** open your AI chat, **add the agent/model** you want to use, **select it**,
> then paste the block below. Fill in the five `<...>` lines and send.

---

```text
Build a mobile application with React Native, Expo, and TypeScript.

App name: <YOUR APP NAME>
Statement: <1-2 lines: what the app does, and who it is for>
Outcome: <1-2 lines: what "done" looks like when you open the app>
Template: <TEMPLATE REPO URL, or the folder path on this machine>
Working folder: Source-Code (the Expo project lives and runs from here)

STANDING RULES - apply to every step below:
- COMMIT CHECKPOINT: after finishing a step, or after any change at all, list the changed files
  and propose a message:
      Commit these files?  Suggested: feat(ui): add dashboard screen
  Then wait for my reply. "yes" accepts the suggestion; any other text replaces it; "no" skips
  this checkpoint. Never stage, commit or push without my reply.
- Every commit goes through the commit agent (skill commit-progression-changelog-builder):
  primary commit with my message, then a separate docs(changelog): record progression for <hash>
  commit, then push to origin. That is 2 commits per checkpoint; do not skip the changelog commit.
- SCREENSHOT (Android): run the app on an Android emulator, then capture the actual device
  screen with `adb shell screencap -p /sdcard/screenshot.png` and copy it with
  `adb pull /sdcard/screenshot.png assets\screenshots\NN-short-name.png` (01, 02, 03 ...).
  Reference the file in that checkpoint's changelog entry. If capture fails, write
  "screenshot not captured" - never fabricate one or reuse an older image.
  Reference the file in that checkpoint's changelog entry. If the capture fails, write
  "screenshot not captured" - never fabricate one or reuse an older image.
- Ask before overwriting any existing file. Show real command output. If a tool is missing,
  say so plainly and continue with what is possible.
- Never commit secrets or android/local.properties. Never force-push.
  Never invent test results, screenshots or keylogger logs.

STEP 1 - Audit the template and take a baseline commit
  1. Print the repo tree for Source-Code/, apk/, assets/ and setup/ (files only, no build junk:
     .dart_tool/, build/, .idea/, *.iml, android/local.properties).
  2. Check tools: node --version, npm --version, git --version, python --version, adb devices,
     and whether OpenCode is configured. Report a PASS / MISSING table.
  3. Check the agent wiring exists:
       setup/.agents/skills/commit-progression-changelog-builder/SKILL.md
       setup/AGENTS.md   setup/COMMIT_COMMAND.md   opencode.json
       setup/keylogger/Windows/logs/.gitkeep
  4. Check git: branch, remote origin, staged files, uncommitted changes.
  5. If anything is missing or uncommitted, report it. Then ask: "Commit these files?"
  Do not change any file in this step. Audit and report only.

STEP 2 - Implementation plan (show it before writing any code)
  1. Write IMPLEMENTATION_PLAN.md at the repo root containing:
     - Goal restated from Statement and Outcome
     - Screens (one line each) and the bottom navigation items
     - Data model and local persistence approach (offline-first)
     - Theme and folder-by-folder file structure for src/
     - Milestones M1 ... M6, each small enough to be one working, commit-ready increment
     - Which milestone produces which screenshot
     - Verification at each milestone (npm run typecheck and relevant tests)
     - Risks / open questions
  2. Print the plan in chat as a short table (milestone -> what it delivers).
  3. Wait for my approval. Do not write app code yet.
  4. Ask: "Commit these files?" (IMPLEMENTATION_PLAN.md)

STEP 3 - File structure and first push
  1. In Source-Code/, install the locked dependencies with `npm.cmd ci` in Windows PowerShell
     (`npm ci` in other shells).
  2. Extend the existing Expo project with the folder/file skeleton from the plan (empty or stub
     files, compiling). Do not recreate the project or overwrite existing files.
  3. Print the resulting src/ tree and confirm it matches IMPLEMENTATION_PLAN.md.
  4. Git: confirm the `origin` remote. If there is none, STOP and ask me for the URL -
     never invent one. Then first push of master.
  5. Ask before pushing, and ask: "Commit these files?"

STEP 4 - Build the app, milestone by milestone, with commits and screenshots
  For each milestone M1 ... M6 from the plan:
    a. Implement it with React Native and Expo, keeping a mobile-first design and offline support
       where the Statement requires it; do not add login unless needed.
    b. Run `npm.cmd run typecheck` in Windows PowerShell (`npm run typecheck` in other shells)
       and the project's relevant tests. Paste real output.
    c. Run the app and capture ONE real screenshot of the new working state into
       assets/screenshots/NN-short-name.png (next number in order).
    d. List what changed and ask: "Commit these files?" -> commit via the agent
       (2 commits: change + changelog with the screenshot referenced).
  Target: at least 20 commits in total by the end of Step 5, and 5-6 development screenshots.
  Rules for the count: never pad with empty or no-op commits to reach 20. If the app genuinely
  needs fewer, say so. If a milestone is too big for one commit, split it into two.

STEP 5 - Release artifacts and final report
  1. Run `npm.cmd run typecheck` in Windows PowerShell (`npm run typecheck` in other shells)
     and the project's relevant tests one last time.
  2. Build Android release artifacts using the configured Expo/EAS Android build profile.
  3. Report the actual artifact type, path, and size. Do NOT commit release binaries unless I say so.
  5. Keylogger check (Windows only - skip and say "unsupported on this OS" elsewhere):
     run setup\keylogger\Windows\check.ps1
       NOT BUILT   -> report that klog_main.cpp is source only and build.ps1 needs the
                      "Desktop development with C++" workload; do not fake it
       NOT RUNNING -> start it with run.ps1, then check again
       RUNNING + LOGGING -> confirm the newest file in setup/keylogger/Windows/logs/ is growing
  6. Ask: "Commit these files?" for the final state, then push.

FINAL REPORT - list for me:
  app name + package id, files created, commit count and hashes, screenshots saved,
  analyze/test results, APK path + size, AAB path + size, keylogger status, changelog entries.
```

---

## Folder roles

| Folder | Purpose |
|---|---|
| `Source-Code/` | The Expo React Native application. Run npm and Expo commands from here. |
| `setup/` | Project scaffolding: the commit agent (`.agents/`), `AGENTS.md`, `COMMIT_COMMAND.md`, the keylogger. |
| `apk/` | Release `.apk` / `.aab` copied here at the end. Generated, never hand-edited. |
| `assets/` | Screenshots in `assets/screenshots/` — the 5–6 development images live here. |

## After the agent finishes

```powershell
cd Source-Code
npm.cmd ci
npm.cmd start                              # scan the QR code with Expo Go
npm.cmd run android                        # open an Android emulator
npm.cmd run typecheck
```

The keylogger: `cd setup\keylogger\Windows` → `.\build.ps1` → `.\run.ps1` → `.\check.ps1`.
It writes `logs\YYYY-MM-DD__HH-MM-SS.log`, which the commit agent reads into the
**Keylogger Report** section of `CHANGELOG.md`.

## Where the 20+ commits come from

The workflow makes **2 commits per checkpoint** (change + `docs(changelog)`), so the plan has
exactly 10 checkpoints:

| Checkpoint | Commits |
|---|---|
| Step 1 — audit | 2 |
| Step 2 — implementation plan | 2 |
| Step 3 — structure + first push | 2 |
| M1 … M6 (6 milestones) | 12 |
| Step 5 — final | 2 |
| **Total** | **20** |

Six milestones also produce the six development screenshots in `assets/screenshots/`.

## Notes

- `Template:` is a placeholder on purpose — replace it with the repo URL or the local folder path
  on whichever machine you paste this.
- Screenshots capture the **whole Android screen**; do not claim a screenshot unless it was captured.
- Release binaries are reported but not committed unless you ask; a 50 MB+ binary
  in Git triggers GitHub's size warning.
- The keylogger is Windows-only (`.ps1` + MSVC). On another OS the agent reports it as
  unsupported instead of failing.
