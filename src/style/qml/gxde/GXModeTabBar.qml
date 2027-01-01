/*
 * Copyright (C) 2026 CharOfString <root@charofstring.cc>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Templates as T
import QtQuick.Controls.Gxde

T.Control {
  id: control

  // The texts of the tabs.
  property var model: []
  property int currentIndex: 0
  readonly property int count: model.length

  property int tabHeight: 28
  property int minimumTabWidth: 72
  property int maximumTabWidth: 120
  property int radius: 8

  property int slideDuration: 260
  property int hoverDuration: 150

  // The user chose a tab.  currentIndex has changed already.
  signal activated(int index)

  function choose(index) {
    if (index < 0 || index >= count || index === currentIndex)
      return
    currentIndex = index
    activated(index)
  }

  implicitWidth: priv.naturalWidth + leftPadding + rightPadding
  implicitHeight: tabHeight + topPadding + bottomPadding

  focusPolicy: Qt.TabFocus
  font.pixelSize: 12
  font.weight: Font.Medium

  // Faded as one picture, or the covered texts would show through.
  opacity: enabled ? 1 : 0.4
  layer.enabled: !enabled

  Accessible.role: Accessible.PageTabList

  Keys.onLeftPressed: choose(currentIndex + (mirrored ? 1 : -1))
  Keys.onRightPressed: choose(currentIndex + (mirrored ? -1 : 1))

  onCurrentIndexChanged: priv.moveTo(currentIndex)
  Component.onCompleted: {
    priv.ready = true
    priv.moveTo(currentIndex)
  }

  // One tab for each notch of the wheel, as QTabBar does.  Touchpads send
  // small parts of a notch, which are added up.
  WheelHandler {
    property real turned: 0

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onActiveChanged: turned = 0
    onWheel: event => {
      const delta = event.angleDelta.y || event.angleDelta.x
      if (turned * delta < 0)
        turned = 0
      turned += delta
      const steps = Math.trunc(turned / 120)
      if (steps === 0)
        return
      turned -= steps * 120
      control.choose(Math.max(0, Math.min(control.count - 1, control.currentIndex - steps)))
    }
  }

  QtObject {
    id: priv

    // How much later the back edge starts, as a part of the slide.
    readonly property real trailDelay: 0.18

    // The width of all tabs with enough room.
    readonly property real naturalWidth: {
      let sum = 0
      for (let i = 0; i < tabs.count; ++i)
        sum += tabs.itemAt(i)?.implicitWidth ?? 0
      return sum
    }
    readonly property real shrink: naturalWidth > 0
                                   ? Math.min(1, control.availableWidth / naturalWidth) : 1

    property bool ready: false
    property int shownIndex: -1
    property Item target: null

    property real progress: 1
    property real fromLeft: 0
    property real fromRight: 0

    readonly property real toLeft: target ? target.x : 0
    readonly property real toRight: target ? target.x + target.width : 0
    readonly property bool rightwards: toLeft + toRight >= fromLeft + fromRight
    readonly property real lead: easeOut(progress)
    readonly property real trail: easeOut(Math.max(0, (progress - trailDelay) / (1 - trailDelay)))
    readonly property real left: mix(fromLeft, toLeft, rightwards ? trail : lead)
    readonly property real right: mix(fromRight, toRight, rightwards ? lead : trail)

    // Linear progress eased here, as both edges need their own.
    function easeOut(t) {
      return 1 - Math.pow(1 - t, 3)
    }

    function mix(a, b, t) {
      return a + (b - a) * t
    }

    function moveTo(index) {
      if (!ready || index === shownIndex)
        return
      // Starts from where the highlight is seen, also in the middle of a
      // slide.
      const oldLeft = left
      const oldRight = right
      const animate = target !== null && control.visible
      slide.stop()
      shownIndex = index
      target = index >= 0 && index < tabs.count ? tabs.itemAt(index) : null
      fromLeft = oldLeft
      fromRight = oldRight
      if (animate && target) {
        progress = 0
        slide.start()
      } else {
        progress = 1
      }
    }
  }

  NumberAnimation {
    id: slide

    target: priv
    property: "progress"
    from: 0
    to: 1
    duration: control.slideDuration
  }

  contentItem: Item {
    implicitWidth: priv.naturalWidth
    implicitHeight: control.tabHeight

    Rectangle {
      anchors.fill: row
      radius: control.radius
      color: GxdePalette.modeTabTrack
      border.width: control.visualFocus ? 1 : 0
      border.color: GxdePalette.buttonFocusBorder
      visible: control.count > 0
    }

    Row {
      id: row

      anchors.verticalCenter: parent.verticalCenter
      layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

      Repeater {
        id: tabs

        // By number, so that changed texts keep their tabs.
        model: control.count

        onItemAdded: (index, item) => {
          if (index === priv.shownIndex)
            priv.target = item
        }
        onItemRemoved: (index, item) => {
          if (item === priv.target)
            priv.target = null
        }

        delegate: Item {
          id: tab

          required property int index
          readonly property string text: control.model[index] ?? ""

          implicitWidth: Math.max(control.minimumTabWidth,
                                  Math.min(control.maximumTabWidth,
                                           Math.ceil(label.implicitWidth) + 16))
          // All shrink alike when there is not enough room.
          width: implicitWidth * priv.shrink
          height: control.tabHeight

          Accessible.role: Accessible.PageTab
          Accessible.name: text
          Accessible.selectable: true
          Accessible.selected: index === control.currentIndex
          Accessible.onPressAction: control.choose(index)

          Rectangle {
            anchors.fill: parent
            radius: control.radius
            color: GxdePalette.modeTabHover
            visible: tab.index !== priv.shownIndex
            opacity: mouseArea.containsMouse ? 1 : 0

            Behavior on opacity {
              NumberAnimation {
                duration: control.hoverDuration
                easing.type: Easing.OutCubic
              }
            }
          }

          Text {
            id: label

            anchors.fill: parent
            text: tab.text
            textFormat: Text.PlainText
            font: control.font
            color: GxdePalette.modeTabText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          MouseArea {
            id: mouseArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: control.choose(tab.index)
          }
        }
      }
    }

    // Covers the texts below it, and draws them again in white.
    Rectangle {
      id: highlight

      x: row.x + priv.left
      y: row.y
      width: priv.right - priv.left
      height: row.height
      radius: control.radius
      color: GxdePalette.highlight
      visible: priv.target !== null

      Item {
        anchors.fill: parent
        clip: true

        Repeater {
          model: control.count

          delegate: Text {
            required property int index
            readonly property Item tab: tabs.count > index ? tabs.itemAt(index) : null

            x: (tab ? tab.x : 0) - priv.left
            width: tab ? tab.width : 0
            height: highlight.height
            text: control.model[index] ?? ""
            textFormat: Text.PlainText
            font: control.font
            color: GxdePalette.highlightedText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
          }
        }
      }
    }
  }
}
