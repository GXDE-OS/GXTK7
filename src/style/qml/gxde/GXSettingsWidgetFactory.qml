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

// Holds the editors an application adds to a GXSettingsDialog.
QtObject {
  id: control

  readonly property alias handlers: priv.handlers

  function registerWidget(viewType, component) {
    const handlers = Object.assign({}, priv.handlers)
    if (component) {
      handlers[viewType] = component
    } else {
      delete handlers[viewType]
    }

    priv.handlers = handlers
  }

  readonly property QtObject _data: QtObject {
    id: priv

    property var handlers: ({})
  }
}
