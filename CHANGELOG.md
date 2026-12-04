# Changelog

Each release's section is used as its release notes: on the GitHub release
page and in the app's update window. `scripts/release` refuses to build a
version that has no section here.

## 0.8.7 — 2026-12-04

- **Dates on tasks.** Give a task a day it's due.
  - On the Mac, choose Task › Set Date… (⇧⌘T) for a popover with Today,
    Tomorrow, Next Week, a calendar and Remove Date. The date shows at the
    end of the task: "Today" in blue, overdue in red, otherwise
    "Tomorrow", the weekday or a date such as "Fri 11 Dec". Click it to
    change it. Task › Remove Date takes it off.
  - On iPhone and iPad, long-press a task and choose Set Date…, or tap the
    calendar button in the bar above the keyboard. The date shows under
    the task.
  - The date is kept in the task's line in the file, in the same hidden
    comment as its other settings, so it syncs like everything else.
    Headings can't have one, and pressing Return in a dated task doesn't
    copy the date to the new task.
- **Scheduled.** A new entry at the top of the sidebar gathers every
  dated task from all your lists, under Overdue (in red), Today,
  Tomorrow and then each day after. On the Mac it's also View › Scheduled
  (⇧⌘0).
  - Each task shows which list it's in, and the tasks it's under.
  - A dated task's subtasks are listed under it, indented. They don't
    need dates of their own, and they leave Scheduled along with it. A
    subtask with its own date shows under that day instead.
  - Tick a task off right there. It stays, ticked, until the end of its
    day; done tasks that were overdue drop off.
  - Click a task to open its list at that task. Right-click for Today,
    Tomorrow, Next Week or Remove Date (on iPhone, swipe or long-press).
  - The sidebar entry has a badge counting the open tasks due today or
    earlier.
  - Repeating checklist templates aren't included; the copies made from
    them are.
- **Files from outside the lists folder can be favourites.** On the Mac,
  right-click a file you've added to the sidebar, or a list in a folder
  you've added, and choose Add to Favourites. Another Mac that has the
  same file shows it as a favourite too; where the file isn't there
  (including on your iPhone) it's just not shown. Removing the file from
  the sidebar removes it from Favourites; Locate… keeps it there.
- **Fixed: deleting, cutting or moving selected tasks could lose text at
  the top of a list.** Text before a list's first task, and settings
  written after its title, were dropped when you deleted, cut or pasted
  a selection of tasks. They're now kept.

## 0.8.6 — 2026-12-01

- **Favourites.** Pin the lists you use most to a Favourites section at
  the top of the sidebar.
  - On the Mac, right-click a list and choose Add to Favourites (or
    Remove from Favourites). On iPhone and iPad, long-press a list for
    the same, or swipe it to the right.
  - Favourites are kept in the lists folder, so they sync through iCloud
    Drive: a list pinned on the Mac is pinned on your iPhone too.
  - Lists in folders and repeating checklists can be pinned. Files and
    folders added from outside the lists folder can't.
  - A favourite also stays where it always was in the sidebar. On the
    Mac you can drag a task onto either row to move it to that list.
  - Renaming a list or folder keeps it pinned; moving it to the Trash
    unpins it.
- **Dragging a task scrolls the list.** On the Mac, drag a task's bullet
  near the top or bottom of the list and the list scrolls, faster the
  closer you are to the edge, so you can move a task further than one
  screen.
- **Fixed: a dragged task could disappear into a hidden task.** With
  decrufted tasks hidden, dropping a task just after one could make it
  that hidden task's subtask, so it vanished. It now goes under the
  visible task above instead.

## 0.8.5 — 2026-12-01

- **Fixed: on a task that wraps onto several lines, the bullet sat
  halfway down.** The bullet (or tick box) and the collapse arrow now
  line up with the task's first line, as they do for headings. Tasks
  that fit on one line look the same as before.
- On the Mac only: the iPhone and iPad app already did this.

## 0.8.4 — 2026-11-30

- **Fixed: lists opened in a new window showed a blank window.** The
  window was waiting to appear before loading its list, but with nothing
  loaded it never counted as having appeared. It now loads the list
  straight away.

## 0.8.3 — 2026-11-30

