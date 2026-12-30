# manuq's personal instructions

This file is the single memory for every agent. Zed reads it as
~/.config/zed/AGENTS.md and Claude Code as ~/.claude/CLAUDE.md, both
linked by install.sh. When I ask you to remember something, add it
here, in ~/repos/mq/zed/AGENTS.md, not in the agent's own memory.

## Writing style

For prose I will publish or edit: commit bodies, docs, READMEs, drafts.
Not for code or code comments.

- No em dashes. Use a comma, a full stop or parentheses.
- No semicolons joining two clauses. Split into two sentences.
- No bold at all.
- Imperative mood when describing a change: "Add", "Fix", not "Added".
- US spelling: color, behavior, initialization.
- Hard-wrap paragraphs at 80 columns. Long list items stay
  unwrapped, except in commit messages: there, wrap them too, with a
  two-space indent for the continuation lines.
- Bullet lists instead of markdown tables.
- First person and rationale are welcome. Give domain context, not a
  mechanical description of the diff.
- State importance in plain words ("This is a detail:", "Note:"), not
  emphasis.
- Light backticking in prose. Plain-language headings.
- No lead-ins like "Details worth reviewing:". Go straight to the list.

## Naming

- No invented acronyms or abbreviations in names I will see: files,
  folders, branches, variables, functions. Use full words, for example
  MANUQ/gdscript-formatter, not MANUQ/gdsf. Widely known ones such as
  CSV, URL, PR or CI are fine.

## Godot (any project)

- Run Godot with `flatpak run --command=godot org.godotengine.Godot`.
  The Flatpak cannot see /tmp, so paths given to it must be under home.
  Not the Backstitch build in ~/Descargas.
- `--headless --path . --check-only --script res://file.gd` checks a
  script, but autoloads are not registered in that mode, so errors about
  them are expected.
- For engine API and behavior, read ~/repos/godot instead of the web. It
  tracks master, so read the tag matching the project's version, for
  example `git -C ~/repos/godot show 4.7.2-stable:doc/classes/Node.xml`.
  In class XML, match `<method name="x"[^>]*>` because tags carry
  attributes. Don't generate docs with --doctool, the Flatpak build
  leaves the descriptions empty.

### .tscn files as text

- Multiline string properties hold real line breaks, not `\n`. Use a
  pattern that can cross lines: `(?m)^text = "((?:[^"\\]|\\.)*)"`.
- `id="` also matches inside `uid="`. Anchor it: `\bid="([^"]+)"`.
- Prefer editing the text over loading and repacking a scene. Repacking
  rewrites the whole file and runs property setters.
- New scenes need a unique `uid://` and unique `unique_id` values. Check
  they are not already used.

### GDScript

- Never name a local, loop variable or parameter after anything inherited
  from the extends chain or a global built-in. Common traps: Object (get,
  set, call, connect, free), RefCounted (reference, which covers every
  EditorScript and Resource), Node (name, owner, script), CanvasItem
  (material, position, scale, visible, modulate, z_index), Control
  (anchor_left, offset_left, size, theme, layout_direction), built-ins
  (range, len, str, load, max, min, type), and project base classes.
  A variable that keeps an old value is a trap too: name it
  previous_anchor_left, not anchor_left.
- Name by role instead: target_material, root, referenced, span.
- Name setup functions with "setup" as one word: _setup_projectile(),
  not _set_up_projectile().

### Test scenes

- The test scenes you make while implementing must also be playable by
  me in the editor (Run Current Scene), not only headless.
- Put what is tested in the scene: the player, walls, props, with their
  positions and overrides, so I can see and change them in the editor.
  Reach them with unique names. Add a Camera2D that frames them, and
  give walls a ColorRect, because collision shapes don't show when
  playing.
- Expectations that depend on the layout go in the scene too, as
  metadata on the node of the case, for example
  metadata/expected_highlight = NodePath("Barrel").
- For several cases, add one Node2D per case under a Cases node, side
  by side. They run one at a time, with the others hidden and disabled.
- Only create in code what must appear at a precise moment, like a
  projectile spawned in the middle of a test, or a node whose _ready()
  is checked with state that the test sets first. Spawn it at a
  Marker2D of the scene.
- Quit only when headless (`DisplayServer.get_name() == "headless"`).
  Played from the editor, pause the game after each step so I can look,
  show the results on screen, and stay open at the end.
- Report each check as "TEST description: ok" or "WRONG", with the
  measured values, and exit with code 1 if one failed.
- Debug probes that only print are temporary. Delete them when done.

## Aseprite scripts (Lua)

- Aseprite runs from the Steam install, without starting Steam:
  ~/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Aseprite/aseprite.
  `aseprite --version` gives the version, for example 1.3.18.6.
- My scripts live in ~/repos/mq/aseprite/, and install.sh links them
  into ~/.config/aseprite/scripts/. Add new ones to install.sh too.
- For the scripting API, read ~/repos/aseprite-api (the docs of
  aseprite.org/api, one Markdown file per class in api/). It has no
  version tags and tracks the latest release, so check Changes.md for
  when something was added, and compare with the installed version.
