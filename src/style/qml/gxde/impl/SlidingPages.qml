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

T.Container {
  id: control

  property int duration: 280
  readonly property alias moving: slide.running

  function slideTo(index) {
    const page = itemAt(index)
    if (!priv.ready || !page || index === priv.shownIndex)
      return
    const seen = priv.seen.filter(entry => entry.page && entry.page !== page)
    const again = priv.seen.find(entry => entry.page === page)
    let place = 0
    if (again)
      place = again.place
    else if (index > priv.shownIndex)
      place = Math.max(...priv.seen.map(entry => entry.place)) + 1
    else
      place = Math.min(...priv.seen.map(entry => entry.place)) - 1

    const animate = priv.seen.length > 0 && visible
    priv.shownIndex = index
    priv.seen = seen.concat([{ page: page, place: place }])
    slide.stop()
    if (animate) {
      priv.layout()
      slide.from = priv.offset
      slide.to = place
      slide.start()
    } else {
      priv.settle()
    }
  }

  // Pages were added, removed or moved.
  function refresh() {
    if (!priv.ready)
      return
    // Container puts a page that a Repeater inserts at the end.  The current
    // page stays the same one when they move.
    let to = 0
    for (const page of Array.from(contentItem.children)) {
      const from = Array.from(contentChildren).indexOf(page)
      if (from < 0)
        continue
      if (from !== to)
        moveItem(from, to)
      ++to
    }
    slide.stop()
    priv.shownIndex = currentIndex
    priv.settle()
  }

  clip: moving

  contentItem: Item { }

  onCurrentIndexChanged: slideTo(currentIndex)
  onContentChildrenChanged: Qt.callLater(refresh)
  onAvailableWidthChanged: priv.layout()
  onAvailableHeightChanged: priv.layout()
  Component.onCompleted: {
    priv.ready = true
    refresh()
  }

  QtObject {
    id: priv

    property bool ready: false
    property int shownIndex: -1
    // The pages in sight, and their places on the strip in page widths.
    property var seen: []
    // The place at the left edge.
    property real offset: 0

    onOffsetChanged: layout()

    function layout() {
      for (let i = 0; i < control.count; ++i) {
        const page = control.itemAt(i)
        const entry = seen.find(entry => entry.page === page)
        page.visible = entry !== undefined
        if (!entry)
          continue
        page.x = Math.round((entry.place - offset) * control.availableWidth)
                 * (control.mirrored ? -1 : 1)
        page.y = 0
        page.width = control.availableWidth
        page.height = control.availableHeight
      }
    }

    function settle() {
      const page = control.itemAt(shownIndex)
      seen = page ? [{ page: page, place: 0 }] : []
      offset = 0
      layout()
    }
  }

  NumberAnimation {
    id: slide

    target: priv
    property: "offset"
    duration: control.duration
    easing.type: Easing.OutCubic
    onFinished: priv.settle()
  }
}
