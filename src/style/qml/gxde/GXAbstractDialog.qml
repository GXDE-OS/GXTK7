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
import QtQuick.Effects
import QtQuick.Controls.Gxde

// A dialog in a window of its own, after DTK's DAbstractDialog, which the
// other dialogs are made of.  It is modal to the window it is declared in,
// and open() shows it centered over that window.  Dragging it where no
// control takes the mouse moves it, and Escape closes it.
//
// The content goes in a frame of frameWidth by frameHeight, with a rounded
// border over it and a shadow around it.  Where the platform can, what is
// behind the window shows blurred through it.  On Wayland the compositor is
// told that the room for the shadow is not part of the window; where it
// draws the frame of the window, as Treeland does, it rounds and outlines
// the frame by the radius it is given, but leaves the shadow to the dialog.
//
//   GXAbstractDialog {
//     frameWidth: 400
//     frameHeight: 200
//     Label { anchors.centerIn: parent; text: "Hello" }
//   }
Window {
  id: control

  // The content, in the frame.
  default property alias frameData: body.data

  property font font: Qt.application.font
  // The size of the dialog, without the room for its shadow.
  property int frameWidth: 380
  property int frameHeight: 200

  property int windowRadius: 8
  property int shadowRadius: 20
  property point shadowOffset: Qt.point(0, 4)
  property color shadowColor: Qt.rgba(0, 0, 0, 0.25)
  // Blurs what is behind the window where the platform can, as DTK dialogs
  // do; the dialog is then 78% opaque.
  property bool enableBlurWindow: true
  // Whether dragging where no control takes the mouse moves the dialog.
  property bool movable: true
  property bool closeOnEscape: true

  readonly property bool blurActive: enableBlurWindow && dialogPriv.blurSupported
  readonly property bool compositorFrame: dialogPriv.compositorFrame
  // The radius of the corners of the frame, which are square without a
  // compositor.
  readonly property int frameRadius: dialogPriv.radius
  readonly property bool dark: GxdeTheme.isDark

  // The dialog was shown, or hidden, as with the signals of Dialog.
  signal opened()
  signal closed()

  // Shows the dialog, centered over the window it belongs to.
  function open() {
    const parentWindow = transientParent
    if (parentWindow && !visible) {
      x = parentWindow.x + Math.round((parentWindow.width - width) / 2)
      y = parentWindow.y + Math.round((parentWindow.height - height) / 2)
    }
    show()
    raise()
    requestActivate()
  }

  function updatePlatformWindow() {
    if (!visible)
      return
    if (WindowEffects.setNoTitleBar(control, true))
      dialogPriv.compositorFrame = true
    WindowEffects.setWindowMargins(control, dialogPriv.marginLeft, dialogPriv.marginTop,
                                   dialogPriv.marginRight, dialogPriv.marginBottom)
    if (dialogPriv.compositorFrame)
      WindowEffects.setWindowRadius(control, control.windowRadius)
    if (blurActive) {
      WindowEffects.setBlurBehind(control, Qt.rect(frame.x, frame.y, frame.width, frame.height),
                                  control.windowRadius)
      dialogPriv.blurSent = true
    } else if (dialogPriv.blurSent) {
      WindowEffects.clearBlurBehind(control)
      dialogPriv.blurSent = false
    }
  }

  flags: Qt.Dialog | Qt.FramelessWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
  modality: Qt.WindowModal
  color: "transparent"
  width: dialogPriv.windowWidth
  height: dialogPriv.windowHeight
  minimumWidth: dialogPriv.windowWidth
  maximumWidth: dialogPriv.windowWidth
  minimumHeight: dialogPriv.windowHeight
  maximumHeight: dialogPriv.windowHeight

  onVisibleChanged: {
    if (visible)
      opened()
    else
      closed()
    Qt.callLater(updatePlatformWindow)
  }
  onWidthChanged: Qt.callLater(updatePlatformWindow)
  onHeightChanged: Qt.callLater(updatePlatformWindow)
  onBlurActiveChanged: Qt.callLater(updatePlatformWindow)

  // Set out, as the children of the dialog go in the frame.
  data: [
    QtObject {
      id: dialogPriv

      property bool compositorFrame: false
      property bool blurSent: false
      readonly property bool blurSupported: WindowEffects.isBlurSupported()
      // Without a compositor, the room for the shadow would show black.
      readonly property bool decorated: WindowEffects.hasCompositing()
      readonly property int radius: decorated ? control.windowRadius : 0
      // Room for the shadow, offset with it; none without a shadow.
      readonly property int shadowExtent: decorated ? Math.max(0, control.shadowRadius) : 0
      readonly property point offset: shadowExtent > 0 ? control.shadowOffset : Qt.point(0, 0)
      readonly property int marginLeft: Math.max(0, shadowExtent - offset.x)
      readonly property int marginRight: Math.max(0, shadowExtent + offset.x)
      readonly property int marginTop: Math.max(0, shadowExtent - offset.y)
      readonly property int marginBottom: Math.max(0, shadowExtent + offset.y)
      readonly property int windowWidth: control.frameWidth + marginLeft + marginRight
      readonly property int windowHeight: control.frameHeight + marginTop + marginBottom
    },

    Shortcut {
      sequences: [StandardKey.Cancel]
      enabled: control.closeOnEscape
      onActivated: control.close()
    },

    // The shadow, cut out under the frame, which may be see-through.
    Item {
      id: shadow

      anchors.fill: parent
      visible: dialogPriv.decorated && control.shadowRadius > 0
      layer.enabled: visible
      layer.effect: MultiEffect {
        maskEnabled: true
        maskInverted: true
        maskSource: shadowMask
      }

      RectangularShadow {
        x: frame.x
        y: frame.y
        width: frame.width
        height: frame.height
        offset: Qt.vector2d(control.shadowOffset.x, control.shadowOffset.y)
        radius: dialogPriv.radius
        blur: control.shadowRadius
        color: control.shadowColor
      }
    },

    Item {
      id: shadowMask

      anchors.fill: parent
      visible: false
      layer.enabled: shadow.visible

      Rectangle {
        x: frame.x
        y: frame.y
        width: frame.width
        height: frame.height
        radius: dialogPriv.radius
      }
    },

    Item {
      id: frame

      x: dialogPriv.marginLeft
      y: dialogPriv.marginTop
      width: control.frameWidth
      height: control.frameHeight

      Rectangle {
        anchors.fill: parent
        radius: dialogPriv.radius
        // DTK dialogs over a blur are 78% opaque.
        color: control.blurActive ? Qt.alpha(GxdePalette.dialogBackground, 0.78)
                                  : GxdePalette.dialogBackground
      }

      // Dragging where no control takes the mouse moves the window.
      MouseArea {
        property bool moveOnDrag: false

        anchors.fill: parent
        enabled: control.movable
        acceptedButtons: Qt.LeftButton
        onPressed: moveOnDrag = true
        onReleased: moveOnDrag = false
        onPositionChanged: {
          if (moveOnDrag) {
            moveOnDrag = false
            control.startSystemMove()
          }
        }
      }

      Item {
        id: body

        anchors.fill: parent
      }

      // The border over the content, which may then go to the edges.
      Rectangle {
        anchors.fill: parent
        visible: !dialogPriv.compositorFrame
        radius: dialogPriv.radius
        color: "transparent"
        border.width: 1
        border.color: GxdePalette.dialogBorder
      }
    }
  ]
}
