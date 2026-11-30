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

// The close button in the corner of a dialog, after the one of DTK's
// DDialog: a cross of 24 pixels on a white disc, which shows only on a dark
// dialog, and on a grey one when hovered or pressed.
ImageButton {
  id: control

  normalSource: Qt.resolvedUrl("../assets/common/dialog_close_round_normal.png")
  hoverSource: Qt.resolvedUrl("../assets/common/dialog_close_round_hover.png")
  pressSource: Qt.resolvedUrl("../assets/common/dialog_close_round_press.png")
}