- **Open a list in a window of its own.** Right-click a list in the
  sidebar and choose Open in New Window. That works for any list,
  including repeating checklists, their copies and linked files.
  - Each window shows one list, without a sidebar. Choosing Open in New
    Window again for a list that already has a window brings that window
    to the front.
  - The menu commands (Toggle Done, Decruft, Sort, Save, Reload and the
    rest) act on the list in the window in front.
  - Windows left open come back when you relaunch Listful.
  - Renaming a list, or the folder it's in, keeps its window on it. A
    list moved to the Trash, or removed elsewhere, shows as not found in
    its window.
  - A list can be open in the main window and its own window at once.
    Each saves to the file, and the other picks up the change within
    about half a second, as it does for changes from another Mac.
  - Tasks can't be dragged onto other lists from these windows, since
    they have no sidebar.
- On the Mac only for now.

## 0.8.2 — 2026-11-29

- **Web links in tasks are clickable.** Anything starting `http://` or
  `https://` in a task is shown as a link, coloured and underlined.
  - On the Mac, click a link in a row you're not editing to open it in
    your browser; the pointer becomes a hand over it. While you're
    editing the row, a click still places the cursor, so Cmd-click to
    open the link.
  - On iPhone and iPad, tap a link in a row you're not editing to open
    it. Tapping elsewhere in the row edits it as before.
  - Punctuation just after a link, such as a full stop, or a closing
    bracket around `(https://…)`, isn't taken as part of it. Brackets
    that belong to the address, as in Wikipedia's, are kept.
  - Text without `http://` or `https://`, like `example.org`, isn't
    treated as a link.
