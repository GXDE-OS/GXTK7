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

// Scrolls a Flickable by the wheel, as QScrollArea does: three lines of 20
// pixels a notch, in a short animation, or by the pixels of a touchpad
// gesture.  Where the boundsBehavior of the view lets it overshoot, the
// wheel takes it a little way past its ends, the further the less, and it
// bounces back.  Wheels on Wayland give pixels too, but no scroll phase.
WheelHandler {
  id: control

  required property Flickable view
  // The time of a notch.
  property int duration: 150
  // The time to bounce back.
  property int reboundDuration: 300
  // How far the view goes past its ends at most.
  property real maximumOvershoot: 40
  readonly property bool running: scroll.running

  // Moves the view to a place within its bounds.
  function scrollTo(y, time) {
    animate(priv.clamp(y), time ?? duration)
  }

  function stop() {
    scroll.stop()
  }

  function animate(to, time) {
    scroll.stop()
    priv.rebounding = false
    priv.wanted = to
    scroll.duration = time
    scroll.from = view.contentY
    scroll.to = to
    scroll.start()
  }

  function rebound() {
    const y = priv.clamp(view.contentY)
    if (y !== view.contentY) {
      animate(y, reboundDuration)
      priv.rebounding = true
    }
  }

  target: null
  // Wheels come from a "touchpad" device on Wayland, which WheelHandler
  // leaves out by default.
  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

  onWheel: event => {
    if (priv.bottom <= priv.top && view.contentY === priv.top)
      return
    // The wheel stops a flick, and takes over from the animations.
    view.cancelFlick()

    if (event.phase !== Qt.NoScrollPhase || event.angleDelta.y === 0) {
      // A gesture follows the fingers, and bounces back when they leave.
      scroll.stop()
      priv.wanted = priv.logical(view.contentY) - event.pixelDelta.y
      view.contentY = priv.resist(priv.wanted)
      if (event.phase === Qt.ScrollEnd || event.phase === Qt.NoScrollPhase)
        rebound()
      return
    }

    // Notches add up while they scroll, but not to a bounce back.
    const base = scroll.running && !priv.rebounding ? priv.wanted
                                                    : priv.logical(view.contentY)
    const wanted = base - event.angleDelta.y / 120 * 60
    animate(priv.resist(wanted), duration)
    // Keeps on from where the wheel meant to go, past the ends too.
    priv.wanted = wanted
  }

  readonly property NumberAnimation animation: NumberAnimation {
    id: scroll

    target: control.view
    property: "contentY"
    easing.type: Easing.OutCubic
    onFinished: control.rebound()
  }

  // Kept as a property, as a handler has no children.
  readonly property QtObject wheelState: QtObject {
    id: priv

    // Where the wheel takes the view, before resisting past the ends.
    property real wanted: 0
    property bool rebounding: false
    readonly property real top: control.view.originY
    readonly property real bottom: control.view.originY
                                   + Math.max(0, control.view.contentHeight - control.view.height)
    readonly property bool overshoots:
        (control.view.boundsBehavior & Flickable.OvershootBounds) !== 0
    readonly property real most: Math.max(1, control.maximumOvershoot)

    function clamp(y) {
      return Math.max(top, Math.min(bottom, y))
    }

    // Past an end, the view goes less far than the wheel, up to the most.
    function resist(y) {
      if (!overshoots)
        return clamp(y)
      if (y > bottom)
        return bottom + most * (1 - Math.exp(-(y - bottom) / most))
      if (y < top)
        return top - most * (1 - Math.exp(-(top - y) / most))
      return y
    }

    // The way back from resist().
    function logical(y) {
      const back = over => -most * Math.log(1 - Math.min(over, most * 0.999) / most)
      if (y > bottom)
        return bottom + back(y - bottom)
      if (y < top)
        return top - back(top - y)
      return y
    }
  }
}
