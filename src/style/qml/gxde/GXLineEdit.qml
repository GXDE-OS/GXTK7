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
import QtQuick.Controls.Gxde

// A text field with an icon button, a clear button and an alert bubble.
TextField {
  id: control

  property bool alert: false

  property bool iconVisible: false
  property alias normalIcon: iconButton.normalSource
  property alias hoverIcon: iconButton.hoverSource
  property alias pressIcon: iconButton.pressSource
  property alias iconSourceSize: iconButton.sourceSize

  property bool clearButtonEnabled: false

  readonly property bool alertMessageVisible: bubble.visible

  signal iconClicked()

  function showAlertMessage(text, duration = 3000) {
    message.text = text
    bubble.place()
    bubble.open()
    hideTimer.stop()
    if (duration > 0) {
      hideTimer.interval = duration
      hideTimer.start()
    }
  }

  function hideAlertMessage() {
    hideTimer.stop()
    bubble.close()
  }

  rightPadding: {
    let padding = 6
    if (iconVisible) {
      padding += iconButton.width
    }

    if (clearButton.visible) {
      padding += clearButton.width + 2
    }

    return padding
  }

  onVisibleChanged: {
    if (!visible) {
      hideAlertMessage()
    }
  }

  background: EditFrame {
    target: control
    alert: control.alert
  }

  ImageButton {
    id: clearButton

    readonly property string prefix: Qt.resolvedUrl("assets/%1/lineedit/input_clear_"
                                                    .arg(GxdePalette.assetDir))

    anchors.right: iconButton.visible ? iconButton.left : parent.right
    anchors.rightMargin: 4
    anchors.verticalCenter: parent.verticalCenter
    visible: control.clearButtonEnabled && control.length > 0 && !control.readOnly
             && control.enabled
    sourceSize: Qt.size(14, 14)
    normalSource: prefix + "normal.svg"
    hoverSource: prefix + "hover.svg"
    pressSource: prefix + "press.svg"
    onClicked: {
      control.clear()
      control.textEdited()
      control.forceActiveFocus()
    }

    HoverHandler {
      cursorShape: Qt.ArrowCursor
    }
  }

  ImageButton {
    id: iconButton

    anchors.right: parent.right
    anchors.rightMargin: 1
    y: 1
    leftPadding: 1
    height: control.height - 2
    visible: control.iconVisible
    onClicked: control.iconClicked()

    HoverHandler {
      cursorShape: Qt.ArrowCursor
    }

    Rectangle {
      y: 1
      width: 1
      height: parent.height - 2
      color: control.alert ? GxdePalette.editAlertBorder : GxdePalette.editSeparator
    }
  }

  Timer {
    id: hideTimer

    onTriggered: bubble.close()
  }

  T.Popup {
    id: bubble

    property bool above: false

    function place() {
      const window = control.Window.window
      if (!window) {
        return
      }

      const frame = window["frameRect"] ?? Qt.rect(0, 0, window.width, window.height)
      const top = control.mapToItem(null, 0, 0).y
      above = top + control.height + implicitHeight > frame.y + frame.height
              && top - implicitHeight >= frame.y
    }

    y: above ? -height : control.height
    implicitWidth: Math.min(arrow.implicitWidth, Math.max(control.width, 120))
    implicitHeight: arrow.implicitHeight
    padding: 0
    focus: false
    closePolicy: T.Popup.NoAutoClose

    contentItem: ArrowRectangle {
      id: arrow

      arrowDirection: bubble.above ? ArrowRectangle.ArrowBottom : ArrowRectangle.ArrowTop
      arrowHeight: 5
      arrowPosition: 15
      backgroundColor: GxdePalette.dark ? "#000000" : "#ffffff"

      contentItem: Text {
        id: message

        wrapMode: Text.Wrap
        font: control.font
        color: GxdePalette.editAlertBorder
      }
    }
  }
}
