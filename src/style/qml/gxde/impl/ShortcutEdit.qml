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

// The shortcut editor of the settings dialog, after DTK's ShortcutEdit: the
// keys of the shortcut as chips in a frame.  A key pressed with modifiers
// replaces the shortcut, and Backspace or a double click clears it.  Tab
// and Escape are left to the window.
FocusScope {
  id: control

  // The shortcut as text, such as "Ctrl+Shift+N".
  property string sequence

  readonly property bool dark: GxdeTheme.isDark
  // The keys of the shortcut, where "Ctrl++" is "Ctrl" and "+".
  readonly property var keys: sequence ? sequence.replace(/\+\+/g, "+\u0001+")
                                                 .split("+")
                                                 .filter(key => key)
                                                 .map(key => key === "\u0001" ? "+" : key)
                                       : []

  // A key and its modifiers were pressed, or the shortcut was cleared with a
  // key of 0.
  signal edited(int key, int modifiers)

  implicitWidth: 238
  implicitHeight: 26
  activeFocusOnTab: false

  Keys.onPressed: event => {
    // Escape alone closes the dialog.
    if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab
        || (event.key === Qt.Key_Escape && event.modifiers === Qt.NoModifier))
      return
    event.accepted = true
    if (event.key === Qt.Key_Backspace) {
      control.edited(0, Qt.NoModifier)
      return
    }
    if (!GXKeySequence.isModifier(event.key))
      control.edited(event.key, event.modifiers)
  }

  // DTK draws no background, only the frame.
  Rectangle {
    anchors.fill: parent
    radius: 3
    color: "transparent"
    border.width: 1
    border.color: control.activeFocus ? "#2ca7f8"
                : control.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.08)
  }

  Text {
    x: 6
    anchors.verticalCenter: parent.verticalCenter
    visible: control.keys.length === 0
    text: qsTranslate("ShortcutEdit", "Please enter a new shortcut")
    font.pixelSize: 11
    color: control.dark ? Qt.rgba(1, 1, 1, 0.4) : Qt.rgba(48 / 255, 48 / 255, 48 / 255, 0.4)
  }

  Row {
    x: 6
    y: 4
    spacing: 5

    Repeater {
      model: control.keys

      delegate: Rectangle {
        id: chip

        required property string modelData

        width: label.implicitWidth + 12
        height: 18
        radius: 3
        color: Qt.rgba(105 / 255, 170 / 255, 1, 0.15)
        border.width: 1
        border.color: Qt.rgba(95 / 255, 159 / 255, 217 / 255, 0.3)

        Text {
          id: label

          x: 6
          anchors.verticalCenter: parent.verticalCenter
          text: chip.modelData
          font.pixelSize: 10
          color: control.dark ? "#dcdcdc" : "#434343"
        }
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    onPressed: control.forceActiveFocus(Qt.MouseFocusReason)
    onDoubleClicked: control.edited(0, Qt.NoModifier)
  }
}
