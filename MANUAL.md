# Triage — User Manual

This document covers all features of Triage in detail. For background and quick start instructions, see [README.md](README.md).

---

## Table of Contents

1. [Interface Overview](#1-interface-overview)
2. [Adding Tasks](#2-adding-tasks)
3. [Task Fields Reference](#3-task-fields-reference)
4. [Priority System](#4-priority-system)
5. [Status Workflow](#5-status-workflow)
6. [Deadline Escalation](#6-deadline-escalation)
7. [Repeating Tasks](#7-repeating-tasks)
8. [Views](#8-views)
9. [Sorting](#9-sorting)
10. [Urgency and Overdue Indicators](#10-urgency-and-overdue-indicators)
11. [Tags and Sources](#11-tags-and-sources)
12. [Bulk Actions](#12-bulk-actions)
13. [Saving and Loading Data](#13-saving-and-loading-data)
14. [Desktop Notifications](#14-desktop-notifications)
15. [Settings Reference](#15-settings-reference)
16. [Keyboard Shortcuts](#16-keyboard-shortcuts)
17. [Language](#17-language)
18. [Data Storage Internals](#18-data-storage-internals)

---

## 1. Interface Overview

The interface is divided into several persistent bars and a main content area.

| Area | Description |
|------|-------------|
| **Header bar** | App title, quick-add form, Save / Load buttons, view toggles, theme, Settings |
| **Summary bar** | Live count of tasks in each status |
| **Sort bar** | Visible in List view only — switches between Priority and Deadline sort |
| **Bulk action bar** | Appears when one or more tasks are selected via checkbox |
| **Main area** | List view or Kanban view, depending on current mode |
| **Banners** | Warning ribbons for unsaved data and notification permission status |
| **Toasts** | Brief in-page notifications (bottom-right corner) |

---

## 2. Adding Tasks

### Quick-add (header bar)

Type a title into the text field and press **Enter** or click **+ Add**. The task is created immediately with the selected priority (P2 default, adjustable via the dropdown) and status *New*. All other fields default to empty.

### Full task modal

Click **＋ New Task** in the header to open the full edit form, where all fields can be set at creation time.

### Keyboard shortcut

Press **`N`** (when no input field is focused) to open the full add modal.

---

## 3. Task Fields Reference

| Field | Description |
|-------|-------------|
| **Title** | Required. Free text. |
| **Status** | Current state of the task — see [Status Workflow](#5-status-workflow). |
| **Base Priority** | P1–P4. The floor priority; escalation can raise it but never lower it. |
| **Source** | Where the task came from (JIRA, ServiceNow, email, verbal, etc.). Used for filtering at a glance. Autocompletes from your saved source list. |
| **Link (URL)** | Optional external link. Opens in a new tab. Protocols (`https://`) are added automatically if missing. |
| **Handed Off To** | Name or team the task has been delegated to. Informational only. |
| **Tags** | Comma-separated labels. Auto-suggested from existing tags. New tags are automatically added to the global tag list. |
| **Due Date / Time** | Deadline. Drives time-remaining display, urgency badges, and escalation. Cleared automatically when a task is closed. |
| **Notes** | Free-text notes field. Supports multi-line. |
| **Repeat Settings** | Visible only when Status is *Repeating* — see [Repeating Tasks](#7-repeating-tasks). |
| **↺N badge** | Shown on repeating tasks that have completed at least one iteration. The number is the iteration count. Read-only — updated automatically on each reset. |
| **Escalation** | Per-task override for automatic priority escalation — see [Deadline Escalation](#6-deadline-escalation). |

### Timestamps (bottom of modal)

When editing an existing task, three read-only timestamps are shown at the bottom of the form:

- **Created** — when the task was first saved (always shown)
- **Modified** — last time the task was changed (shown if different from created)
- **Closed** — when the task was moved to Done or Cancelled (shown if applicable)

### Locked fields on closed tasks

Tasks in *Done* or *Cancelled* status are locked for editing. All fields are disabled except **Status**. To make changes, change the Status to any active value first — the rest of the form unlocks immediately.

---

## 4. Priority System

Triage uses four priority levels:

| Level | Intended meaning |
|-------|-----------------|
| **P1** | Production issue or direct management request — needs attention now |
| **P2** | Important but not production-critical |
| **P3** | Test environment, low-urgency, or background work |
| **P4** | Backlog — parked until there is capacity |

Priority is displayed as a colour-coded badge on every task row and card. The **Base Priority** you set is the minimum — it can be raised automatically by the escalation engine (see below) but never lowered by it.

---

## 5. Status Workflow

| Status | Meaning |
|--------|---------|
| **New** | Task received, not yet started |
| **In Progress** | Actively being worked |
| **Handed Off** | Passed to another person or team; you are waiting for them |
| **Waiting** | Blocked on something external (approval, information, delivery) |
| **Repeating** | A recurring task — resets automatically on completion |
| **Done** | Completed. Task is locked and greyed out. Due date is cleared. |
| **Cancelled** | Will not be done. Closes and locks the task. Stops any recurrence. |

**Done** and **Cancelled** are considered *closed* statuses. Closed tasks:
- Are shown in a collapsed section below active tasks (List view) or below the columns (Kanban view)
- Have a grey background regardless of their priority colour
- Show a **↺ Reopen** button instead of the Done button
- Have all fields locked until status is changed back to an active value
- Are candidates for automatic cleanup (see [Settings — Closed Task Cleanup](#15-settings-reference))

---

## 6. Deadline Escalation

The escalation engine automatically raises a task's *effective priority* as its deadline approaches, without changing its *base priority*.

**Example:** A P4 task with a deadline 2 hours away will display and sort as P1 if the P4→P3, P3→P2, and P2→P1 thresholds have all been crossed. Its base priority remains P4. Remove the deadline or mark it done and it returns to P4.

Escalation is **off by default** on new tasks. Enable it per task using the checkbox:

> ☐ Auto-escalate this task based on deadline

### Global thresholds (Settings)

The default thresholds — applied to all tasks with escalation enabled but no custom values — are set in **Settings → Default Escalation Thresholds**:

| Transition | Default |
|------------|---------|
| P4 → P3 | 48 hours remaining |
| P3 → P2 | 24 hours remaining |
| P2 → P1 | 3 hours remaining |

### Per-task custom thresholds

In the task edit modal, after enabling escalation, check **Use custom thresholds** to set different values for that task only. This overrides the global defaults for that task.

### Escalation indicator

When a task's effective priority differs from its base priority, the priority badge shows a small **↑** arrow and the tooltip explains the escalation. The modal also shows a warning banner: *"Displayed as P1 in the list (escalated from P3 — 2h 15m)"*.

### Escalation notifications

When a task crosses a threshold, a desktop notification fires (if permission has been granted) and an in-page toast appears. Notifications are also sent when a task is saved and is already in an escalated state.

Repeating tasks are **exempt** from escalation — they use their own reminder system.

---

## 7. Repeating Tasks

Set a task's Status to **Repeating** to activate the repeat settings panel.

### Frequency options

| Type | Behaviour |
|------|-----------|
| **Daily** | Resets every day; reminder fires at 16:00 the day before |
| **Weekly** | Resets on a chosen day of the week; reminder fires 24 hours before |
| **Monthly (exact date)** | Resets on a chosen day of the month; reminder fires 1 week before |
| **Monthly (Nth weekday)** | e.g. 2nd Tuesday; reminder fires 1 week before |
| **Every N days** | Resets every N days from the current due date; reminder fires 24 hours before |

### How reset works

When a repeating task reaches its due date (checked every 60 seconds), or when you manually complete it — the **✓** action button in List view, or the **✓ Done** button on the Kanban card:

- The due date advances to the next iteration
- A **↺N** badge appears on the task showing how many times it has been completed
- The task is **not** duplicated — it resets in place
- Escalation state resets for the new deadline

To permanently stop a repeating task, set its status to **Cancelled**.

---

## 8. Views

Toggle between views using the **Kanban** / **List** button in the header.

### List view

Tasks are displayed as rows. In **Priority sort** mode, rows are grouped into collapsible P1, P2, P3, and P4 sections. In **Deadline sort** mode, all active tasks are shown in a single flat list ordered by nearest deadline first.

Closed tasks appear in a collapsible *Closed* section below the active list when **Show Closed** is toggled on.

Each row shows (left to right): checkbox, priority badge, urgency badge, status badge, title, tags, source, link icon, overdue flag, time remaining, and action buttons.

### Kanban view

Tasks are displayed in columns by status (New, In Progress, Handed Off, Waiting, Repeating). Each card shows the task title, priority badge, urgency badge, source, and time remaining.

Cards can be moved between columns by:
- **Drag and drop** — drag a card to another column
- **◀ ▶ buttons** — step one column left or right

The **Show Closed** button is hidden in Kanban view. Instead, a collapsible *Closed* section appears below the columns automatically.

---

## 9. Sorting

Sorting applies to **List view only**. The sort bar appears directly above the task list.

| Mode | Behaviour |
|------|-----------|
| **▼ Priority** | Tasks grouped into P1/P2/P3/P4 collapsible sections. Within each group, nearest deadline first. |
| **⏱ Deadline** | All active tasks in a single flat list, ordered by nearest deadline. Tasks with no deadline appear at the bottom. |

Effective priority (after escalation) is used for grouping in Priority mode.

---

## 10. Urgency and Overdue Indicators

### Urgency badges

Shown on tasks with a due date that has not yet passed:

| Badge | Colour | Meaning |
|-------|--------|---------|
| `< 24h` | Yellow | Less than 24 hours remaining |
| `< 6h` | Orange | Less than 6 hours remaining |
| `< 3h` | Red | Less than 3 hours remaining |

### Overdue indicator

Tasks where the deadline has passed (and are not closed) show:
- A pulsing red glow border on the row or card
- A **`!!!`** badge in the row

Urgency badges do not appear on overdue tasks — the overdue indicator takes over.

---

## 11. Tags and Sources

### Sources

Sources identify where a task came from — a ticketing system, an email inbox, a monitoring alert, a verbal request, etc. They appear as a small label on the task row.

Manage sources in **Settings → Task Sources**. Click the **×** next to a source chip to remove it. Sources are auto-added when you type a new value into the Source field on a task and save it.

### Tags

Tags are free-form labels for categorisation. Enter them comma-separated in the Tags field. Existing tags are shown as clickable chips below the input — click one to add it without typing.

Tags are auto-added to the global tag list (Settings → Tags) when you first use them on a task. Manage the list from Settings.

---

## 12. Bulk Actions

Select tasks using the **checkboxes** on the left of each row. Once one or more tasks are selected, the bulk action bar appears above the list.

Available bulk actions:

| Action | Description |
|--------|-------------|
| **Status** | Set all selected tasks to a chosen status |
| **Priority** | Set all selected tasks to a chosen base priority |
| **Set Due** | Set the same due date/time on all selected tasks |
| **🗑 Delete** | Permanently delete all selected tasks (requires confirmation) |
| **✕ Cancel** | Clear the selection |

> **Note:** *Cancelled* is intentionally absent from the bulk status dropdown. Cancelling a repeating task stops its recurrence permanently — a decision that warrants individual attention rather than bulk application. To cancel a task, open it and change the status in the edit modal.


---

## 13. Saving and Loading Data

Triage uses a layered persistence strategy.

### Layer 1 — IndexedDB (automatic)

All changes are saved to the browser's IndexedDB on every action. This happens silently in the background. Data persists across browser restarts as long as you use the same browser profile.

### Layer 2 — localStorage (automatic fallback)

Every save also writes to localStorage as a secondary backup. If IndexedDB fails, data is loaded from localStorage instead.

### Layer 3 — JSON file (manual or auto)

For portability and protection against browser data being cleared, you can save to and load from a plain `.json` file.

#### Manual save / load (any browser)

- **💾 Save** — downloads the current data as a `.json` file
- **📂 Load** — opens a file picker; loading a file replaces the current data

#### Silent auto-save (Chromium, Brave, Edge on localhost only)

The File System Access API allows the app to write to a file in the background every 60 seconds without prompting. This requires:

1. The page must be served over `http://localhost`, not `file://`
2. Run the included server: `powershell -ExecutionPolicy Bypass -File triage-server.ps1`
3. Open **http://localhost:8080/triage.html**
4. Go to **Settings → Auto-Save to File → Choose File…**

Once configured, the **●** indicator in the header shows the last save time. A warning appears if the last disk save is more than 5 minutes old.

#### Unsaved changes warning

If you close the browser tab or navigate away while there are unsaved changes (not yet written to a disk file), the browser will show a standard *"Leave site?"* confirmation dialog.

---

## 14. Desktop Notifications

Triage can send desktop notifications for:
- **Priority escalation** — when a task crosses an escalation threshold
- **Repeating task reminders** — when an iteration is approaching

Notifications also appear as **in-page toasts** (bottom-right corner) regardless of whether desktop permission has been granted. Toasts work on `file://` URLs and do not require any permission.

### Enabling desktop notifications

Go to **Settings → Notifications → Request Permission** and accept the browser prompt.

If notifications are blocked (the browser shows a denied state), a red banner appears at the top of the page with browser-specific instructions for re-enabling them.

> **Brave note:** Brave's default fingerprinting protection can block notifications even after permission is granted. If notifications are not arriving, click the 🦁 icon in the address bar → Site settings → Notifications → Allow.

---

## 15. Settings Reference

Open Settings from the **⚙ Settings** button in the header.

### Language

Click the **🇬🇧 English** or **🇭🇺 Hungarian** flag button to switch language. If the flag images do not render in your viewer, look for the **EN** and **HU** buttons in the Settings modal. The language is saved and restored on the next page load.

### Task Sources

Manage the list of sources that appear in the autocomplete dropdown on the task Source field. Add new ones manually or let them be added automatically when you type a new source on a task.

### Tags

Manage the global tag list. Tags from this list are shown as suggestion chips in the task edit form. New tags used on tasks are added here automatically.

### Closed Task Cleanup

Automatically delete Done and Cancelled tasks older than a set number of days.

| Setting | Description |
|---------|-------------|
| **Delete closed tasks older than N days** | Sets the age threshold |
| **🗑 Delete Now** | Runs the cleanup immediately against the current threshold |
| **Run automatically on page load** | If checked, cleanup runs silently every time the page is opened |

### Auto-Save to File

Configure the File System Access API integration for background disk saves. See [Saving and Loading Data](#13-saving-and-loading-data) for full details.

### Notifications

Request desktop notification permission, or check the current permission state.

### Default Escalation Thresholds

Set the global thresholds for automatic priority escalation:
- P4 → P3 when less than N [minutes / hours / days] remaining
- P3 → P2 when less than N [minutes / hours / days] remaining
- P2 → P1 when less than N [minutes / hours / days] remaining

These apply to all tasks that have escalation enabled but no custom per-task thresholds defined.

---

## 16. Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `N` | Open the New Task modal (only when no input field is active) |
| `Escape` | Close any open modal |
| `Ctrl` + `Enter` / `Cmd` + `Enter` | Save the current task (when the task modal is open) |

---

## 17. Language

Triage supports **English** and **Hungarian** interface languages. Switch using the flag buttons (**🇬🇧 / 🇭🇺**) in **Settings → Language**. On systems where flag emoji do not render, the buttons display as **EN** and **HU**.

The selected language is persisted in your saved settings and restored on the next page load.

All visible UI elements are translated, including:
- Buttons, labels, and placeholders
- Status and priority labels everywhere they appear
- Modal titles, hints, and form fields
- Confirmation dialogs, toast messages, and error text
- Notification messages

Internal data (task IDs, status values, JSON keys) always remain in English regardless of the selected language.

If a translation key is missing in the selected language, the English text is used as a fallback automatically.

---

## 18. Data Storage Internals

This section is for users who need to understand how their data is stored or want to move it between machines.

### Storage locations

| Location | What is stored | Cleared by |
|----------|----------------|------------|
| IndexedDB (`triageDB`) | All tasks and settings | Clearing browser site data |
| localStorage (`triage_data`) | All tasks and settings (backup copy) | Clearing browser site data |
| localStorage (`triage_theme`) | Current theme (light/dark) | Clearing browser site data |
| JSON file (optional) | All tasks and settings | Never — it is a plain file on disk |

### JSON file format

The exported/saved JSON has the following top-level structure:

```json
{
  "tasks": [ ... ],
  "settings": { ... }
}
```

Each task object contains all fields including `id`, `title`, `status`, `basePri`, `dueDate`, `tags`, `source`, `repeat`, `esc`, timestamps, and internal state fields.

### Moving data between machines or browsers

1. On the source machine: **💾 Save** to export a `.json` file
2. On the target machine: **📂 Load** to import it

The JSON file is the portable format. IndexedDB and localStorage data is browser-profile-specific and cannot be transferred directly.

### Data privacy

No data ever leaves the machine. There are no analytics, no telemetry, no external requests of any kind. The entire application — HTML, CSS, and JavaScript — is contained in a single file with no network dependencies at runtime.
