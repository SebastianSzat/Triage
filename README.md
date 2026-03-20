# 🎯 Triage

A lightweight, offline-first, single-file task tracker built for environments where cloud tools are not an option and the incoming work refuses to come from just one place.

---

## The Story

I work as an Oracle Database System Administrator at a Hungarian non-profit organisation managing government IT infrastructure. The environment I landed in was not built from scratch — it was assembled over the years from several merged companies and departments, each bringing their own tools, processes, and habits with them.

The result is a fragmented landscape. At any given time I am watching alerts from two different monitoring platforms, working tickets from two or three different ticketing systems, reading two separate email inboxes, and answering questions from colleagues who walk up to my desk. None of these channels talk to each other. There is no single place where my full workload is visible.

For a while I could keep it manageable. But as I became more capable in these legacy systems, the volume grew with it — more systems trusted to me, more edge cases escalated to me, more requests landing from more directions. The hardest thing to track turned out to be the quiet ones: a ticket left waiting on a third party, an email thread parked until someone replies, a request someone mentioned in passing on a Tuesday that I fully intended to follow up on. The forgetting is rarely dramatic. It is just things that slip through the gap between channels.

I needed somewhere to funnel all of it into a single view. A real triage board.

The company tools were not the answer. Enterprise software chosen by committee, carrying years of legacy fields and workflow assumptions from companies that no longer exist. Heavyweight, slow, and not designed for the kind of mixed, multi-source workload I was dealing with. Online tools were also off the table — working on government infrastructure means taking data boundaries seriously. Even internal links going out to a third-party service are something to defend.

This was not the first time I had gone looking for a solution. Over the years I had tried most of the obvious candidates. Sticky notes and plain Notepad for the quick stuff. Excel spreadsheets that started tidy and became unmaintainable within a month. ClickUp, which is genuinely capable but far heavier than what I needed and tied to the cloud. Obsidian as a structured notes layer, good for documentation but not built for tracking live task state. At work, ServiceManager and Redmine — both functional, both carrying enough legacy cruft and committee-designed workflow to make them feel like more overhead than they saved.

Every tool had something right about it and something wrong. The cloud ones solved the interface problem but created a data problem. The local ones were either too simple or too complex. The enterprise ones were designed for a process, not for a person.

At some point the accumulated frustration of years of almost-right tools became more useful than any single tool had been. I sat down with a clear picture of what I actually needed — built from everything that had not worked — and wrote it in a day.

An offline HTML file turned out to be the right shape. One file. No installation. No server needed for basic use. Opens on any machine. Data stays local, in the browser. I can carry it on a USB drive if I need to.

The features are not speculative. The escalation system came from watching deadlines creep up silently. Source tagging came from needing to know at a glance whether something was a JIRA ticket or an email. Repeating tasks came from maintenance windows that recur on a schedule. Every field and every behaviour was shaped by a specific frustration with a previous tool, or a specific gap that none of them had filled.

The implementation was done with the help of an AI language model, which significantly accelerated turning a well-defined set of requirements into working code. The requirements themselves — what the tool needed to do and why — came from years of using everything else first.

*This story will grow as the tool does.*

---

## What It Is

**Triage** is a single-file HTML task tracker. Drop `triage.html` into a browser and it works. No internet connection, no npm, no build step, no account. All data is stored locally in the browser's IndexedDB, with an optional export to a JSON file for backup and portability.

It is built for people managing work that arrives from multiple sources simultaneously, where priority and urgency can change faster than a weekly planning meeting.

---

## Features

- **List and Kanban views** — prioritised grouped list or status-column board
- **P1–P4 priority system** with automatic deadline-driven escalation
- **Six task statuses** — New, In Progress, Handed Off, Waiting, Repeating, Done / Cancelled
- **Repeating tasks** — daily, weekly, monthly, or every N days; resets in place, tracks iteration count
- **Source and Tag tracking** — label tasks by origin system (JIRA, ServiceNow, email, etc.)
- **Urgency badges** — visual threshold indicators at < 24 h, < 6 h, < 3 h remaining
- **Overdue indicators** — pulsing highlight and badge for tasks past their deadline
- **Dual sort modes** — grouped by priority, or flat by nearest deadline
- **Bulk actions** — set status, priority, or due date across multiple selected tasks
- **Offline-first storage** — IndexedDB primary, localStorage fallback
- **Optional disk auto-save** — via File System Access API on Chromium served over localhost
- **Desktop notifications** — escalation alerts and repeating task reminders
- **Dark mode**
- **English / Hungarian UI** — language selector in Settings
- **No dependencies** — a single `.html` file, self-contained

---

## Quick Start

### Basic use (any browser)

Open `triage.html` in your browser. That is all. Data is saved automatically to IndexedDB on every change. Use the **💾 Save** button to export a JSON backup at any time.

### With silent disk auto-save (Chromium, Brave, Edge)

The File System Access API — which allows the app to write silently to a chosen file every 60 seconds — requires the page to be served over `http://localhost` rather than a `file://` URL. A minimal PowerShell server is included for this:

```powershell
powershell -ExecutionPolicy Bypass -File triage-server.ps1
```

> Run this command from the same directory that contains `triage.html` and `triage-server.ps1`.

Then open **http://localhost:8080/triage.html** in your browser.

In **Settings → Auto-Save to File**, click **Choose File…** and select or create a `.json` file. Triage will write to it automatically in the background.

> **Firefox note:** Firefox does not support `FileSystemFileHandle.createWritable()`. Auto-save is not available in Firefox. Use the manual Save / Load buttons instead.

---

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `N` | Open new task (when no input field is focused) |
| `Escape` | Close open modal |
| `Ctrl` / `Cmd` + `Enter` | Save task (when modal is open) |

---

## Development

The tool was built in a single day. That was only possible because the requirements were already fully formed — the product of years of using other tools, identifying exactly what each one got wrong, and knowing precisely what a better version would look like before a single line was written.

The implementation was carried out with substantial assistance from Claude (Anthropic), an AI language model, which accelerated the translation of a well-defined specification into working code. The specification itself — every field, every behaviour, every deliberate omission — is the result of operational experience, not the output of the process.

---

## License

Non-Commercial Open Source — see the full license header at the top of `triage.html`.

**In brief:** Free to use, copy, and modify with attribution. The in-app credit must be retained. The software may not be sold or bundled into a commercial product without written permission.

---

*For full feature documentation — all fields, all settings, keyboard shortcuts, data storage internals, and the repeating task system — see [MANUAL.md](MANUAL.md).*