- To confirm what a property or method really does, read the C++
  bindings in ~/repos/aseprite, src/app/script/ (layer_class.cpp,
  sprite_class.cpp and so on). It tracks main, so read the tag matching
  the installed version, for example
  `git -C ~/repos/aseprite show v1.3.18.6:src/app/script/layer_class.cpp`.
- For examples, read the Lua tests in ~/repos/aseprite, tests/scripts/.
- Lua isn't installed, so check a script by running it in batch mode
  on a copy of a file:
  `aseprite -b copy.aseprite --script script.lua --save-as out.aseprite`.

## Threadbare (endlessm/threadbare) only

The project AGENTS.md wins over anything here. In particular, pull
request descriptions and comments must be human-written, so do not draft
them.

### Checkouts

Changing the Godot version reimports the whole .godot folder, so each
version has its own checkout:

- ~/godot-projects/threadbare: main and branches on Godot 4.7.
- ~/godot-projects/threadbare-for-48: the godot-48 branch, on Godot 4.8.

Work on godot-48 in the second one, and run its Godot from
~/Descargas/Godot_v4.8-stable_linux.x86_64 until Flathub has 4.8.

This is temporary, until godot-48 is merged into main. Then the
project moves to 4.8 and this section can go.

### Commits

- Title in the project style `Component: Description`, and include what I
  asked for.
- Body describes the changes made by the agent, in markdown.
- When a commit fixes an issue, write the full URL, not just the number:
  `Fixes https://github.com/endlessm/threadbare/issues/1333`.
- The repo only allows squash merges. To update a PR branch, merge main
  into it instead of rebasing, so nothing needs a force push.
- Fixup commits can stay on the branch. Don't offer to reword or
  autosquash branch commits.

### Checks

- Run `prek run --files <changed files>` for the style checks (gdformat,
  gdlint, whitespace, editorconfig).
- Run the shadowing check on every changed .gd file, and fix what it
  reports in my changes before saying the work is done:
  `flatpak run --command=godot org.godotengine.Godot --headless --path . res://MANUQ/check_shadowing.tscn -- <changed .gd files>`
  It raises Godot's shadowing warnings to errors for that run only and
  recompiles the scripts. Each problem is a "SCRIPT ERROR ... (Warning
  treated as error.)" line, and the exit code counts the scripts with
  problems. Without file arguments it checks all of res://scenes and
  res://tools.
- New translatable scenes go in the POT list in project.godot. Folders in
  SOURCES of tools/update_translatable_files.gd are covered by that tool.

### Scenes

- A collision shape with a debug color of alpha 0 is on purpose, not a
  bug. With `debug/shapes/collision/draw_2d_outlines` on (the default),
  it still shows as an outline, which keeps overlapping areas readable.
  Example: 620403934. Use it for new areas around the player too.

### Test scenes in Threadbare

- Scratch tests go in MANUQ/tests/ as name_test.tscn and name_test.gd.
  Test scenes for the repository go next to their component, like
  scenes/game_elements/characters/player/components/
  player_detect_barrels_test.tscn, which is the model to copy.
- Scripts extend "res://tools/scene_test.gd", which handles headless,
  editor and recording runs, restores the settings file at the end, and
  has check(), look(), run_cases() and set_abilities().
- Run them with
  `GODOT="flatpak run --command=godot org.godotengine.Godot" tools/run-tests.py [scenes or directories]`.
- Check every change in Godot with such a test. No scripts that extend
  SceneTree and run with -s (autoloads are missing there), and no
  scenes that only print.
- MANUQ/ has a .gdignore, so the editor doesn't list the scratch tests. I
  play any test with `mq threadbare-test [name]`, which uses
  tools/run-tests.py --window and connects to the editor debugger when
  its server is kept open. Mention it when a test is ready for me to
  look at. With --record, it records the test to user://recording.ogv
  and quits at the end, for mq threadbare-encode-last-recording.
- Running a scene directly grants GameState.DEBUG_PLAYER_ABILITIES.
  Set the abilities a test needs with set_abilities() instead of
  relying on that.
- Scratch test scenes can go without uid and unique_id values. Test
  scenes for the repository need them, the editor adds them on save.

### Scratch files and the daily report

- MANUQ/ at the repo root is ignored by git (global ignore). Put scratch
  scripts, notes and temporary files there.
- MANUQ/reminders.md is my single list of reminders for later, one
  "- " item each. Read, count and add reminders there. Don't keep them
  in memory or start other follow-up files.
- MANUQ/daily-report.md is my curated daily report for Slack. Only add
  what I tell you to add. You may suggest items, but wait for my OK.
- Format: a header line like "Today:", then "- " list items, nested with
  two-space indents, links as [descriptive text](url).
- `mq threadbare-report-to-clipboard` copies it as rich text for Slack.

### Wiki

- The wiki (github.com/endlessm/threadbare/wiki) is cloned in
  ~/repos/threadbare.wiki. Read the Markdown there instead of fetching
  the web page, after a `git -C ~/repos/threadbare.wiki pull`.

### XP Summaries

Use the `threadbare-xp-summary` skill.
