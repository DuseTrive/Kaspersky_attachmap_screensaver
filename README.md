<p align="center">
  <img src="docs/assets/header.gif" alt="Cyber Map Screen Saver" width="900">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white" alt="PowerShell 5.1+">
  <img src="https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white" alt="Windows">
  <img src="https://img.shields.io/badge/browser-Microsoft%20Edge-0C59A4?logo=microsoftedge&logoColor=white" alt="Microsoft Edge">
</p>

# Kaspersky cyber map screen saver

A tiny PowerShell "screen saver": when the computer has been idle, Task
Scheduler starts the script, which shows the
[Kaspersky cyberthreat real-time map](https://cybermap.kaspersky.com/) full
screen. As soon as the mouse moves, the map closes.

<p align="center">
  <img src="docs/assets/usage.gif" alt="Running Kaspersky_attachmap_opener.ps1" width="760">
</p>

## How it works

`Kaspersky_attachmap_opener.ps1`:

1. Starts Microsoft Edge in full-screen kiosk mode on the map, using its own
   temporary profile folder (`%TEMP%\KasperskyMapScreensaver`) so it does not
   touch your normal Edge windows.
2. Reads the mouse position, then checks it again every `-PollSeconds`.
3. When the mouse moves (or the Edge window is closed), it stops the Edge
   process it started and exits.

The script itself does not wait for idle time; Task Scheduler does that.

## Requirements

- Windows 10 or 11 with Microsoft Edge
- Windows PowerShell 5.1 or PowerShell 7 (uses Windows Forms to read the cursor position)

The script is not signed. If Windows blocks it after download, read it first,
then run `Unblock-File .\Kaspersky_attachmap_opener.ps1`.

## Usage

```powershell
# Show the map now; move the mouse to close it
.\Kaspersky_attachmap_opener.ps1

# Options
.\Kaspersky_attachmap_opener.ps1 -PollSeconds 2
.\Kaspersky_attachmap_opener.ps1 -Url "https://cybermap.kaspersky.com/"
```

| Parameter | Default | Meaning |
|-----------|---------|---------|
| `-Url` | `https://cybermap.kaspersky.com/` | Page to show (must start with `https://`) |
| `-PollSeconds` | `1` | Seconds between mouse checks (1 to 60) |

## Run it as a screen saver (Task Scheduler)

1. Open **Task Scheduler** and choose **Create Task**.
2. **General**: run only when the user is logged on (the map must appear on your desktop).
3. **Triggers**: New, **On idle**.
4. **Conditions**: tick **Start the task only if the computer is idle for** and pick a time, for example 15 minutes.
5. **Actions**: New, program `powershell.exe`, arguments:

   ```
   -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "<folder>\Kaspersky_attachmap_opener.ps1"
   ```

## Project layout

```
Kaspersky_attachmap_opener.ps1   The script described above
Powershell screen saver          Older stand-alone version that waited 15 minutes itself
                                 and used Internet Explorer (kept for reference; IE is retired)
docs/assets/                     README images
```

## Security notes

- No credentials, no data stored. It only opens a public web page.
- It stops only the Edge process it started, not other browsers.

## Testing

There are no automated tests. Run the script, wait for the map, then move the mouse.

## Disclaimer

This is a personal project and is not affiliated with or endorsed by Kaspersky.
The map is Kaspersky's public website.

## Licence

No licence file is included yet.
