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
import QtQuick.Templates as T
import QtQuick.Controls.Gxde

// The joined buttons of a "buttongroup" option of the settings dialog, one
// of them checked, after DTK's ButtonGroup.
Row {
  id: control

  property var model: []
  property int currentIndex: -1

  readonly property bool dark: GxdeTheme.isDark

  signal activated(int index)

  // Neighbours share their border.
  spacing: -1

  Repeater {
    model: control.model

    delegate: T.AbstractButton {
      id: button

      required property var modelData
      required property int index

      readonly property bool first: index === 0
      readonly property bool last: index === control.model.length - 1

      z: checked ? 1 : 0
      implicitWidth: 36
      implicitHeight: 22
      checked: index === control.currentIndex
      focusPolicy: Qt.NoFocus
      text: modelData
      onClicked: control.activated(index)

      background: Rectangle {
        topLeftRadius: button.first ? 8 : 0
        bottomLeftRadius: button.first ? 8 : 0
        topRightRadius: button.last ? 8 : 0
        bottomRightRadius: button.last ? 8 : 0
        color: button.checked ? (control.dark ? Qt.rgba(0, 150 / 255, 1, 0.75) : "#2ca7f8")
             : button.pressed ? GxdePalette.itemHover
             : "transparent"
        border.width: 1
        border.color: button.checked
                      ? (control.dark ? Qt.rgba(0, 150 / 255, 1, 0.5) : Qt.rgba(0, 90 / 255, 224 / 255, 0.22))
                      : control.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
      }

      contentItem: Text {
        text: button.text
        font: button.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: button.checked ? "#ffffff" : GxdePalette.text
      }
    }
  }
}
