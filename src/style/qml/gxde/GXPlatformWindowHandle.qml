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
import QtQuick.Controls.Gxde

// Gives a plain Window rounded corners。
Item {
  id: control

  default property alias content: body.data

  property int windowRadius: 4
  property int borderWidth: 1
  property color borderColor: Qt.rgba(0, 0, 0, 0.15)
  property int shadowRadius: 60
  property point shadowOffset: Qt.point(0, 16)
  property color shadowColor: Qt.rgba(0, 0, 0, 0.6)

  property color windowColor: GxdePalette.window
  property bool translucentBackground: false
  property bool enableBlurWindow: false

  property bool enableSystemResize: true
  property bool enableSystemMove: true
  property int resizeHandleSize: 8

  readonly property bool decorated: priv.decorated
  readonly property bool compositorFrame: priv.compositorFrame
  readonly property bool blurActive: enableBlurWindow && priv.blurSupported
  readonly property int frameMarginLeft: priv.marginLeft
  readonly property int frameMarginTop: priv.marginTop
  readonly property int frameMarginRight: priv.marginRight
  readonly property int frameMarginBottom: priv.marginBottom
  readonly property rect frameRect: Qt.rect(frame.x, frame.y, frame.width, frame.height)

  function updatePlatformWindow() {
    const window = priv.targetWindow
    if (!window || !window.visible) {
      return
    }

    if (WindowEffects.setNoTitleBar(window, true)) {
      priv.compositorFrame = true
    }

    priv.compositorRadius = WindowEffects.compositorRadius()
    if (priv.compositorFrame && priv.compositorRadius >= 0) {
      WindowEffects.setWindowRadius(window, priv.compositorRadius)
    }

    if (blurActive) {
      WindowEffects.setBlurBehind(window, frameRect, priv.radius)
      priv.blurSent = true
    } else if (priv.blurSent) {
      WindowEffects.clearBlurBehind(window)
      priv.blurSent = false
    }
  }

  anchors.fill: parent

  onFrameRectChanged: Qt.callLater(updatePlatformWindow)
  onBlurActiveChanged: Qt.callLater(updatePlatformWindow)
  Component.onCompleted: priv.takeWindow()

  QtObject {
    id: priv

    readonly property var targetWindow: control.Window.window
    readonly property int visibility: targetWindow ? targetWindow.visibility : Window.Hidden
    readonly property bool floating: visibility !== Window.Maximized
                                     && visibility !== Window.FullScreen

    property bool blurSent: false
    property int compositorRadius: WindowEffects.compositorRadius()
    property bool compositorFrame: compositorRadius >= 0
    readonly property bool blurSupported: WindowEffects.isBlurSupported()
    readonly property bool compositing: WindowEffects.hasCompositing()
    readonly property bool wayland: Qt.platform.pluginName.startsWith("wayland")

    readonly property bool decorated: compositing && !compositorFrame && floating
    readonly property bool matchesFrame: compositorFrame && compositorRadius >= 0 && floating
    readonly property int radius: {
      if (decorated) {
        return control.windowRadius
      } else if (matchesFrame) {
        return compositorRadius
      }

      return 0
    }
    readonly property bool bordered: {
      if (wayland) {
        return compositorRadius >= 0 && (decorated || matchesFrame)
      }

      return floating
    }
    readonly property bool resizable: {
      if (!targetWindow) {
        return false
      }

      return targetWindow.minimumWidth !== targetWindow.maximumWidth
             || targetWindow.minimumHeight !== targetWindow.maximumHeight
    }

    readonly property int shadowExtent: Math.max(0, control.shadowRadius)
    readonly property int band: control.enableSystemResize ? control.resizeHandleSize : 0
    readonly property point offset: shadowExtent > 0 ? control.shadowOffset : Qt.point(0, 0)
    readonly property int marginLeft: margin(-offset.x)
    readonly property int marginRight: margin(offset.x)
    readonly property int marginTop: margin(-offset.y)
    readonly property int marginBottom: margin(offset.y)

    readonly property bool maskShadow: control.translucentBackground || control.blurActive
                                       || control.windowColor.a < 1

    onTargetWindowChanged: takeWindow()
    onVisibilityChanged: Qt.callLater(control.updatePlatformWindow)

    function margin(offset) {
      if (!decorated) {
        return 0
      }

      return Math.max(band, shadowExtent + offset)
    }

    function takeWindow() {
      if (!targetWindow) {
        return
      }

      targetWindow.flags |= Qt.FramelessWindowHint
      targetWindow.color = "transparent"
      Qt.callLater(control.updatePlatformWindow)
    }
  }

  Item {
    id: shadow

    anchors.fill: parent
    visible: priv.decorated && control.shadowRadius > 0
    layer.enabled: visible && priv.maskShadow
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
      radius: priv.radius
      blur: control.shadowRadius
      color: control.shadowColor
    }
  }

  Item {
    id: shadowMask

    anchors.fill: parent
    visible: false
    layer.enabled: shadow.layer.enabled

    Rectangle {
      x: frame.x
      y: frame.y
      width: frame.width
      height: frame.height
      radius: priv.radius
    }
  }

  Rectangle {
    id: frameMask

    x: frame.x
    y: frame.y
    width: frame.width
    height: frame.height
    radius: priv.radius
    antialiasing: true
    visible: false
    layer.enabled: frame.layer.enabled
  }

  Item {
    id: frame

    x: priv.marginLeft
    y: priv.marginTop
    width: Math.max(0, control.width - priv.marginLeft - priv.marginRight)
    height: Math.max(0, control.height - priv.marginTop - priv.marginBottom)

    layer.enabled: priv.radius > 0
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: frameMask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1.0
    }

    Rectangle {
      anchors.fill: parent
      visible: !control.translucentBackground
      color: control.blurActive ? Qt.alpha(control.windowColor, 0.7) : control.windowColor
    }

    MouseArea {
      property bool moveOnDrag: false

      anchors.fill: parent
      enabled: control.enableSystemMove
      acceptedButtons: Qt.LeftButton
      onPressed: moveOnDrag = true
      onReleased: moveOnDrag = false
      onPositionChanged: {
        if (moveOnDrag) {
          moveOnDrag = false
          priv.targetWindow.startSystemMove()
        }
      }
    }

    Item {
      id: body

      anchors.fill: parent
    }
  }

  Rectangle {
    x: frame.x
    y: frame.y
    width: frame.width
    height: frame.height
    radius: priv.radius
    color: "transparent"
    border.width: control.borderWidth
    border.color: control.borderColor
    visible: priv.bordered && control.borderWidth > 0
  }

  WindowResizeArea {
    anchors.fill: parent
    enabled: control.enableSystemResize && priv.decorated && priv.resizable
    targetWindow: priv.targetWindow
    frameRect: control.frameRect
    cornerSize: Math.max(control.windowRadius, control.resizeHandleSize)
  }
}
