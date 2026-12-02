<p align="center"><img src="data/icons/io.github.imjaa.iCheck.svg" width="128" alt="iCheck logo"></p>

# iCheck

A small GNOME app for Ubuntu that turns today's Google Calendar events into a
checklist and keeps a record of what you finished each day.

## Features

- Loads the day's events from GNOME's calendar (the same events as the clock
  menu, so any account added in Settings → Online Accounts works).
- Tick plans off, add extra tasks, see "x of y done" progress.
- A note for each day (at the bottom) and a note on any task (the pencil
  button); both are saved with the day and included when it's exported.
- Every day is saved to `~/.local/share/icheck/YYYY-MM-DD.json`, including
  a copy of that day's events, so past days stay readable.
- Day-by-day navigation and a History view.
- Reminders (the alarm button, or "Manage reminders…" in the top-bar menu):
  give each one a name, the text to show, how often it repeats (minutes or
  hours) and optional active hours, e.g. every 45 min between 9:00 and 18:00.
  Each can be switched on or off from the list, the top-bar menu, or the
  "Turn off" button on the notification. Saved in
  `~/.local/share/icheck/reminders.json`.
- Top-bar icon (via the AppIndicator extension) with a menu and a live
  countdown for the current or next plan, which can be switched on or off.
- Follows the system dark/light switch while open.

## Requirements

Ubuntu 24.04 / GNOME 46 with Python 3, GTK 4, libadwaita
(`gir1.2-gtk-4.0`, `gir1.2-adw-1`) and the Ubuntu AppIndicators extension.
The Evolution calendar services must be enabled for events to load.

## Install

```sh
./install.sh            # install or update
./install.sh --remove   # uninstall (saved days are kept)
```

## Files

| Path | What |
|---|---|
| `icheck` | The app (Python, GTK 4 + libadwaita) |
| `data/io.github.imjaa.iCheck.desktop` | App launcher |
| `data/autostart/` | Starts the top-bar icon at login |
| `data/icons/` | App icon / logo and top-bar icon |
