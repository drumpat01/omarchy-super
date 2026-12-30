import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "patrick.super"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property bool remoteMode: false
  property int agentWindows: 0
  property bool fastdeskUp: true
  property bool homeworldUp: true
  property bool vncUp: true
  property bool agentsUp: true
  property int stackActive: 13
  property int stackTotal: 13

  readonly property string homeBin: (Quickshell.env("HOME") || "") + "/.local/bin"

  function close() {
    popupOpen = false
  }

  function refreshStatus() {
    if (!statusProcess.running) statusProcess.running = true
  }

  onPopupOpenChanged: {
    if (popupOpen) refreshStatus()
  }

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  Process {
    id: statusProcess
    running: false
    command: [
      "bash", "-c",
      "m=$(cat \"${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-super/mode\" 2>/dev/null || echo desk); " +
      "w=$(hyprctl workspaces -j 2>/dev/null | jq -r '[.[] | select(.id == 9) | .windows] | add // 0' 2>/dev/null || echo 0); " +
      "chk(){ systemctl --user is-active --quiet \"$1\" 2>/dev/null; }; " +
      "fd=0; chk sunshine-desk.service && chk cloudflared-fastdesk.service && fd=1; " +
      "hw=0; chk homeworld-relay.service && chk homeworld-tunnel.service && hw=1; " +
      "vn=0; chk novnc-desk.service && chk cloudflared-desk.service && vn=1; " +
      "ag=0; chk octopus-cua-mcp-bridge.service && ag=1; " +
      "up=0; for s in sunshine-desk moonlight-web fastdesk-helper cloudflared-fastdesk novnc-desk cloudflared-desk homeworld-relay homeworld-tunnel proton-bridge-tailscale-imap proton-bridge-tailscale-smtp octopus-cua-mcp-bridge openrgb-server keyboard-rainbow; do chk \"$s.service\" && up=$((up+1)); done; " +
      "printf '%s|%s|%s|%s|%s|%s|%s|13\\n' \"$m\" \"$w\" \"$fd\" \"$hw\" \"$vn\" \"$ag\" \"$up\""
    ]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var p = String(text || "").trim().split("|")
        if (p.length >= 8) {
          root.remoteMode = (p[0] === "remote")
          var w = parseInt(p[1], 10)
          root.agentWindows = isNaN(w) || w < 0 ? 0 : w
          root.fastdeskUp = (p[2] === "1")
          root.homeworldUp = (p[3] === "1")
          root.vncUp = (p[4] === "1")
          root.agentsUp = (p[5] === "1")
          var up = parseInt(p[6], 10)
          var tot = parseInt(p[7], 10)
          if (!isNaN(up)) root.stackActive = up
          if (!isNaN(tot) && tot > 0) root.stackTotal = tot
        }
      }
    }
  }

  Timer {
    id: pollTimer
    interval: 5000
    repeat: true
    running: true
    triggeredOnStart: false
    onTriggered: root.refreshStatus()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    active: root.remoteMode || root.agentWindows > 0
    labelVisible: false
    hasVisualContent: true
    horizontalMargin: 9
    fixedWidth: superRow.implicitWidth + scaledHorizontalMargin * 2
    text: {
      if (root.agentWindows > 0) {
        var countText = Commons.I18n.formatNumber(root.agentWindows)
        return (root.remoteMode ? strings.t("label.remote.agents") : strings.t("label.desk.agents")).arg(countText)
      }
      return root.remoteMode ? strings.t("label.remote") : strings.t("label.desk")
    }
    tooltipText: {
      var countText = Commons.I18n.formatNumber(root.agentWindows)
      return (root.remoteMode ? strings.t("tooltip.remote") : strings.t("tooltip.desk")).arg(countText)
    }

    Row {
      id: superRow
      anchors.centerIn: parent
      spacing: 5
      scale: button.pressScale

      Image {
        id: shieldIcon
        anchors.verticalCenter: parent.verticalCenter
        source: Qt.resolvedUrl("shield.png")
        width: 20
        height: 15
        sourceSize.width: 96
        sourceSize.height: 72
        fillMode: Image.PreserveAspectFit
        smooth: true
        antialiasing: true
      }

      Text {
        id: superLabel
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        textFormat: Text.PlainText
        text: button.text
        color: "#ff3344"
        font.family: button.fontFamily
        font.pixelSize: button.fontSize + 1.5
        font.bold: true
        font.letterSpacing: 0.5
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
      }
    }

    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton) {
        root.popupOpen = false
        root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
      } else if (mouseButton === Qt.MiddleButton) {
        root.popupOpen = false
        root.bar.run(root.homeBin + "/omarchy-super-agent-peek")
      } else {
        root.popupOpen = !root.popupOpen
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(292))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)

      // Header: title + live stack health pill
      Item {
        width: parent.width
        height: headerTitle.implicitHeight

        Text {
          id: headerTitle
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: strings.t("card.title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: strings.t("card.stackCount")
            .arg(Commons.I18n.formatNumber(root.stackActive))
            .arg(Commons.I18n.formatNumber(root.stackTotal))
          color: root.stackActive >= root.stackTotal ? Commons.Color.accent : Commons.Color.urgent
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
      }

      PanelSeparator { width: parent.width }

      // Remote Mode toggle row
      Item {
        width: parent.width
        height: Math.max(modeCol.implicitHeight, modeSwitch.implicitHeight)

        Column {
          id: modeCol
          anchors.left: parent.left
          anchors.right: modeSwitch.left
          anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: strings.t("card.remoteMode")
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
          }

          Text {
            textFormat: Text.PlainText
            text: root.remoteMode ? strings.t("card.remoteHint") : strings.t("card.deskHint")
            color: Qt.darker(Commons.Color.popups.text, 1.45)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }

        ToggleSwitch {
          id: modeSwitch
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.remoteMode
          onToggled: {
            var nextRemote = !root.remoteMode
            root.remoteMode = nextRemote
            if (root.bar) {
              root.bar.run(nextRemote
                ? root.homeBin + "/omarchy-super-mode remote"
                : root.homeBin + "/omarchy-super-mode desk")
            }
          }
        }
      }

      PanelSeparator { width: parent.width }

      // Live Super Stack status
      PanelSectionHeader {
        text: strings.t("card.sectionStack")
        foreground: Commons.Color.popups.text
      }

      Column {
        width: parent.width
        spacing: Style.space(4)

        Repeater {
          model: [
            { label: strings.t("card.fastdesk"), up: root.fastdeskUp },
            { label: strings.t("card.homeworld"), up: root.homeworldUp },
            { label: strings.t("card.vnc"), up: root.vncUp },
            { label: strings.t("card.agents").arg(Commons.I18n.formatNumber(root.agentWindows)), up: root.agentsUp }
          ]

          delegate: Item {
            required property var modelData
            width: parent ? parent.width : 0
            height: Style.font.body + Style.space(4)

            Text {
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: "●  " + modelData.label
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Text {
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: modelData.up ? strings.t("card.ok") : strings.t("card.down")
              color: modelData.up ? Commons.Color.accent : Commons.Color.urgent
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }
          }
        }
      }

      PanelSeparator { width: parent.width }

      // Quick Actions
      PanelSectionHeader {
        text: strings.t("card.sectionActions")
        foreground: Commons.Color.popups.text
      }

      Column {
        width: parent.width
        spacing: Style.space(2)

        PopupMenuRow {
          text: strings.t("action.missionControl")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
          }
        }

        PopupMenuRow {
          text: strings.t("action.peekAgents")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run(root.homeBin + "/omarchy-super-agent-peek")
          }
        }

        PopupMenuRow {
          text: strings.t("action.macosVm")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/launch-apple-vm")
          }
        }

        PopupMenuRow {
          text: strings.t("action.swapMonitors")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("hyprctl dispatch swapactiveworkspaces DP-1 HDMI-A-1")
          }
        }

        PopupMenuRow {
          text: strings.t("action.doctor")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("xdg-terminal-exec bash -lc '" + root.homeBin + "/omarchy-super doctor; echo; read -n 1 -s -r -p \"Press any key to close...\"'")
          }
        }

        PopupMenuRow {
          text: strings.t("action.fullMenu")
          submenu: true
          onTriggered: {
            root.popupOpen = false
            if (root.bar && root.bar.shell && typeof root.bar.shell.toggle === "function") {
              root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "super" }))
            } else if (root.bar) {
              root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"super\"}'")
            }
          }
        }
      }
    }
  }
}
