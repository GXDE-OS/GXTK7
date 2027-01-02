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

// Blur window panel
Item {
  id: control

  enum BlendMode {
    InWindowBlend,
    BehindWindowBlend
  }

  enum MaskColorType {
    DarkColor,
    LightColor,
    CustomColor,
    // Dark or light with the theme.
    AutoColor
  }

  default property alias content: body.data

  property int blendMode: GXBlurEffectWidget.InWindowBlend
  property Item sourceItem: null
  property color sourceBackground: GxdePalette.window
  property int radius: 10
  property int blurRectRadius: 0
  property color maskColor: "transparent"
  property int maskColorType: {
    if (maskColor.a > 0) {
      return GXBlurEffectWidget.CustomColor
    }

    return GXBlurEffectWidget.AutoColor
  }
  property int maskAlpha: -1
  property bool full: false
  property bool blurEnabled: true

  // Whether there is a blur to see.
  readonly property bool blurActive: {
    if (!blurEnabled) {
      return false
    }

    if (priv.behindWindow) {
      return priv.behindSupported
    }

    return priv.source !== null
  }
  // The color the veil is drawn in.
  readonly property color effectiveMaskColor: {
    let type = maskColorType
    if (type === GXBlurEffectWidget.AutoColor) {
      type = GxdePalette.dark ? GXBlurEffectWidget.DarkColor : GXBlurEffectWidget.LightColor
    }
  
    const custom = type === GXBlurEffectWidget.CustomColor
    if (priv.behindWindow && !priv.compositing && !custom) {
      return type === GXBlurEffectWidget.DarkColor ? "#373f47" : "#fcfcfc"
    }

    let color = maskColor
    if (type === GXBlurEffectWidget.DarkColor) {
      color = "#000000"
    } else if (type === GXBlurEffectWidget.LightColor) {
      color = "#ffffff"
    }

    if (maskAlpha >= 0) {
      return Qt.alpha(color, Math.min(maskAlpha, 255) / 255)
    }
  
    if (custom && !priv.behindWindow) {
      return color
    }

    return Qt.alpha(color, (blurActive ? 102 : 204) / 255)
  }

  onVisibleChanged: priv.update()
  onSourceItemChanged: priv.checkSource()
  onParentChanged: priv.checkSource()
  onBlurRectRadiusChanged: priv.update()
  onFullChanged: priv.update()
  onBlurActiveChanged: priv.update()
  onBlendModeChanged: priv.update()
  Component.onCompleted: {
    priv.checkSource()
    priv.update()
  }
  Component.onDestruction: priv.clearBehind()

  QtObject {
    id: priv

    readonly property bool behindWindow: control.blendMode === GXBlurEffectWidget.BehindWindowBlend
    readonly property bool behindSupported: WindowEffects.isBlurSupported()
    readonly property bool compositing: WindowEffects.hasCompositing()
    readonly property var targetWindow: control.Window.window
    readonly property bool windowVisible: targetWindow ? targetWindow.visible : false

    property Item source: null
    property rect sourceRect
    property point sourceOffset

    property var sentWindow: null
    property rect sentRect
    property int sentRadius: 0

    onTargetWindowChanged: update()
    onWindowVisibleChanged: {
      if (!windowVisible) {
        clearBehind()
      } else {
        Qt.callLater(update)
      }
    }

    function checkSource() {
      for (let item = control; item && control.sourceItem; item = item.parent) {
        if (item === control.sourceItem) {
          console.warn("GXBlurEffectWidget: the source item must not have the panel in it")
          source = null
          return
        }
      }

      source = control.sourceItem
      update()
    }

    // Follows the place of the panel, which can change by any item around it
    // or around the source.
    function update() {
      if (behindWindow) {
        updateBehind()
      } else {
        clearBehind()
        updateSource()
      }
    }

    function updateSource() {
      if (!source || !control.visible) {
        return
      }

      // Take in what the blur reaches, but nothing outside the source, which
      // would show as a transparent edge.
      const extent = Math.max(0, control.radius)
      const place = control.mapToItem(source, 0, 0, control.width, control.height)
      const left = Math.max(0, Math.floor(place.x) - extent)
      const top = Math.max(0, Math.floor(place.y) - extent)
      const right = Math.min(source.width, Math.ceil(place.x + place.width) + extent)
      const bottom = Math.min(source.height, Math.ceil(place.y + place.height) + extent)
      const rect = Qt.rect(left, top, Math.max(0, right - left), Math.max(0, bottom - top))
      if (sourceRect !== rect) {
        sourceRect = rect
      }

      const offset = Qt.point(left - place.x, top - place.y)
      if (sourceOffset !== offset) {
        sourceOffset = offset
      }
    }

    function updateBehind() {
      if (!targetWindow || !windowVisible || !control.visible || !control.blurActive) {
        clearBehind()
        return
      }

      let rect = control.mapToItem(null, 0, 0, control.width, control.height)
      let radius = control.blurRectRadius
      if (control.full) {
        rect = Qt.rect(0, 0, targetWindow.width, targetWindow.height)
        radius = 0
      }

      if (sentWindow === targetWindow && sentRect === rect && sentRadius === radius) {
        return
      }

      if (sentWindow !== targetWindow) {
        clearBehind()
      }

      if (WindowEffects.setBlurArea(targetWindow, control, rect, radius)) {
        sentWindow = targetWindow
        sentRect = rect
        sentRadius = radius
      }
    }

    function clearBehind() {
      if (sentWindow) {
        WindowEffects.removeBlurArea(sentWindow, control)
      }

      sentWindow = null
    }
  }

  // Before each frame, as no signal tells that an item around moved.
  Connections {
    target: control.visible && control.blurActive ? priv.targetWindow : null

    function onAfterAnimating() {
      priv.update()
    }
  }

  // The blurred source and its rounded corners.
  Item {
    id: blurred

    anchors.fill: parent
    visible: !priv.behindWindow && control.blurActive
             && priv.sourceRect.width > 0 && priv.sourceRect.height > 0
    clip: true
    layer.enabled: visible && control.blurRectRadius > 0
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: cornerMask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1.0
    }

    Rectangle {
      anchors.fill: parent
      color: control.sourceBackground
    }

    ShaderEffectSource {
      id: grabbed

      width: priv.sourceRect.width
      height: priv.sourceRect.height
      visible: false
      sourceItem: blurred.visible ? priv.source : null
      sourceRect: priv.sourceRect
    }

    MultiEffect {
      x: priv.sourceOffset.x
      y: priv.sourceOffset.y
      width: grabbed.width
      height: grabbed.height
      source: grabbed
      autoPaddingEnabled: false
      blurEnabled: control.radius > 0
      blur: 1
      blurMax: Math.max(2, Math.min(control.radius, 64))
      // Past the largest reach, spread the blur instead.
      blurMultiplier: Math.max(0, control.radius / 64 - 1)
    }
  }

  Rectangle {
    id: cornerMask

    anchors.fill: parent
    radius: control.blurRectRadius
    visible: false
    layer.enabled: blurred.layer.enabled
  }

  Rectangle {
    anchors.fill: parent
    radius: control.blurRectRadius
    visible: control.blurEnabled
    color: control.effectiveMaskColor
  }

  Item {
    id: body

    anchors.fill: parent
  }
}
