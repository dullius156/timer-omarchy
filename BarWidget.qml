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
      if (mouseButton === Qt.LeftButton)
        root.opened = !root.opened
    }
  }

  Ui.PopupCard {
    id: popup
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.opened && root.service !== null
    centerOnBar: root.fixedEdge === "center"
    contentWidth: fittedContentWidth(Commons.Style.space(300))
    contentHeight: fittedContentHeight(panel.implicitHeight)

    onOpenChanged: {
      if (open) {
        minutes.field.value = Math.floor(root.service.savedSeconds / 60)
        seconds.field.value = root.service.savedSeconds % 60
      }
    }

    Column {
      id: panel
      width: parent.width
      spacing: Commons.Style.space(12)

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

        Ui.NumberField {
          id: minutes
          label: strings.t("minutes")
          to: root.service ? root.service.maxMinutes : 99
          fieldWidth: (panel.width - durationFields.spacing) / 2
          foreground: root.popupColors.text
        }

        Ui.NumberField {
          id: seconds
          label: strings.t("seconds")
          to: 59
          fieldWidth: minutes.fieldWidth
          foreground: root.popupColors.text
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
        enabled: root.service !== null && (root.busy || minutes.field.value + seconds.field.value > 0)
        opacity: actionButton.enabled ? 1 : 0.5
        onClicked: {
          if (root.busy) {
            root.service.cancel()
          } else {
            root.service.start(minutes.field.value, seconds.field.value)
            root.close()
          }
        }
      }
    }
  }
}
