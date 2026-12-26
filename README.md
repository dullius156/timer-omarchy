# Timer for Omarchy

Set a countdown in minutes and seconds from the Omarchy bar. When it reaches zero, Timer shows a notification and locks your session five seconds later using the Omarchy lock screen.

## Installation

Run these commands from the repository root.

```sh
PLUGIN_DIR="$HOME/.config/omarchy/plugins/io.github.dullius.timer-omarchy"
mkdir -p "$PLUGIN_DIR"
cp -r manifest.json TimerWidget.qml Service.qml README.md LICENSE i18n "$PLUGIN_DIR/"
omarchy plugin validate "$PLUGIN_DIR"
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.dullius.timer-omarchy
```

If the clock icon does not appear in the bar, run `omarchy bar put io.github.dullius.timer-omarchy --section right`.

## Usage

1. Click the clock icon in the bar.
2. Enter 0–99 minutes and 0–59 seconds. Press **Tab** to switch fields. The default duration is five minutes.
3. Click **Start**. Timer saves the duration and shows the remaining time in large, centered digits in the panel.
4. Click **Cancel** to stop the countdown or cancel the pending lock during the five-second warning. If the panel is closed, click the clock icon to reopen it.

Timer remembers the last used duration across shell restarts. Reloading the plugin stops any running countdown.

## Dependencies

Omarchy Shell with support for third-party services and bar widgets (4.5 or 4.6+), Quickshell, Qt Quick LocalStorage with SQLite, and the native `omarchy-notification-send` and `omarchy-shell` commands. The plugin runs inside the existing Omarchy Shell process.

## Removal

```sh
omarchy plugin disable io.github.dullius.timer-omarchy
omarchy plugin remove io.github.dullius.timer-omarchy
```
