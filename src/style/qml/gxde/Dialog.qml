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

T.Dialog {
  id: control

  implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                          contentWidth + leftPadding + rightPadding,
                          implicitHeaderWidth,
                          implicitFooterWidth)
  implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                           contentHeight + topPadding + bottomPadding
                           + (implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0)
                           + (implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0))

  leftPadding: 20
  rightPadding: 20
  topPadding: control.header && control.header.visible ? 5 : 14
  bottomPadding: 14
  spacing: 0

  palette.windowText: GxdePalette.dialogMessage

  // Whether the window behind shows blurred through the dialog, as DTK
  // dialogs blur what is under them.  It takes the content of an
  // ApplicationWindow; elsewhere the dialog is opaque.
  property bool blurBehind: true
  // Whether dragging the dialog where no control takes the mouse moves it in
  // the window, as a DTK dialog moves on the desktop.
  property bool movable: true

  background: Item {
    id: panel

    // Set when the application quits, before its windows go.
    property bool quitting: false
    // What is behind the dialog, without the overlay the dialog is in.  The
    // blur holds a reference to the window of that item from outside its
    // tree, which must be let go before the window is destroyed: while the
    // dialog is hidden, and once the application quits.
    readonly property Item behind: control.blurBehind && control.visible && !quitting
                                   ? panel.ApplicationWindow.contentItem : null

    Connections {
      target: Qt.application
      function onAboutToQuit() {
        panel.quitting = true
      }
    }
    readonly property int blurMargin: 32
    readonly property Item overlay: T.Overlay.overlay

    implicitWidth: 380

    // After the platform shadow of DTK dialogs, darker to show on the dimmed
    // window behind.
    RectangularShadow {
      anchors.fill: parent
      offset.y: 4
      radius: 8
      blur: 20
      color: Qt.rgba(0, 0, 0, 0.25)
    }

    // The window color, under the content that leaves it bare.
    Rectangle {
      anchors.fill: parent
      visible: panel.behind !== null
      radius: 8
      color: panel.Window.window ? panel.Window.window.color : "transparent"
    }

    // The window behind, a margin wider than the dialog so that the blur has
    // pixels to take at the edges.
    ShaderEffectSource {
      id: behindSource

      x: -panel.blurMargin
      y: -panel.blurMargin
      width: panel.width + 2 * panel.blurMargin
      height: panel.height + 2 * panel.blurMargin
      visible: false
      live: true
      sourceItem: panel.behind
      // Where the dialog is, from its position, so that the binding follows
      // the dialog as it moves.
      sourceRect: {
        if (!panel.behind || !control.parent)
          return Qt.rect(0, 0, 0, 0)
        const origin = control.parent.mapToItem(panel.behind,
                                                control.x + panel.x - panel.blurMargin,
                                                control.y + panel.y - panel.blurMargin)
        return Qt.rect(origin.x, origin.y, width, height)
      }
    }

    Item {
      id: blurMask

      width: behindSource.width
      height: behindSource.height
      visible: false
      layer.enabled: panel.behind !== null

      Rectangle {
        x: panel.blurMargin
        y: panel.blurMargin
        width: panel.width
        height: panel.height
        radius: 8
      }
    }

    MultiEffect {
      x: behindSource.x
      y: behindSource.y
      width: behindSource.width
      height: behindSource.height
      visible: panel.behind !== null
      source: behindSource
      autoPaddingEnabled: false
      blurEnabled: true
      blur: 1
      blurMax: 32
      maskEnabled: true
      maskSource: blurMask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1
    }

    Rectangle {
      anchors.fill: parent
      radius: 8
      // DTK dialogs over a blur are 78% opaque.
      color: panel.behind ? Qt.alpha(GxdePalette.dialogBackground, 0.78)
                          : GxdePalette.dialogBackground
    }

    // The border over the fill, not instead of it, which would let the blur
    // show bare at the edge.
    Rectangle {
      anchors.fill: parent
      radius: 8
      color: "transparent"
      border.width: 1
      border.color: GxdePalette.dialogBorder
    }

    DragHandler {
      property point start

      target: null
      enabled: control.movable
      // Controls keep their drags.
      grabPermissions: PointerHandler.TakeOverForbidden
      onActiveChanged: {
        if (!active)
          return
        // A centered dialog stays where it is dragged to.  Without its
        // anchors it goes back to its own position, so take the start first.
        start = Qt.point(control.x, control.y)
        control.anchors.centerIn = undefined
        control.x = start.x
        control.y = start.y
      }
      onTranslationChanged: {
        if (!active)
          return
        // Popups are placed in their parent; keep the dialog in the window.
        const overlay = panel.overlay
        const origin = overlay && control.parent ? control.parent.mapToItem(overlay, 0, 0)
                                                 : Qt.point(0, 0)
        const maxX = overlay ? overlay.width - control.width : Infinity
        const maxY = overlay ? overlay.height - control.height : Infinity
        const x = Math.max(0, Math.min(maxX, origin.x + start.x + translation.x))
        const y = Math.max(0, Math.min(maxY, origin.y + start.y + translation.y))
        control.x = Math.round(x - origin.x)
        control.y = Math.round(y - origin.y)
      }
    }
  }

  header: Text {
    text: control.title
    visible: control.title
    elide: Text.ElideRight
    font.weight: Font.Medium
    color: GxdePalette.dialogTitle
    topPadding: 16
    bottomPadding: 2
    leftPadding: 20
    rightPadding: 20
  }

  footer: DialogButtonBox {
    visible: count > 0
  }

  T.Overlay.modal: Rectangle {
    color: Qt.rgba(0, 0, 0, 0.3)
  }

  T.Overlay.modeless: Rectangle {
    color: "transparent"
  }
}
