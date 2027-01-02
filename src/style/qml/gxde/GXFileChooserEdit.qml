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
import QtQuick.Dialogs
import QtQuick.Controls.Gxde

// A line edit for the path of a file or a folder, with a button to choose it.
GXLineEdit {
  id: control

  enum FileMode {
    ExistingFile,
    Directory
  }

  property int fileMode: GXFileChooserEdit.ExistingFile
  property list<string> nameFilters
  property string dialogTitle: {
    if (fileMode === GXFileChooserEdit.Directory) {
      return qsTranslate("QObject", "Open folder")
    }

    return ""
  }

  signal fileChosen(string path)
  signal dialogOpened()
  signal dialogClosed(bool accepted)

  function validate(alert = true) {
    if (fileMode !== GXFileChooserEdit.Directory) {
      return text.trim() !== ""
    }

    const state = GXWidgetUtil.checkFolder(text)
    if (!alert) {
      return state === GXWidgetUtil.ValidFolder
    }

    if (state === GXWidgetUtil.InvalidFolder) {
      showAlertMessage(qsTranslate("QObject", "Invalid folder"))
    } else if (state === GXWidgetUtil.NoPermission) {
      showAlertMessage(qsTranslate("QObject",
                                   "You don't have permission to operate this folder"))
    } else {
      hideAlertMessage()
    }

    return state === GXWidgetUtil.ValidFolder
  }

  function openDialog() {
    if (priv.dialog) {
      return
    }

    if (fileMode === GXFileChooserEdit.Directory) {
      priv.dialog = folderDialog.createObject(control)
    } else {
      priv.dialog = fileDialog.createObject(control)
    }

    const folder = GXWidgetUtil.folderUrl(text)
    if (folder.toString()) {
      priv.dialog.currentFolder = folder
    }

    priv.dialog.open()
    dialogOpened()
  }

  readOnly: true
  iconVisible: true
  iconSourceSize: GxdePalette.dark ? Qt.size(0, 0) : Qt.size(20, 20)
  normalIcon: priv.picture("normal")
  hoverIcon: priv.picture("hover")
  pressIcon: priv.picture("press")

  onIconClicked: openDialog()
  onTextEdited: validate()

  QtObject {
    id: priv

    property var dialog: null

    function picture(state) {
      return Qt.resolvedUrl("assets/%1/lineedit/loadfile_%2.%3".arg(GxdePalette.assetDir)
                            .arg(state).arg(GxdePalette.dark ? "png" : "svg"))
    }

    function finish(url) {
      const accepted = url !== null
      dialog.destroy()
      dialog = null
      if (accepted) {
        control.hideAlertMessage()
        control.text = GXWidgetUtil.localPath(url)
        control.fileChosen(control.text)
      }

      control.dialogClosed(accepted)
    }
  }

  Component {
    id: fileDialog

    FileDialog {
      parentWindow: control.Window.window
      title: control.dialogTitle
      nameFilters: control.nameFilters
      onAccepted: priv.finish(selectedFile)
      onRejected: priv.finish(null)
    }
  }

  Component {
    id: folderDialog

    FolderDialog {
      parentWindow: control.Window.window
      title: control.dialogTitle
      onAccepted: priv.finish(selectedFolder)
      onRejected: priv.finish(null)
    }
  }
}
