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
  property string machineRole: "source"
  property string remoteHost: ""
  property bool remoteMode: false
  property int agentWindows: 0

  // Source (desktop) stack state
  property bool fastdeskUp: true
  property bool homeworldUp: true
  property bool vncUp: true
  property bool agentsUp: true
  property int stackActive: 13
  property int stackTotal: 13

  // Client (laptop) state
  property bool tailscaleUp: true
  property bool remoteHostOnline: false
  property bool remoteWatchUp: true
  property bool watchdogUp: true
  property bool hasDeskConnect: false
  property bool hasMoonlight: false
  property bool hasAgentPeek: true
  property int clientActive: 3
  property int clientTotal: 3

  readonly property bool isSource: root.machineRole === "source"
  readonly property int displayActive: root.isSource ? root.stackActive : root.clientActive
  readonly property int displayTotal: root.isSource ? root.stackTotal : root.clientTotal
  readonly property string safeRemoteHost: String(root.remoteHost || "").replace(/[^A-Za-z0-9._-]/g, "").slice(0, 64)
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
      "conf=\"$HOME/.config/omarchy-super/machine.conf\"; " +
      "role=client; rhost=''; " +
      "if [[ -f \"$conf\" ]]; then " +
      "  r=$(sed -n 's/^role=//p' \"$conf\" | head -n1 | tr -d '[:space:]'); " +
      "  [[ \"$r\" == 'source' || \"$r\" == 'client' ]] && role=\"$r\"; " +
      "  rhost=$(sed -n 's/^remote_host=//p' \"$conf\" | head -n1 | tr -cd 'A-Za-z0-9._-' | cut -c1-64); " +
      "fi; " +
      "m=$(cat \"${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-super/mode\" 2>/dev/null || echo desk); " +
      "w=$(hyprctl workspaces -j 2>/dev/null | jq -r '[.[] | select(.id == 9) | .windows] | add // 0' 2>/dev/null || echo 0); " +
      "chk(){ systemctl --user is-active --quiet \"$1\" 2>/dev/null; }; " +
      "fd=0; hw=0; vn=0; ag=0; up=0; tot=13; ts=0; rw=0; wd=0; ron=0; dc=0; ml=0; ap=0; " +
      "[[ -x \"$HOME/.local/bin/omarchy-super-agent-peek\" ]] && ap=1; " +
      "if [[ \"$role\" == 'source' ]]; then " +
      "  chk sunshine-desk.service && chk cloudflared-fastdesk.service && fd=1; " +
      "  chk homeworld-relay.service && chk homeworld-tunnel.service && hw=1; " +
      "  chk novnc-desk.service && chk cloudflared-desk.service && vn=1; " +
      "  chk octopus-cua-mcp-bridge.service && ag=1; " +
      "  for s in sunshine-desk moonlight-web fastdesk-helper cloudflared-fastdesk novnc-desk cloudflared-desk homeworld-relay homeworld-tunnel proton-bridge-tailscale-imap proton-bridge-tailscale-smtp octopus-cua-mcp-bridge openrgb-server keyboard-rainbow; do chk \"$s.service\" && up=$((up+1)); done; " +
      "else " +
      "  tot=3; " +
      "  systemctl is-active --quiet tailscaled.service 2>/dev/null && ts=1 && up=$((up+1)); " +
      "  chk omarchy-super-remote-watch.service && rw=1 && up=$((up+1)); " +
      "  chk omarchy-super-watchdog.timer && wd=1 && up=$((up+1)); " +
      "  if [[ -n \"$rhost\" && \"$ts\" == '1' ]] && command -v tailscale >/dev/null 2>&1; then " +
      "    if [[ $(tailscale status --json 2>/dev/null | jq -r --arg h \"$rhost\" '[.Peer[]? | select(((.HostName // \"\") | ascii_downcase) == ($h | ascii_downcase) or (((.DNSName // \"\") | split(\".\")[0] | ascii_downcase) == ($h | ascii_downcase))) | .Online] | any' 2>/dev/null) == 'true' ]]; then ron=1; fi; " +
      "  fi; " +
      "  [[ -x \"$HOME/.local/bin/desk-connect\" ]] && dc=1; " +
      "  (command -v moonlight-qt >/dev/null 2>&1 || command -v moonlight >/dev/null 2>&1) && ml=1; " +
      "fi; " +
      "printf '%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\\n' \"$role\" \"$m\" \"$w\" \"$fd\" \"$hw\" \"$vn\" \"$ag\" \"$up\" \"$tot\" \"$ts\" \"$rw\" \"$wd\" \"$rhost\" \"$ron\" \"$dc\" \"$ml\" \"$ap\""
    ]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var p = String(text || "").trim().split("|")
        if (p.length >= 17) {
          root.machineRole = (p[0] === "source") ? "source" : "client"
          root.remoteMode = (p[1] === "remote")
          var w = parseInt(p[2], 10)
          root.agentWindows = isNaN(w) || w < 0 ? 0 : w
          root.fastdeskUp = (p[3] === "1")
          root.homeworldUp = (p[4] === "1")
          root.vncUp = (p[5] === "1")
          root.agentsUp = (p[6] === "1")
          var up = parseInt(p[7], 10)
          var tot = parseInt(p[8], 10)
          if (root.machineRole === "source") {
            if (!isNaN(up)) root.stackActive = up
            if (!isNaN(tot) && tot > 0) root.stackTotal = tot
          } else {
            if (!isNaN(up)) root.clientActive = up
            if (!isNaN(tot) && tot > 0) root.clientTotal = tot
          }
          root.tailscaleUp = (p[9] === "1")
          root.remoteWatchUp = (p[10] === "1")
          root.watchdogUp = (p[11] === "1")
          root.remoteHost = String(p[12] || "").replace(/[^A-Za-z0-9._-]/g, "").slice(0, 64)
          root.remoteHostOnline = (p[13] === "1")
          root.hasDeskConnect = (p[14] === "1")
          root.hasMoonlight = (p[15] === "1")
          root.hasAgentPeek = (p[16] === "1")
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
      if (root.isSource) {
        return (root.remoteMode ? strings.t("tooltip.remote") : strings.t("tooltip.desk")).arg(countText)
      }
      return (root.remoteMode ? strings.t("tooltip.client.remote") : strings.t("tooltip.client.desk")).arg(countText)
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
        if (root.isSource) {
          root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
        } else if (root.hasDeskConnect) {
          root.bar.run(root.homeBin + "/desk-connect")
        } else if (root.hasMoonlight) {
          root.bar.run("bash -lc 'command -v moonlight-qt >/dev/null 2>&1 && exec moonlight-qt || exec moonlight'")
        } else {
          root.bar.run("xdg-terminal-exec bash -lc '" + root.homeBin + "/omarchy-super doctor; echo; read -n 1 -s -r -p \"Press any key to close...\"'")
        }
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

      // Header: title + live role-aware health pill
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
          text: (root.isSource ? strings.t("card.stackCount") : strings.t("card.clientCount"))
            .arg(Commons.I18n.formatNumber(root.displayActive))
            .arg(Commons.I18n.formatNumber(root.displayTotal))
          color: root.displayActive >= root.displayTotal ? Commons.Color.accent : Commons.Color.urgent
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

      // Live status (role-aware)
      PanelSectionHeader {
        text: root.isSource ? strings.t("card.sectionStack") : strings.t("card.sectionClient")
        foreground: Commons.Color.popups.text
      }

      Column {
        width: parent.width
        spacing: Style.space(4)

        Repeater {
          model: {
            if (root.isSource) {
              return [
                { label: strings.t("card.fastdesk"), up: root.fastdeskUp, okText: strings.t("card.ok"), downText: strings.t("card.down") },
                { label: strings.t("card.homeworld"), up: root.homeworldUp, okText: strings.t("card.ok"), downText: strings.t("card.down") },
                { label: strings.t("card.vnc"), up: root.vncUp, okText: strings.t("card.ok"), downText: strings.t("card.down") },
                { label: strings.t("card.agents").arg(Commons.I18n.formatNumber(root.agentWindows)), up: root.agentsUp, okText: strings.t("card.ok"), downText: strings.t("card.down") }
              ]
            }
            var items = [
              { label: strings.t("card.tailscale"), up: root.tailscaleUp, okText: strings.t("card.ok"), downText: strings.t("card.down") }
            ]
            if (root.safeRemoteHost.length > 0) {
              items.push({
                label: strings.t("card.remoteHost").arg(root.safeRemoteHost),
                up: root.remoteHostOnline,
                okText: strings.t("card.online"),
                downText: strings.t("card.offline")
              })
            }
            items.push(
              { label: strings.t("card.remoteWatch"), up: root.remoteWatchUp, okText: strings.t("card.ok"), downText: strings.t("card.down") },
              { label: strings.t("card.watchdog"), up: root.watchdogUp, okText: strings.t("card.ok"), downText: strings.t("card.down") }
            )
            return items
          }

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
              text: modelData.up ? modelData.okText : modelData.downText
              color: modelData.up ? Commons.Color.accent : Commons.Color.urgent
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }
          }
        }
      }

      PanelSeparator { width: parent.width }

      // Quick Actions (role-aware)
      PanelSectionHeader {
        text: strings.t("card.sectionActions")
        foreground: Commons.Color.popups.text
      }

      Column {
        width: parent.width
        spacing: Style.space(2)

        // Source-only actions
        PopupMenuRow {
          visible: root.isSource
          text: strings.t("action.missionControl")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
          }
        }

        // Client-only connect action
        PopupMenuRow {
          visible: !root.isSource && (root.hasDeskConnect || root.hasMoonlight)
          text: root.hasDeskConnect
            ? (root.safeRemoteHost.length > 0
                ? strings.t("action.connectHost").arg(root.safeRemoteHost)
                : strings.t("action.connectDesktop"))
            : strings.t("action.openMoonlight")
          onTriggered: {
            root.popupOpen = false
            if (!root.bar) return
            if (root.hasDeskConnect) {
              root.bar.run(root.homeBin + "/desk-connect")
            } else {
              root.bar.run("bash -lc 'command -v moonlight-qt >/dev/null 2>&1 && exec moonlight-qt || exec moonlight'")
            }
          }
        }

        PopupMenuRow {
          visible: root.isSource || root.hasAgentPeek
          text: strings.t("action.peekAgents")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run(root.homeBin + "/omarchy-super-agent-peek")
          }
        }

        PopupMenuRow {
          visible: root.isSource
          text: strings.t("action.macosVm")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/launch-apple-vm")
          }
        }

        PopupMenuRow {
          visible: root.isSource
          text: strings.t("action.swapMonitors")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("hyprctl dispatch swapactiveworkspaces DP-1 HDMI-A-1")
          }
        }

        PopupMenuRow {
          visible: !root.isSource
          text: strings.t("action.updateSuper")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("omarchy-launch-floating-terminal-with-presentation " + root.homeBin + "/omarchy-super update")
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
