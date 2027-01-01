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
import QtQuick.Controls.impl
import QtQuick.Controls.Gxde

GXMainWindow {
  id: window

  default property alias pages: view.contentData

  property alias currentIndex: tabs.currentIndex
  readonly property alias currentPage: view.currentItem
  readonly property alias count: view.count
  // The tabs in the title bar.
  readonly property alias tabBar: tabs

  maximizable: false

  titlebar.barHeight: 43
  titlebar.backgroundTransparent: true
  titlebar.separatorVisible: true
  titlebar.customAlignment: Qt.AlignVCenter
  titlebar.customItem: Item {
    id: titleContent

    // Where the title bar starts, in here; the buttons are right of this item.
    readonly property real barX: width + window.titlebar.buttonAreaWidth - window.titlebar.width
    readonly property real tabsLeft: icon.visible ? icon.x + icon.width + 12 : 0
    readonly property real tabsRight: width - 12

    implicitHeight: window.titlebar.barHeight

    IconImage {
      id: icon

      x: 14
      anchors.verticalCenter: parent.verticalCenter
      width: 22
      height: 22
      sourceSize: Qt.size(22, 22)
      name: window.titlebar.iconName
      source: window.titlebar.iconSource
      visible: window.titlebar.iconName !== ""
               || window.titlebar.iconSource.toString() !== ""
    }

    // In the middle of the whole title bar, whatever buttons there are, and
    // moved aside only where there is no room.
    GXModeTabBar {
      id: tabs

      readonly property real centered: Math.round(titleContent.barX
                                                  + (window.titlebar.width - width) / 2)

      x: Math.max(titleContent.tabsLeft, Math.min(centered, titleContent.tabsRight - width))
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth,
                      Math.max(0, titleContent.tabsRight - titleContent.tabsLeft))
      model: Array.from(view.contentChildren).map(page => page.title ?? "")
    }
  }

  SlidingPages {
    id: view

    property bool ready: false

    anchors.fill: parent
    currentIndex: tabs.currentIndex
    // It changes its index itself when pages come and go.
    onCurrentIndexChanged: {
      if (ready)
        tabs.currentIndex = currentIndex
    }
    Component.onCompleted: ready = true
  }
}
