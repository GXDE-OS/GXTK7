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

// A dialog in a window of its own, after DTK's DDialog: a title, a message,
// the content, and a full-width row of buttons at the bottom.  It takes the
// properties, signals and methods of Dialog that a dialog of buttons uses,
// so that a Dialog of the style becomes a window by its type alone:
//
//   GXDialog {
//     title: "Delete the file?"
//     text: "It cannot be restored."
//     standardButtons: Dialog.Cancel | Dialog.Ok
//     onAccepted: remove()
//   }
//
// Closing it in any other way than accept(), by Escape, the close button
// (see closeButtonVisible) or the window manager, rejects it.
GXAbstractDialog {
  id: control

  // The content, under the message.
  default property alias dialogContent: column.data
  // The message, after the title.
  property string text
  property alias standardButtons: buttons.standardButtons
  // DDialog has a close button in its corner; here it is off by default.
  property bool closeButtonVisible: false
  // Dialog.Accepted or Dialog.Rejected, once the dialog is done.
  property int result: T.Dialog.Rejected
  readonly property alias buttonBox: buttons

  signal accepted()
  signal rejected()
  // A button of the button row was clicked.
  signal clicked(T.AbstractButton button)

  function accept() {
    done(T.Dialog.Accepted)
  }

  function reject() {
    done(T.Dialog.Rejected)
  }

  function done(result) {
    priv.finished = true
    control.result = result
    if (result === T.Dialog.Accepted)
      accepted()
    else
      rejected()
    close()
  }

  // The button of the row for a standard button, such as Dialog.Ok.
  function standardButton(button) {
    return buttons.standardButton(button)
  }

  frameWidth: Math.max(380, header.implicitWidth, column.implicitWidth + 40,
                       buttons.implicitWidth)
  frameHeight: column.y + column.height + 14 + (buttons.visible ? buttons.height : 0)

  onOpened: priv.finished = false
  onClosed: {
    if (!priv.finished) {
      priv.finished = true
      result = T.Dialog.Rejected
      rejected()
    }
  }

  QtObject {
    id: priv

    property bool finished: true
  }

  Text {
    id: header

    width: parent.width
    visible: control.title !== ""
    height: visible ? implicitHeight : 0
    text: control.title
    elide: Text.ElideRight
    font.family: control.font.family
    font.pixelSize: control.font.pixelSize > 0 ? control.font.pixelSize : 13
    font.weight: Font.Medium
    color: GxdePalette.dialogTitle
    topPadding: 16
    bottomPadding: 2
    leftPadding: 20
    // Clear of the close button.
    rightPadding: control.closeButtonVisible ? 28 : 20
  }

  Column {
    id: column

    x: 20
    y: header.height + (header.visible ? 5 : 14)
    width: parent.width - 40
    spacing: 8

    Text {
      width: Math.min(implicitWidth, 560)
      visible: text !== ""
      text: control.text
      wrapMode: Text.Wrap
      font: control.font
      color: GxdePalette.dialogMessage
    }
  }

  DialogButtonBox {
    id: buttons

    y: parent.height - height
    width: parent.width
    visible: count > 0
    cornerRadius: control.frameRadius
    onAccepted: control.accept()
    onRejected: control.reject()
    onClicked: button => control.clicked(button)
  }

  DialogCloseButton {
    anchors.right: parent.right
    anchors.rightMargin: 1
    anchors.top: parent.top
    anchors.topMargin: 1
    visible: control.closeButtonVisible
    onClicked: control.reject()
  }
}
