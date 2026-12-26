import QtQuick
import QtQuick.LocalStorage
import Quickshell.Io
import qs.Commons as Commons

QtObject {
  id: root

  property int savedSeconds: 300
  property int remaining: 0
  property double deadline: 0
  readonly property bool counting: deadline > 0
  readonly property bool finishing: lockDelay.running
  readonly property int maxMinutes: 99

  function database(): var {
    return LocalStorage.openDatabaseSync("io.github.dullius.timer-omarchy", "1.0", "Timer", 16384)
  }

  Component.onCompleted: {
    try {
      database().transaction(function(tx) {
        tx.executeSql("CREATE TABLE IF NOT EXISTS duration (id INTEGER PRIMARY KEY, seconds INTEGER NOT NULL)")
        const rows = tx.executeSql("SELECT seconds FROM duration WHERE id = 1").rows
        if (rows.length) {
          const seconds = rows.item(0).seconds
          if (Number.isInteger(seconds) && seconds >= 1 && seconds <= maxMinutes * 60 + 59)
            savedSeconds = seconds
        }
      })
    } catch (error) {
      console.warn("Timer: could not load saved duration:", error)
    }
  }

  function start(minutes: int, seconds: int): void {
    const duration = minutes * 60 + seconds
    if (counting || finishing || minutes < 0 || minutes > maxMinutes || seconds < 0 || seconds > 59 || duration === 0)
      return

    savedSeconds = duration
    try {
      database().transaction(function(tx) {
        tx.executeSql("INSERT OR REPLACE INTO duration (id, seconds) VALUES (1, ?)", [duration])
      })
    } catch (error) {
      console.warn("Timer: could not save duration:", error)
    }

    remaining = duration
    deadline = Date.now() + duration * 1000
  }

  function cancel(): void {
    deadline = 0
    lockDelay.stop()
  }

  property Commons.Translations strings: Commons.Translations {
    directory: Qt.resolvedUrl("i18n")
  }

  property Timer ticker: Timer {
    interval: 100
    repeat: true
    running: root.counting
    onTriggered: {
      root.remaining = Math.max(0, Math.ceil((root.deadline - Date.now()) / 1000))
      if (root.remaining === 0) {
        lockDelay.start()
        root.deadline = 0
        notification.running = true
      }
    }
  }

  property Timer lockDelay: Timer {
    interval: 5000
    onTriggered: lockCommand.running = true
  }

  property Process notification: Process {
    id: notification
    command: ["omarchy-notification-send", "--app-name", "Timer", "-u", "critical",
              "-t", "5000", "--transient", root.strings.t("finished"), root.strings.t("locking")]
  }

  property Process lockCommand: Process {
    id: lockCommand
    command: ["omarchy-shell", "lock", "lock"]
    onExited: function(exitCode) {
      if (exitCode !== 0)
        console.warn("Timer: Omarchy lock command failed with exit code", exitCode)
    }
  }
}
