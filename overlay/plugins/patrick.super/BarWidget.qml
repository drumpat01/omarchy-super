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

  // Installed capability & live service state
  property bool hasFastdesk: true
  property bool fastdeskUp: true
  property bool hasHomeworld: true
  property bool homeworldUp: true
  property bool hasVnc: true
  property bool vncUp: true
  property bool hasAgentsBridge: true
  property bool agentsUp: true
  property bool hasAgentWs9: true
  property bool hasTailscale: true
  property bool tailscaleUp: true
  property bool remoteHostOnline: false
  property bool hasRemoteWatch: true
  property bool remoteWatchUp: true
  property bool hasWatchdog: true
  property bool watchdogUp: true

  property int stackActive: 13
  property int stackTotal: 13

  // Installed action capabilities
  property bool hasMissionControl: true
  property bool hasMacosVm: true
  property bool hasDeskConnect: false
  property bool hasMoonlight: false
  property bool hasAgentPeek: true
  property bool hasModeScript: true
  property int monitorCount: 2

  readonly property bool isSource: root.machineRole === "source"
  readonly property bool hasHostStack: root.hasFastdesk || root.hasHomeworld || root.hasVnc
  readonly property string safeRemoteHost: String(root.remoteHost || "").replace(/[^A-Za-z0-9._-]/g, "").slice(0, 64)
  readonly property string homeBin: (Quickshell.env("HOME") || "") + "/.local/bin"

  readonly property var statusRows: {
    var items = []
    if (root.hasFastdesk) {
      items.push({ label: strings.t("card.fastdesk"), up: root.fastdeskUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
    }
    if (root.hasHomeworld) {
      items.push({ label: strings.t("card.homeworld"), up: root.homeworldUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
    }
    if (root.hasVnc) {
      items.push({ label: strings.t("card.vnc"), up: root.vncUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
    }
    if (root.hasAgentsBridge) {
      items.push({ label: strings.t("card.agents").arg(Commons.I18n.formatNumber(root.agentWindows)), up: root.agentsUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
    } else if (root.hasAgentWs9) {
      items.push({ label: strings.t("card.agentWs9").arg(Commons.I18n.formatNumber(root.agentWindows)), up: true, okText: strings.t("card.ws9Ready"), downText: strings.t("card.down") })
    }
    if (root.hasTailscale && (!root.hasHostStack || root.safeRemoteHost.length > 0)) {
      items.push({ label: strings.t("card.tailscale"), up: root.tailscaleUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
    }
    if (root.safeRemoteHost.length > 0 && root.hasTailscale) {
      items.push({ label: strings.t("card.remoteHost").arg(root.safeRemoteHost), up: root.remoteHostOnline, okText: strings.t("card.online"), downText: strings.t("card.offline") })
    }
    if (!root.hasHostStack) {
      if (root.hasRemoteWatch) {
        items.push({ label: strings.t("card.remoteWatch"), up: root.remoteWatchUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
      }
      if (root.hasWatchdog) {
        items.push({ label: strings.t("card.watchdog"), up: root.watchdogUp, okText: strings.t("card.ok"), downText: strings.t("card.down") })
      }
    }
    return items
  }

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
      "mon=$(hyprctl monitors -j 2>/dev/null | jq -r 'length' 2>/dev/null || echo 1); " +
      "hasu(){ systemctl --user list-unit-files \"$1\" --no-legend 2>/dev/null | grep -q \"$1\"; }; " +
      "chku(){ systemctl --user is-active --quiet \"$1\" 2>/dev/null; }; " +
      "hfd=0; fd=0; if hasu sunshine-desk.service; then hfd=1; if chku sunshine-desk.service && (! hasu cloudflared-fastdesk.service || chku cloudflared-fastdesk.service); then fd=1; fi; fi; " +
      "hhw=0; hw=0; if hasu homeworld-relay.service; then hhw=1; if chku homeworld-relay.service && (! hasu homeworld-tunnel.service || chku homeworld-tunnel.service); then hw=1; fi; fi; " +
      "hvn=0; vn=0; if hasu novnc-desk.service; then hvn=1; if chku novnc-desk.service && (! hasu cloudflared-desk.service || chku cloudflared-desk.service); then vn=1; fi; fi; " +
      "hag=0; ag=0; if hasu octopus-cua-mcp-bridge.service; then hag=1; chku octopus-cua-mcp-bridge.service && ag=1; fi; " +
      "hws9=0; grep -q 'workspace = \"9\"' \"$HOME/.config/hypr/hyprland.lua\" 2>/dev/null && hws9=1; " +
      "hts=0; ts=0; if command -v tailscale >/dev/null 2>&1 || systemctl list-unit-files tailscaled.service --no-legend 2>/dev/null | grep -q tailscaled.service; then hts=1; systemctl is-active --quiet tailscaled.service 2>/dev/null && ts=1; fi; " +
      "ron=0; if [[ -n \"$rhost\" && \"$ts\" == '1' ]] && command -v tailscale >/dev/null 2>&1; then " +
      "  [[ $(tailscale status --json 2>/dev/null | jq -r --arg h \"$rhost\" '[.Peer[]? | select(((.HostName // \"\") | ascii_downcase) == ($h | ascii_downcase) or (((.DNSName // \"\") | split(\".\")[0] | ascii_downcase) == ($h | ascii_downcase))) | .Online] | any' 2>/dev/null) == 'true' ]] && ron=1; " +
      "fi; " +
      "hrw=0; rw=0; if hasu omarchy-super-remote-watch.service; then hrw=1; chku omarchy-super-remote-watch.service && rw=1; fi; " +
      "hwd=0; wd=0; if hasu omarchy-super-watchdog.timer; then hwd=1; chku omarchy-super-watchdog.timer && wd=1; fi; " +
      "up=0; tot=0; " +
      "for s in sunshine-desk moonlight-web fastdesk-helper cloudflared-fastdesk novnc-desk cloudflared-desk homeworld-relay homeworld-tunnel proton-bridge-tailscale-imap proton-bridge-tailscale-smtp octopus-cua-mcp-bridge openrgb-server keyboard-rainbow; do " +
      "  if hasu \"$s.service\"; then tot=$((tot+1)); chku \"$s.service\" && up=$((up+1)); fi; " +
      "done; " +
      "if (( tot == 0 )); then " +
      "  (( hts )) && { tot=$((tot+1)); (( ts )) && up=$((up+1)); }; " +
      "  (( hrw )) && { tot=$((tot+1)); (( rw )) && up=$((up+1)); }; " +
      "  (( hwd )) && { tot=$((tot+1)); (( wd )) && up=$((up+1)); }; " +
      "fi; " +
      "hmc=0; ([[ -x \"$HOME/.local/bin/missioncontrol\" ]] || command -v missioncontrol >/dev/null 2>&1) && hmc=1; " +
      "hmac=0; [[ -x \"$HOME/.local/bin/launch-apple-vm\" ]] && hmac=1; " +
      "hdc=0; [[ -x \"$HOME/.local/bin/desk-connect\" ]] && hdc=1; " +
      "hml=0; (command -v moonlight-qt >/dev/null 2>&1 || command -v moonlight >/dev/null 2>&1) && hml=1; " +
      "hap=0; [[ -x \"$HOME/.local/bin/omarchy-super-agent-peek\" ]] && hap=1; " +
      "hmd=0; [[ -x \"$HOME/.local/bin/omarchy-super-mode\" ]] && hmd=1; " +
      "printf '%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\\n' " +
      "  \"$role\" \"$m\" \"$w\" \"$hfd\" \"$fd\" \"$hhw\" \"$hw\" \"$hvn\" \"$vn\" \"$hag\" \"$ag\" \"$hws9\" \"$hts\" \"$ts\" \"$rhost\" \"$ron\" \"$hrw\" \"$rw\" \"$hwd\" \"$wd\" \"$up\" \"$tot\" \"$hmc\" \"$hmac\" \"$hdc\" \"$hml\" \"$hap|$hmd|$mon\""
    ]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var p = String(text || "").trim().split("|")
        if (p.length >= 29) {
          root.machineRole = (p[0] === "source") ? "source" : "client"
          root.remoteMode = (p[1] === "remote")
          var w = parseInt(p[2], 10)
          root.agentWindows = isNaN(w) || w < 0 ? 0 : w
          root.hasFastdesk = (p[3] === "1")
          root.fastdeskUp = (p[4] === "1")
          root.hasHomeworld = (p[5] === "1")
          root.homeworldUp = (p[6] === "1")
          root.hasVnc = (p[7] === "1")
          root.vncUp = (p[8] === "1")
          root.hasAgentsBridge = (p[9] === "1")
          root.agentsUp = (p[10] === "1")
          root.hasAgentWs9 = (p[11] === "1")
          root.hasTailscale = (p[12] === "1")
          root.tailscaleUp = (p[13] === "1")
          root.remoteHost = String(p[14] || "").replace(/[^A-Za-z0-9._-]/g, "").slice(0, 64)
          root.remoteHostOnline = (p[15] === "1")
          root.hasRemoteWatch = (p[16] === "1")
          root.remoteWatchUp = (p[17] === "1")
          root.hasWatchdog = (p[18] === "1")
          root.watchdogUp = (p[19] === "1")
          var up = parseInt(p[20], 10)
          var tot = parseInt(p[21], 10)
          if (!isNaN(up)) root.stackActive = up
          if (!isNaN(tot) && tot >= 0) root.stackTotal = tot
          root.hasMissionControl = (p[22] === "1")
          root.hasMacosVm = (p[23] === "1")
          root.hasDeskConnect = (p[24] === "1")
          root.hasMoonlight = (p[25] === "1")
          root.hasAgentPeek = (p[26] === "1")
          root.hasModeScript = (p[27] === "1")
          var mon = parseInt(p[28], 10)
          root.monitorCount = isNaN(mon) || mon < 1 ? 1 : mon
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
      if (root.hasMissionControl) {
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
        if (root.hasMissionControl) {
          root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
        } else if (root.hasDeskConnect) {
          root.bar.run(root.homeBin + "/desk-connect")
        } else if (root.hasMoonlight && !root.hasFastdesk) {
          root.bar.run("bash -lc 'command -v moonlight-qt >/dev/null 2>&1 && exec moonlight-qt || exec moonlight'")
        } else {
          root.bar.run("xdg-terminal-exec bash -lc '" + root.homeBin + "/omarchy-super doctor; echo; read -n 1 -s -r -p \"Press any key to close...\"'")
        }
      } else if (mouseButton === Qt.MiddleButton) {
        root.popupOpen = false
        if (root.hasAgentPeek) {
          root.bar.run(root.homeBin + "/omarchy-super-agent-peek")
        }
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

      // Header: title + live capability-aware health pill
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
          text: {
            if (root.stackTotal <= 0) return strings.t("card.ready")
            return (root.hasHostStack ? strings.t("card.stackCount") : strings.t("card.clientCount"))
              .arg(Commons.I18n.formatNumber(root.stackActive))
              .arg(Commons.I18n.formatNumber(root.stackTotal))
          }
          color: (root.stackTotal <= 0 || root.stackActive >= root.stackTotal) ? Commons.Color.accent : Commons.Color.urgent
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
      }

      PanelSeparator {
        visible: root.hasModeScript
        width: parent.width
      }

      // Remote Mode toggle row
      Item {
        visible: root.hasModeScript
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

      PanelSeparator {
        visible: root.statusRows.length > 0
        width: parent.width
      }

      // Live capability-aware status (only installed services)
      PanelSectionHeader {
        visible: root.statusRows.length > 0
        text: root.hasHostStack ? strings.t("card.sectionStack") : strings.t("card.sectionStatus")
        foreground: Commons.Color.popups.text
      }

      Column {
        visible: root.statusRows.length > 0
        width: parent.width
        spacing: Style.space(4)

        Repeater {
          model: root.statusRows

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

      // Quick Actions (strictly capability-aware)
      PanelSectionHeader {
        text: strings.t("card.sectionActions")
        foreground: Commons.Color.popups.text
      }

      Column {
        width: parent.width
        spacing: Style.space(2)

        PopupMenuRow {
          visible: root.hasMissionControl
          text: strings.t("action.missionControl")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/missioncontrol")
          }
        }

        PopupMenuRow {
          visible: root.hasDeskConnect || (root.hasMoonlight && !root.hasFastdesk)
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
          visible: root.hasAgentPeek && (root.hasAgentWs9 || root.hasAgentsBridge || root.agentWindows > 0)
          text: strings.t("action.peekAgents")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run(root.homeBin + "/omarchy-super-agent-peek")
          }
        }

        PopupMenuRow {
          visible: root.hasMacosVm
          text: strings.t("action.macosVm")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run("uwsm-app -- " + root.homeBin + "/launch-apple-vm")
          }
        }

        PopupMenuRow {
          visible: root.monitorCount >= 2
          text: strings.t("action.swapMonitors")
          onTriggered: {
            root.popupOpen = false
            if (root.bar) root.bar.run(root.homeBin + "/omarchy-super-swap-monitors")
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
          text: strings.t("action.features")
          submenu: true
          onTriggered: {
            root.popupOpen = false
            if (root.bar && root.bar.shell && typeof root.bar.shell.toggle === "function") {
              root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "super.features" }))
            } else if (root.bar) {
              root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"super.features\"}'")
            }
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
