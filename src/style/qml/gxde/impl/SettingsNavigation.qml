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

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Gxde

// The group list on the left of the settings dialog, after DTK's
// Navigation: groups, their subgroups indented under them, and a gap
// between groups.  Each entry of the model is {level, key, text}, with level
// 1 for a group, 2 for a subgroup and 0 for a gap.
ListView {
  id: control

  property string currentKey
  property font font: Qt.application.font
  // Groups are in 16 pixels, demibold.
  readonly property font groupFont: Qt.font({
    family: font.family,
    pixelSize: 16,
    weight: Font.DemiBold
  })

  readonly property bool dark: GxdeTheme.isDark

  signal groupClicked(string key)

  // Selects the group or subgroup before or after the current one.
  function step(delta) {
    const keys = model.filter(entry => entry.level > 0).map(entry => entry.key)
    const index = keys.indexOf(currentKey) + delta
    if (index >= 0 && index < keys.length)
      groupClicked(keys[index])
  }

  // Keeps the current entry in view, as QListView does.
  onCurrentKeyChanged: Qt.callLater(() => {
    const index = model.findIndex(entry => entry.level > 0 && entry.key === currentKey)
    if (index >= 0)
      positionViewAtIndex(index, ListView.Contain)
  })

  clip: true
  // Dragged with the mouse or a finger too, and bounces back at the ends.
  boundsBehavior: Flickable.DragAndOvershootBounds
  onMovementStarted: scroll.stop()
  keyNavigationEnabled: false
  activeFocusOnTab: true

  WheelScroller {
    id: scroll

    view: control
  }

  Keys.onUpPressed: step(-1)
  Keys.onDownPressed: step(1)

  currentIndex: model.findIndex(entry => entry.level > 0 && entry.key === currentKey)
  // One highlight for the list, which slides from entry to entry.
  highlightFollowsCurrentItem: false
  highlight: Rectangle {
    readonly property Item target: control.currentItem

    y: target ? target.y : 0
    width: control.width
    height: target ? target.height : 0
    visible: target !== null
    // DTK keeps the light colors in the dark theme.
    color: control.dark ? Qt.rgba(44 / 255, 167 / 255, 248 / 255, 0.15) : "#d5edfe"

    Behavior on y {
      NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic
      }
    }

    Rectangle {
      anchors.right: parent.right
      width: 3
      height: parent.height
      color: "#2ca7f8"
    }
  }

  delegate: Item {
    id: entry

    required property var modelData

    readonly property int level: modelData.level
    readonly property bool selected: level > 0 && modelData.key === control.currentKey

    width: ListView.view.width
    height: level === 0 ? 20 : 30

    Text {
      x: entry.level === 1 ? 30 : 45
      width: entry.level === 1 ? 150 : 135
      anchors.verticalCenter: parent.verticalCenter
      visible: entry.level > 0
      text: entry.modelData.text
      elide: Text.ElideMiddle
      font: entry.level === 1 ? control.groupFont : control.font
      color: entry.selected ? "#2ca7f8"
           : control.dark ? (entry.level === 1 ? "#ffffff" : "#c0c0c0")
           : entry.level === 1 ? "#00162c" : "#303030"

      Behavior on color {
        ColorAnimation {
          duration: 150
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      enabled: entry.level > 0
      onClicked: {
        control.forceActiveFocus(Qt.MouseFocusReason)
        control.groupClicked(entry.modelData.key)
      }
    }
  }
}
