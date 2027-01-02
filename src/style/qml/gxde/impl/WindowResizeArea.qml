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

// Resizes a window by the area outside its frame.
MouseArea {
  id: control

  required property Window targetWindow
  required property rect frameRect
  property int cornerSize: 8

  function edgesAt(x, y) {
    const left = frameRect.x
    const top = frameRect.y
    const right = frameRect.x + frameRect.width
    const bottom = frameRect.y + frameRect.height

    let edges = 0
    if (x < left) {
      edges |= Qt.LeftEdge
    } else if (x >= right) {
      edges |= Qt.RightEdge
    }

    if (y < top) {
      edges |= Qt.TopEdge
    } else if (y >= bottom) {
      edges |= Qt.BottomEdge
    }

    if (edges === Qt.LeftEdge || edges === Qt.RightEdge) {
      if (y < top + cornerSize) {
        edges |= Qt.TopEdge
      } else if (y >= bottom - cornerSize) {
        edges |= Qt.BottomEdge
      }
    } else if (edges === Qt.TopEdge || edges === Qt.BottomEdge) {
      if (x < left + cornerSize) {
        edges |= Qt.LeftEdge
      } else if (x >= right - cornerSize) {
        edges |= Qt.RightEdge
      }
    }

    return edges
  }

  function cursorFor(edges) {
    switch (edges) {
    case Qt.LeftEdge:
    case Qt.RightEdge:
      return Qt.SizeHorCursor
    case Qt.TopEdge:
    case Qt.BottomEdge:
      return Qt.SizeVerCursor
    case Qt.LeftEdge | Qt.TopEdge:
    case Qt.RightEdge | Qt.BottomEdge:
      return Qt.SizeFDiagCursor
    case Qt.RightEdge | Qt.TopEdge:
    case Qt.LeftEdge | Qt.BottomEdge:
      return Qt.SizeBDiagCursor
    }
    return Qt.ArrowCursor
  }

  hoverEnabled: true
  acceptedButtons: Qt.LeftButton

  containmentMask: QtObject {
    function contains(point: point): bool {
      return control.edgesAt(point.x, point.y) !== 0
    }
  }

  onPositionChanged: mouse => cursorShape = cursorFor(edgesAt(mouse.x, mouse.y))
  onPressed: mouse => {
    const edges = edgesAt(mouse.x, mouse.y)
    if (edges !== 0) {
      targetWindow.startSystemResize(edges)
    }
  }
}
