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
import QtQuick.Controls.Gxde

Rectangle {
  required property Item target
  // Draws the frame in orange, for a wrong text.
  property bool alert: false

  implicitWidth: 110
  implicitHeight: 24
  radius: 3.5

  color: !target.enabled ? GxdePalette.editDisabledBackground
       : target.activeFocus ? GxdePalette.editFocusBackground
       : GxdePalette.editBackground
  border.width: 1
  border.color: {
    if (!target.enabled) {
      return GxdePalette.editDisabledBorder
    } else if (alert) {
      return GxdePalette.editAlertBorder
    } else if (target.activeFocus) {
      return GxdePalette.editFocusBorder
    }

    return GxdePalette.editBorder
  }
}
