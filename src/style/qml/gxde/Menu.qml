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
import QtQuick.Effects
import QtQuick.Templates as T
import QtQuick.Controls.Gxde
import QtQuick.Window

T.Menu {
  id: control

  // The same on X11 as on Wayland.
  readonly property int radius: 8
  readonly property int shadowMargin: 18

  // Since Qt 6.11.1, popup windows on Wayland do not grow by negative insets,
  // which would clip the shadow.  There the shadow room is padding inside the
  // window instead, and the window moves back by it.  Elsewhere Qt adds the
  // insets to the window, and moves it back itself.
  readonly property int windowMargin: WindowEffects.popupIgnoresInsets() ? shadowMargin : 0
  property bool blurBehind: false

  // Whole pixels: before Qt 6.11.1 a popup window truncates its size, and
  // the widest item would lose the fraction and be elided.
  implicitWidth: Math.ceil(Math.max(implicitBackgroundWidth + leftInset + rightInset,
                                    contentWidth + leftPadding + rightPadding))
  implicitHeight: Math.ceil(Math.max(implicitBackgroundHeight + topInset + bottomInset,
                                     contentHeight + topPadding + bottomPadding))

  leftPadding: windowMargin
  rightPadding: windowMargin
  // The first and the last item stay clear of the rounded corners, with a bit
  // of room to spare: their square highlight looks cramped right at the curve.
  topPadding: radius + 2 + windowMargin
  bottomPadding: radius + 2 + windowMargin
  margins: 0
  overlap: 0
  popupType: T.Popup.Window
  leftInset: windowMargin - shadowMargin
  rightInset: windowMargin - shadowMargin
  topInset: windowMargin - shadowMargin
  bottomInset: windowMargin - shadowMargin

  function updateBlur() {
    const window = background.Window.window
    if (!opened || !window || (parent && window === parent.Window.window))
      return

    blurBehind = WindowEffects.isBlurSupported()
    if (blurBehind)
      WindowEffects.setBlurBehind(window, panel.mapToItem(null, 0, 0, panel.width, panel.height),
                                  radius)
  }

  // Before Qt 6.11.1, a popup window that follows the menu's implicit size,
  // as when items are added, takes that size without the negative insets: the
  // menu shrinks by the shadow room, and its last items are cut off.  This
  // grows the window back, after Qt resized it.
  function fitWindow() {
    const window = background.Window.window
    if (!opened || !window || (parent && window === parent.Window.window))
      return

    const insetsWidth = -Math.min(0, leftInset) - Math.min(0, rightInset)
    const insetsHeight = -Math.min(0, topInset) - Math.min(0, bottomInset)
    if (insetsHeight > 0 && Math.abs(window.height - implicitHeight) < 1)
      window.height = Math.ceil(implicitHeight + insetsHeight)
    if (insetsWidth > 0 && Math.abs(window.width - implicitWidth) < 1)
      window.width = Math.ceil(implicitWidth + insetsWidth)
  }

  onOpened: {
    Qt.callLater(fitWindow)
    Qt.callLater(updateBlur)
  }
  onImplicitWidthChanged: Qt.callLater(fitWindow)
  onImplicitHeightChanged: Qt.callLater(fitWindow)
  onWidthChanged: Qt.callLater(updateBlur)
  onHeightChanged: Qt.callLater(updateBlur)

  delegate: MenuItem { }

  contentItem: ListView {
    // As wide as the widest item, so long texts are not cut; the menu
    // keeps the background's width as its least width.
    implicitWidth: {
      let width = 0
      for (let i = 0; i < control.count; ++i) {
        const item = control.itemAt(i)
        if (item)
          width = Math.max(width, item.implicitWidth)
      }
      return width
    }
    implicitHeight: contentHeight
    model: control.contentModel
    interactive: Window.window
                 ? contentHeight + control.topPadding + control.bottomPadding > control.height
                 : false
    clip: true
    currentIndex: control.currentIndex

    T.ScrollIndicator.vertical: ScrollIndicator { }
  }

  background: Item {
    implicitWidth: 159 + 2 * control.shadowMargin
    implicitHeight: 19 + 2 * control.shadowMargin

    // On Wayland the menu opens at the bottom left of its parent, with the
    // window there, not the panel inside its shadow room.  Qt reads the
    // offset when it shows the window, right after the menu moves into it.
    // Qt 6.11.1 to 6.11.3 do not know the offset: the panel is off by it.
    Window.onWindowChanged: {
      const window = Window.window
      if (control.windowMargin > 0 && window
          && (!control.parent || window !== control.parent.Window.window))
        WindowEffects.setPopupOffset(window, -control.windowMargin, -control.windowMargin)
    }

    Item {
      id: shadow

      anchors.fill: parent
      visible: false
      layer.enabled: true

      RectangularShadow {
        x: panel.x
        y: panel.y
        width: panel.width
        height: panel.height
        offset.y: 3
        radius: control.radius
        blur: 14
        color: Qt.rgba(0, 0, 0, 0.18)
      }
    }

    Item {
      id: panelShape

      anchors.fill: parent
      visible: false
      layer.enabled: true

      Rectangle {
        x: panel.x
        y: panel.y
        width: panel.width
        height: panel.height
        radius: control.radius
      }
    }

    // Shadow outside panel
    MultiEffect {
      anchors.fill: parent
      source: shadow
      maskEnabled: true
      maskInverted: true
      maskSource: panelShape
    }

    Rectangle {
      id: panel

      anchors.fill: parent
      anchors.margins: control.shadowMargin
      radius: control.radius
      color: control.blurBehind ? Qt.alpha(GxdePalette.menuBackground, 0.45)
                                : GxdePalette.menuBackground
      border.width: 1
      border.color: Qt.rgba(0, 0, 0, 20 / 255)
    }
  }

  T.Overlay.modal: Rectangle {
    color: Qt.rgba(0, 0, 0, 0.3)
  }

  T.Overlay.modeless: Rectangle {
    color: "transparent"
  }
}
