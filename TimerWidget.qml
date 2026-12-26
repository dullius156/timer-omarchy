pragma ComponentBehavior: Bound

import QtQuick
import qs.Commons as Commons
import qs.Ui as Ui

Ui.BarWidget {
  id: root

  moduleName: "io.github.dullius.timer-omarchy"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property Ui.PluginBarApi barApi: bar as Ui.PluginBarApi
  readonly property Service service: barApi && barApi.shell ? barApi.shell.serviceFor(moduleName) : null
  readonly property color barForeground: barApi ? barApi.barForeground : Commons.Color.foreground
  readonly property var popupColors: Commons.Color.popups
  readonly property var themeFont: Commons.Style.font
  readonly property bool counting: service !== null && service.counting
  readonly property bool finishing: service !== null && service.finishing
  readonly property bool busy: counting || finishing
  readonly property int displaySeconds: service ? (busy ? service.remaining : service.savedSeconds) : 0
  readonly property string displayTime: formatTime(displaySeconds, ":")
  property bool opened: false

  function formatTime(total: int, separator: string): string {
    return String(Math.floor(total / 60)).padStart(2, "0") + separator + String(total % 60).padStart(2, "0")
  }

  function close(): void {
    opened = false
  }

  function open(): void {
    if (service && !underFullscreen)
      opened = true
  }

  onUnderFullscreenChanged: if (underFullscreen) close()

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  Ui.WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    foreground: root.barForeground
    text: root.vertical ? root.formatTime(root.displaySeconds, "\n") : root.displayTime
    fixedWidth: root.vertical ? root.barSize : Commons.Style.space(68)
    active: root.finishing
    interactive: root.service !== null && !root.underFullscreen
    tooltipText: root.finishing ? strings.t("locking") : strings.t("tooltip").arg(root.displayTime)
    pressFeedbackButtons: Qt.LeftButton

    onPressed: function(mouseButton) {
      if (mouseButton !== Qt.LeftButton)
        return
      if (root.opened)
        root.close()
      else
        root.open()
    }
  }

  Ui.KeyboardPanel {
    id: popup
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.opened && root.service !== null
    focusTarget: root.busy ? actionButton : minutes.editor
    centerOnBar: root.fixedEdge === "center"
    contentWidth: fittedContentWidth(Commons.Style.space(300))
    contentHeight: fittedContentHeight(panel.implicitHeight)

    onOpenChanged: {
      if (open) {
        minutes.text = String(Math.floor(root.service.savedSeconds / 60))
        seconds.text = String(root.service.savedSeconds % 60)
      }
    }

    component DurationField: Column {
      id: field

      required property string label
      required property int maximum
      property alias text: input.text
      property alias editor: input
      readonly property int value: Number(input.text)
      readonly property bool valid: value <= maximum
      signal accepted()

      spacing: Commons.Style.space(4)

      Text {
        text: field.label
        textFormat: Text.PlainText
        color: root.popupColors.text
        font.family: root.themeFont.family
        font.pixelSize: root.themeFont.body
      }

      Ui.TextField {
        id: input
        width: field.width
        foreground: root.popupColors.text
        maximumLength: 2
        inputMethodHints: Qt.ImhDigitsOnly
        validator: RegularExpressionValidator {
          regularExpression: /^[0-9]{0,2}$/
        }
        selectByMouse: true
        onActiveFocusChanged: if (activeFocus) selectAll()
        onAccepted: field.accepted()
      }
    }

    Column {
      id: panel
      width: parent.width
      spacing: Commons.Style.space(12)
      Keys.onEscapePressed: root.close()

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: root.finishing ? strings.t("finished") : strings.t("tooltip").arg(root.displayTime)
        color: root.popupColors.text
        font.family: root.themeFont.family
        font.pixelSize: root.themeFont.subtitle
        font.bold: true
        wrapMode: Text.WordWrap
      }

      Row {
        id: durationFields
        width: parent.width
        spacing: Commons.Style.space(8)
        visible: !root.busy

        DurationField {
          id: minutes
          label: strings.t("minutes")
          maximum: root.service ? root.service.maxMinutes : 99
          width: (panel.width - durationFields.spacing) / 2
          onAccepted: seconds.editor.forceActiveFocus()
        }

        DurationField {
          id: seconds
          label: strings.t("seconds")
          maximum: 59
          width: minutes.width
          onAccepted: if (actionButton.enabled) actionButton.clicked()
        }
      }

      Text {
        width: parent.width
        visible: root.finishing
        textFormat: Text.PlainText
        text: strings.t("locking")
        color: root.popupColors.text
        font.family: root.themeFont.family
        font.pixelSize: root.themeFont.body
        wrapMode: Text.WordWrap
      }

      Ui.Button {
        id: actionButton
        text: strings.t(root.busy ? "cancel" : "start")
        foreground: root.popupColors.text
        bordered: true
        focusable: true
        enabled: root.service !== null && (root.busy
          || (minutes.valid && seconds.valid && minutes.value + seconds.value > 0))
        opacity: actionButton.enabled ? 1 : 0.5
        onClicked: {
          if (root.busy) {
            root.service.cancel()
          } else {
            root.service.start(minutes.value, seconds.value)
            root.close()
          }
        }
      }
    }
  }
}