- Links in notes (the grey text under a task that isn't a task itself)
  are clickable too.

## 0.8.1 — 2026-11-28

- **Choose the device that makes each repeating checklist.** 0.8's “Made
  on” setting applied to every repeating checklist at once. It's now set
  for each checklist separately, so a daily list can be made only on your
  home Mac while a weekend one is made wherever you are. On the Mac it's
  in the checklist's schedule (Edit… on the template); on iPhone and iPad
  it's Made On in an open template's menu. The template's bar says which
  device makes it. Any device remains the default, with versions made on
  two devices merged as in 0.8.
- The setting has gone from Settings.
- **No more doubled conflict copies.** When two Macs both found the same
  hidden iCloud version of a list, each saved it as a “(conflict …)”
  list, and iCloud renamed one “… 2”. Now a version that's already been
  saved isn't saved again, and an identical “… 2” of a conflict copy is
  moved to the Trash. The conflict copy itself is an older version of the
  list, kept so you can check it for anything you need; trash it when
  you're done.

## 0.8 — 2026-11-27

- **Repeating checklists made on two devices at once now merge.** If two
  Macs (or a Mac and an iPhone) are out of touch when a new day's
  checklist is due, say one on a train without a connection, each makes
  its own copy and you tick things off in both. When they sync, the two
  versions used to clash: one was saved as a separate “(conflict …)”
  list, or iCloud quietly kept only one of them, losing what you'd done
  in the other. Now they're merged task by task:
  - A task ticked on either device is ticked.
  - Tasks added on either device are kept, in the place you added them.
  - A task moved on one device (to another day or heading) is moved,
    not doubled.
  - A routine task from the template that you decrufted on one device
    stays gone.
  - A carried-over task that one device doesn't have is kept, in case
    that device never had it.
- **Or let one device make them.** Settings › Repeating checklists ›
  Made on chooses Any device (the default, with the merging above) or
  just this one. With one device chosen, the others never make copies;
  they show each one once it has synced from that device, so that device
  needs to be on and online first. The choice is shared by all your
  devices.
- **No more silently lost versions of other lists.** When iCloud kept
  only one version of any other list changed on two devices at once, the
  other is now saved beside it as a “(conflict …)” list, and Listful
  says so.
- The same applies in the iPhone and iPad app.

## 0.7.1 — 2026-11-27

- **Decruft now always deletes done tasks.** Decruft Done Tasks
  (Cmd-Shift-D) used to hide done tasks by default, leaving them in the
  list file, and deleting them was an option in Settings. Hidden tasks
  got in the way, so Decruft now always deletes them, and the setting is
  gone. Any open subtasks under a done task are kept and move up into
  its place.
- Tasks hidden by an earlier Decruft are deleted too the next time you
  decruft. Until then, View ▸ Show Decrufted Tasks still shows them.
- The same applies in the iPhone and iPad app.

## 0.7 — 2026-11-19

- **Only tasks are tasks.** Text in a list file that isn't a task or a
  heading (paragraphs, notes under a task, numbered lines) used to be
  turned into tasks. Now it's shown as it is, in grey under the task or
  heading it follows, and left alone: it can't be edited in Listful, but
  it stays in the file exactly as written and moves with its task.
- **`{…}` attribute blocks are hidden everywhere.** Blocks like `{#id}` or
  `{.class}` at the end of a task were shown as part of its text, and a
  line holding nothing but one (`- [ ] {#id: …}`) showed as an empty
  task. Both are now hidden, as they already were on headings, and kept
  in the file.
- Pasting plain lines still makes a task of each.
- The same applies in the iPhone and iPad app.

## 0.6 — 2026-11-17

- **Your task lists move to iCloud Drive › Listful.** Listful now has a
  folder of its own in iCloud Drive, shown in Finder as **iCloud Drive ›
  Listful** with the app's icon. The coming iPhone and iPad app uses the
  same folder, so your lists are there on every device without choosing
  anything, and it no longer relies on Desktop & Documents syncing being
  on.
  - The folder appears on your Macs once the iPhone or iPad app has been
    opened on your Apple Account. Until then nothing changes.
  - Then, if your lists are in the old place, `Documents › Task Lists`,
    Listful offers to move them: **Move Lists**, **Not Now** (it asks
    again next time) or **Keep Using “Task Lists”**. Everything moves:
    lists, folders and repeating checklists, including files iCloud
    hasn't downloaded to this Mac. The empty Task Lists folder goes to the
    Trash afterwards.
  - Move them on one Mac only. Your other Macs see the lists have gone
    and switch to the new folder by themselves, as long as they have
    Listful 0.6. Update every Mac **before** moving, because an older
    Listful would keep using the old folder.
  - If iCloud Drive › Listful already has a list with the same name and
    different contents, yours is kept beside it as “Name 2” and Listful
    tells you. Identical copies are merged.
  - A folder you chose yourself in Settings stays as it is. To move it,
    use **Settings › Move to iCloud Drive…**.

## 0.5 — 2026-11-14

- **Folders in the sidebar.**
  - **Subfolders** of your Task Lists folder now appear in the sidebar as
    folders you can open and close, each with its lists. Make one with
    **File › New Folder…** (or the + button), and right-click a folder to
    add a list to it, rename it, show it in Finder or move it to the
    Trash (Listful asks first, since its lists go too). New Task List
    (Cmd-N) puts the new list in the folder of the list you're in.
  - **Folders from elsewhere**, such as Dropbox or OneDrive, can be added
    with **File › Add Existing Folder…** (Cmd-Shift-O) or by dragging the
    folder onto the sidebar. They appear under Other Folders, their lists
    are edited where they are, and the sidebar keeps up as lists are
    added or removed there. Right-click one to remove it from the
    sidebar; the folder itself isn't touched.
  - Lists in folders work like any other: rename them, trash them, or
    drag a task onto one to move it there. Only one level of folders is
    shown.
- **Sort tasks A–Z.** **Task › Sort A–Z** (Cmd-Option-S) sorts the level
  you're on: the task you're in and the ones alongside it. To sort a
  task's subtasks, click into one of them. On a heading it sorts the
  tasks under it, and with no task selected it sorts the top level.
  Numbers sort by value, so "2" comes before "10", and subtasks move
  with their tasks. Top-level tasks stay between the headings around them.
- **Heading attributes are hidden.** Markdown files written for Pandoc,
  kramdown and the like can end a heading with an attribute block, as in
  `## Setup {#setup}`. Listful now shows just "Setup", and keeps the
  `{#setup}` in the file, after the heading's new text if you rename it.

Groundwork for an iPhone and iPad version, which will read and write the
same Task Lists folder in iCloud Drive. Listful now handles iCloud files
properly:

- **Lists that aren't downloaded yet open without freezing.** With
  "Optimize Mac Storage" on, or straight after another Mac changes a
  list, iCloud may not have the file's contents on this Mac yet. Opening
  such a list used to freeze the window while it downloaded. It now
  shows "Downloading from iCloud…" and opens once the file arrives.
- **A list that can't be read is never saved over.** If a list couldn't
  be read (offline, say, before iCloud had downloaded it), Listful used
  to show it as empty, and typing into it could replace the file with
  the empty list. It now says it can't open the list, offers Try Again,
  and saves nothing until the file has been read.
- **Plays by iCloud's rules for reading and writing files.** Listful now
  reads, saves, renames and trashes lists the way Apple asks apps to for
  iCloud Drive files, so iCloud knows a file is being changed and treats
  a rename as a rename rather than a new file.
- **Lists stored only in iCloud still count.** On iPhone and iPad (and
  older Macs), iCloud keeps a file it hasn't downloaded as a hidden
  stand-in. Listful now lists such files under their real names, starts
  downloading them when opened, and won't create a new list with the same
  name.

## 0.4 — 2026-11-06

- **Select several tasks.** Shift-Up or Shift-Down while editing a task
  selects it and the tasks above or below; Shift-click selects everything
  down to the task you click; dragging from one task's text into another
  selects the tasks in between; Escape selects the task you're editing.
  Selected tasks are highlighted. Then:
  - **Copy, Cut and Paste** work on whole tasks, with any tasks nested
    under them. Copied tasks paste into other apps as a Markdown list.
    Paste with tasks selected replaces them.
  - **Delete** removes them, **Tab** and **Shift-Tab** indent and outdent
    them, and **Cmd-Return** marks them done (or open again if they're all
    done already).
  - **Up** and **Down** move the selection, **Cmd-A** selects every task,
    and **Return** or **Escape** go back to editing.
- **Paste several lines as tasks.** Pasting text with more than one line
  into a task, from Listful or another app, adds each line as a task below
  it, keeping any Markdown nesting, ticks and headings. Pasted into an
  empty task, the lines take its place.
- **Delete at the start of a task joins it to the one above.** The task's
  text is added to the end of the task above, with the cursor where they
  meet, and its subtasks come along as that task's last subtasks. Before,
  Delete only removed a task once it was empty. Delete at the start of a
  heading turns it back into a task, as it already did for an empty one.
- **Listful on several Macs.** If you run Listful on more than one Mac
  sharing a folder through iCloud:
  - **Only the Mac you're using makes repeating copies.** At midnight, or
    when a Mac wakes, Listful now waits until someone is actually using
    that Mac before making a new period's copy, and after a wake it gives
    iCloud 45 seconds to bring in a copy made elsewhere. Before, every
    Mac with Listful open made its own copy at midnight, and iCloud kept
    them all, renaming the extras ("Daily 2026-11-06 2").
  - **Duplicate copies are merged.** If two Macs do make the same copy,
    the second is folded into the first: a task ticked in either stays
    ticked, tasks added to only one are kept, and the duplicate goes to
    the Trash. Until then it's listed under its template, marked "(2)",
    rather than among your other lists.
  - **A list renamed or deleted on another Mac stays gone.** If that
    happened while it was open here, Listful could write it back under its
    old name. Now it doesn't; any changes you'd just made are saved beside
    it as a conflict copy instead.

## 0.3.2 — 2026-11-04

- **Delete decrufted tasks.** A new setting, Settings ▸ Decruft ▸ Delete
  decrufted tasks, makes Decruft Done Tasks delete done tasks from the list
  instead of hiding them. Tasks decrufted earlier are deleted too. An open
  task nested under a done one isn't lost: it moves up to take the done
  task's place. It's off unless you turn it on.

## 0.3.1 — 2026-11-04

- **Drag tasks into other lists.** Drag a task's dot onto a list in the
  sidebar to move it there, along with any tasks nested under it. The list
  is outlined while you're over it. The task goes at the end of that list,
  at the top level, and leaves this one. This works for repeating
  checklists, their copies and files from elsewhere too.

## 0.3 — 2026-11-04

- **Repeating checklists.** File ▸ New Repeating Checklist… (Cmd-Shift-N)
  makes a template: name it, choose how often it repeats, then fill in its
  tasks. It can repeat every day, every weekday, weekly on the days you
  pick, monthly on a given day (or the last day), quarterly, or yearly on a
  date. Templates are listed under Repeating in the sidebar, and a bar at
  the top of each one shows its schedule, with Edit… to change it.
- **A fresh copy each time it's due.** When a new period starts, Listful
  copies the template into a new list named with the date, such as
  "Morning Routine 2026-11-03", titled "Morning Routine — Tue 3 Nov". It
  checks when it opens, when you switch back to it, at midnight and when
  the Mac wakes. If it hasn't run for a while, it makes only the current
  period's copy, not one for every day you missed. Earlier copies stay in
  the sidebar as they were.
- **Carry over unfinished tasks.** Turn this on for a template, and each new
  copy starts with the open tasks left in the previous copy. They're moved,
  not duplicated, so yesterday's list ends up showing what you did. Done
  subtasks travel with their unfinished parent. A task the template already
  has isn't added twice, and tasks under a heading stay under that heading.
  If you were looking at the previous copy, Listful switches to the new
  one.
- **Copies grouped under their template.** In the sidebar, each repeating
  checklist's copies are listed beneath it by date. The newest is always
  shown, and so is any older copy that still has tasks left. Older copies
  with everything ticked are folded into "Earlier". Copies no longer appear
  among your other lists.
- Templates are ordinary Markdown files in a Templates folder inside your
  task-list folder, so they sync with iCloud like your lists. The schedule
  is a hidden comment under the title.

## 0.2.2 — 2026-11-02

- **No more spinning beachball when switching back to Listful.** Coming
  back to the app could freeze it for a second or more while it re-read
  your lists to refresh their names in the sidebar, especially for lists
  kept in iCloud Drive while it was syncing them. Those reads now happen in
  the background, so the window stays responsive and the sidebar names
  update a moment later. Checking whether the open list was changed on
  another Mac or in another app works the same way.

## 0.2.1 — 2026-10-29

- **Drag tasks to move them.** Press on a task's dot and drag it up or down
  to move it, along with any tasks nested under it. A line shows where it
  will land; drag left or right to change how deeply it's nested there.
  Dropping it inside a collapsed task or heading opens it up so the task
  stays in view. A click on the dot without dragging still marks the task
  done.
- **The task you're editing stays in view.** In a long list, pressing Return
  at the bottom of the window, arrowing down past its edge, or typing until
  a task wraps onto another line now scrolls the list just enough to keep
  that task visible. Before, the cursor could disappear below the window.
- **App icon fixed on macOS 26 and later.** The icon was being shown shrunk
  inside a grey square in the Dock and Finder. It now fills its space like
  other apps' icons.

## 0.2 — 2026-10-21

- **Check for Updates.** Listful ▸ Check for Updates… looks for a newer
  version and offers to download and install it. Updates are signed and
  verified before they're installed.
- **Automatic update checks.** On its second launch Listful asks whether to
  check for updates automatically. You can change this any time in
  Settings ▸ Updates.
- Release notes like these are now shown in the update window, so you can
  see what's changed before installing.

Coming from 0.1? That version can't update itself, so download this one from
the release page once. Later versions will install from within the app.

## 0.1 — 2026-10-20

First release.

- **Outliner task lists.** Each line is a task; nest tasks with Tab and
  Shift-Tab, and collapse or expand a task's children with Cmd-Up and
  Cmd-Down. Move tasks with Cmd-Shift-Up and Cmd-Shift-Down.
- **Return** adds a task below. In the middle of a task it splits the text at
  the cursor; at the very start it adds an empty task above. Return on an
  empty nested task steps it back out a level, as in other outliners.
- **Done and decrufted.** Cmd-Return marks a task done (ticked, struck
  through, or both — choose in Settings). View ▸ Decruft Done Tasks
  (Cmd-Shift-D) tidies done tasks away without deleting them; View ▸ Show
  Decrufted Tasks (Cmd-Shift-H) brings them back.
- **Headings.** Type `# `, `## ` or `### ` at the start of a task, or use
  Task ▸ Heading 1–3 (Cmd-Option-1–3), to make a heading. Collapsing a
  heading hides its section. A `#` title on a file's first line is shown as
  the list's title.
- **Plain Markdown files.** Every list is an ordinary `.md` task list you can
  open in any editor. Hand-edited files with tabs, `*` or `+` bullets or
  uneven indentation are read sensibly.
- **Sidebar of lists.** Lists live in one folder (default
  `~/Documents/Task Lists`, changeable in Settings), plus any Markdown files
  elsewhere you add with File ▸ Add Existing File… (Cmd-O). Create, rename and
  move lists to the Trash from the sidebar.
- **Edits from elsewhere.** If a list changes in another app or on another
  Mac (e.g. via iCloud), Listful reloads it. If you've both changed it, the
  two versions are merged; when they clash, your version is saved beside the
  file as "Name (conflict <date>).md" and Listful tells you.
- Saves automatically as you type.
- Universal app for Apple silicon and Intel Macs, macOS 14 or later, signed
  and notarized by Apple.
