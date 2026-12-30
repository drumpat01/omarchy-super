import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "patrick.super-menu"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    horizontalMargin: 5
    fixedWidth: Math.max(Style.bar.iconSlot, omarchyGlyph.implicitWidth + scaledHorizontalMargin * 2)
    text: "\ue900"
    tooltipText: "Omarchy Menu (Right-click: Terminal)"

    Text {
      id: omarchyGlyph
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: "\ue900"
      font.family: "omarchy"
      font.pixelSize: 15
      color: button.foreground
      renderType: Text.NativeRendering
      scale: button.pressScale
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
    }

    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton) {
        root.bar.run("xdg-terminal-exec")
      } else if (!root.bar.shell || typeof root.bar.shell.toggle !== "function" || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" }))) {
        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
      }
    }
  }
}
