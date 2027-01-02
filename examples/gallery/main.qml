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

import QtCore
import QtQuick
import QtQuick.Controls.Gxde
import QtQuick.Layouts

GXMainWindow {
  id: window

  // A 960x700 frame, and the room around it for the shadow.
  width: 1016
  height: 756
  minimumWidth: 800 + frameMarginLeft + frameMarginRight
  minimumHeight: 600 + frameMarginTop + frameMarginBottom
  visible: true
  title: qsTr("GXDE Qt Quick Style Gallery")

  titlebar.iconName: "preferences-desktop-theme"
  // Its own items come first; the window adds the background, "About" and
  // "Quit" after them.
  titlebar.menu: Menu {
    MenuItem {
      text: qsTr("Show Tooltips")
      checkable: true
      checked: true
    }
    MenuItem {
      text: qsTr("Compact Layout")
      checkable: true
    }
    MenuSeparator { }
    Menu {
      title: qsTr("Scheme")
      MenuItem {
        text: qsTr("Light")
        onTriggered: GxdeTheme.isDark = false
      }
      MenuItem {
        text: qsTr("Dark")
        onTriggered: GxdeTheme.isDark = true
      }
    }
    MenuItem {
      text: qsTr("Unavailable")
      enabled: false
    }
    MenuSeparator { }
    MenuItem {
      text: qsTr("Settings")
      onTriggered: settingsDialog.open()
    }
  }
  // A custom item takes the place of the icon and the title, as in DTK2, so
  // it brings them along.
  titlebar.customAlignment: Qt.AlignVCenter
  titlebar.customItem: RowLayout {
    spacing: 8

    GXThemeIcon {
      Layout.leftMargin: 4
      Layout.preferredWidth: 24
      Layout.preferredHeight: 24
      name: window.titlebar.iconName
    }

    Label {
      Layout.fillWidth: true
      text: window.title
      elide: Text.ElideRight
      horizontalAlignment: Text.AlignHCenter
    }

    Label {
      text: qsTr("Dark Mode")
    }

    Switch {
      checked: GxdeTheme.isDark
      onToggled: GxdeTheme.isDark = checked
    }
  }

  aboutDialog.description: qsTr("The controls of the GXDE Qt Quick style, after DTK2.")

  TabBar {
    id: galleryTabs
    width: parent.width

    TabButton {
      text: qsTr("Buttons && Toggles")
    }
    TabButton {
      text: qsTr("Inputs && Sliders")
    }
    TabButton {
      text: qsTr("Containers && Popups")
    }
    TabButton {
      text: qsTr("Files")
    }
    TabButton {
      text: qsTr("Blur && Windows")
    }
  }

  StackLayout {
    anchors.top: galleryTabs.bottom
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 16
    currentIndex: galleryTabs.currentIndex

    Flickable {
      contentWidth: width
      contentHeight: buttonsColumn.implicitHeight
      clip: true

      ScrollBar.vertical: ScrollBar { }

      ColumnLayout {
        id: buttonsColumn
        width: parent.width - 12
        spacing: 16

        GroupBox {
          title: qsTr("Buttons")
          Layout.fillWidth: true

          RowLayout {
            spacing: 10

            Button {
              text: qsTr("Normal")
            }

            Button {
              text: qsTr("Suggested")
              highlighted: true
              onClicked: testDialog.open()
            }

            Button {
              text: qsTr("Flat")
              flat: true
            }

            Button {
              text: qsTr("Disabled")
              enabled: false
            }

            ToolButton {
              text: qsTr("Tool")
            }
          }
        }

        GroupBox {
          title: qsTr("Switches")
          Layout.fillWidth: true

          RowLayout {
            spacing: 24

            Switch {
              text: qsTr("Wi-Fi")
              checked: true
            }

            Switch {
              text: qsTr("Bluetooth")
            }

            Switch {
              text: qsTr("Disabled")
              enabled: false
              checked: true
            }
          }
        }

        GroupBox {
          title: qsTr("Check Boxes & Radio Buttons")
          Layout.fillWidth: true

          RowLayout {
            spacing: 40

            ColumnLayout {
              spacing: 6
              CheckBox {
                text: qsTr("Enable window transparency")
                checked: true
              }
              CheckBox {
                text: qsTr("Enable compositor shadows")
              }
              CheckBox {
                text: qsTr("Partially selected")
                tristate: true
                checkState: Qt.PartiallyChecked
              }
              CheckBox {
                text: qsTr("Disabled")
                enabled: false
                checked: true
              }
            }

            ColumnLayout {
              spacing: 6
              RadioButton {
                text: qsTr("High quality (OpenGL)")
                checked: true
              }
              RadioButton {
                text: qsTr("Balanced")
              }
              RadioButton {
                text: qsTr("Power saver")
              }
              RadioButton {
                text: qsTr("Disabled")
                enabled: false
              }
            }
          }
        }

        GroupBox {
          title: qsTr("Activity & Progress")
          Layout.fillWidth: true

          RowLayout {
            anchors.fill: parent
            spacing: 24

            BusyIndicator {
              running: true
            }

            ColumnLayout {
              spacing: 8
              Layout.fillWidth: true

              Label {
                text: qsTr("Progress: %1%").arg(Math.round(sampleSlider.value * 100))
              }
              ProgressBar {
                Layout.fillWidth: true
                value: sampleSlider.value
              }
              ProgressBar {
                Layout.fillWidth: true
                indeterminate: true
              }
            }
          }
        }
      }
    }

    Flickable {
      contentWidth: width
      contentHeight: inputsColumn.implicitHeight
      clip: true

      ScrollBar.vertical: ScrollBar { }

      ColumnLayout {
        id: inputsColumn
        width: parent.width - 12
        spacing: 16

        GroupBox {
          title: qsTr("Text Inputs")
          Layout.fillWidth: true

          ColumnLayout {
            anchors.fill: parent
            spacing: 10

            TextField {
              Layout.fillWidth: true
              placeholderText: qsTr("Search keyword or user name")
            }

            TextField {
              Layout.fillWidth: true
              text: qsTr("Read-only system configuration")
              readOnly: true
            }

            TextField {
              Layout.fillWidth: true
              text: qsTr("Disabled")
              enabled: false
            }

            TextArea {
              Layout.fillWidth: true
              Layout.preferredHeight: 80
              placeholderText: qsTr("Multi-line description or notes")
            }
          }
        }

        GroupBox {
          title: qsTr("Line Edits")
          Layout.fillWidth: true

          ColumnLayout {
            anchors.fill: parent
            spacing: 10

            GXLineEdit {
              Layout.fillWidth: true
              clearButtonEnabled: true
              placeholderText: qsTr("A file name; try typing a slash")
              onTextEdited: {
                alert = text.includes("/")
                if (alert) {
                  showAlertMessage(qsTr("A file name cannot have a slash"))
                } else {
                  hideAlertMessage()
                }
              }
            }

            GXFileChooserEdit {
              Layout.fillWidth: true
              placeholderText: qsTr("Choose a file")
            }

            GXFileChooserEdit {
              Layout.fillWidth: true
              fileMode: GXFileChooserEdit.Directory
              readOnly: false
              placeholderText: qsTr("Choose a folder, or type its path; try /root")
            }
          }
        }

        GroupBox {
          title: qsTr("Sliders & Value Controls")
          Layout.fillWidth: true

          GridLayout {
            anchors.fill: parent
            columns: 3
            columnSpacing: 12
            rowSpacing: 12

            Label {
              text: qsTr("Volume:")
            }
            Slider {
              id: sampleSlider
              Layout.fillWidth: true
              value: 0.65
            }
            Label {
              text: Math.round(sampleSlider.value * 100) + "%"
              Layout.preferredWidth: 40
            }

            Label {
              text: qsTr("Disabled:")
            }
            Slider {
              Layout.fillWidth: true
              value: 0.3
              enabled: false
            }
            Item { }

            Label {
              text: qsTr("Desktop scale:")
            }
            RowLayout {
              spacing: 12
              Layout.columnSpan: 2

              ComboBox {
                model: ["100%", "125%", "150%", "175%", "200%"]
              }

              ComboBox {
                editable: true
                model: ["Custom", "Large", "Small"]
              }

              SpinBox {
                from: 0
                to: 100
                value: 50
                editable: true
              }
            }
          }
        }
      }
    }

    RowLayout {
      spacing: 16

      Frame {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ColumnLayout {
          anchors.fill: parent
          spacing: 8

          Label {
            text: qsTr("Frame")
            font.weight: Font.Medium
          }

          Label {
            text: qsTr("A DFrame-style panel: a 6px rounded outline around the content.")
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            color: GxdePalette.textDisabled
          }

          RowLayout {
            spacing: 12

            ImageButton {
              id: imageButton
              checkable: true
              normalSource: "qrc:/qt-project.org/imports/QtQuick/Controls/Gxde/assets/light/checkbox/radio_unchecked.png"
              hoverSource: "qrc:/qt-project.org/imports/QtQuick/Controls/Gxde/assets/light/checkbox/radio_unchecked_hover.png"
              pressSource: "qrc:/qt-project.org/imports/QtQuick/Controls/Gxde/assets/light/checkbox/radio_unchecked_press.png"
              checkedSource: "qrc:/qt-project.org/imports/QtQuick/Controls/Gxde/assets/light/checkbox/radio_checked.png"
            }

            Avatar {
              Layout.preferredWidth: 40
              Layout.preferredHeight: 40
              source: "qrc:/qt-project.org/imports/QtQuick/Controls/Gxde/assets/light/checkbox/radio_checked.png"
              onClicked: selected = !selected
            }

            ArrowRectangle {
              arrowDirection: ArrowRectangle.ArrowLeft
              contentItem: Label {
                text: imageButton.checked ? qsTr("Image button: checked")
                                          : qsTr("Image button: click me")
              }
            }

            ArrowRectangle {
              arrowDirection: ArrowRectangle.ArrowBottom
              backgroundColor: Qt.rgba(0, 0, 0, 0.8)
              borderWidth: 0
              contentItem: Label {
                text: qsTr("Dark bubble")
                color: "#ffffff"
              }
            }
          }

          Item { Layout.fillHeight: true }

          RowLayout {
            spacing: 10

            Button {
              text: qsTr("Open Dialog")
              highlighted: true
              onClicked: testDialog.open()
            }

            Button {
              text: qsTr("Open Settings")
              onClicked: settingsDialog.open()
            }

            Button {
              text: qsTr("Open Tabbed Window")
              onClicked: {
                tabbedWindow.show()
                tabbedWindow.requestActivate()
              }
            }

            Button {
              id: tipButton
              text: qsTr("Hover Me")
              ToolTip.visible: hovered
              ToolTip.text: qsTr("A plain white dstyle tooltip")
            }
          }
        }
      }

      Pane {
        Layout.preferredWidth: 260
        Layout.fillHeight: true
        padding: 0

        ListView {
          anchors.fill: parent
          clip: true
          model: [qsTr("Display"), qsTr("Network"), qsTr("Sound"), qsTr("Personalization"),
              qsTr("Power"), qsTr("Mouse"), qsTr("Keyboard"), qsTr("Date and Time"),
              qsTr("Accounts"), qsTr("Updates"), qsTr("System Info")]
          currentIndex: 0

          delegate: ItemDelegate {
            required property string modelData
            required property int index

            width: ListView.view.width
            text: modelData
            highlighted: ListView.isCurrentItem
            onClicked: ListView.view.currentIndex = index
          }

          ScrollBar.vertical: ScrollBar { }
        }
      }
    }

    // DFM's tool bar, side bar and file list.
    ColumnLayout {
      spacing: 8

      RowLayout {
        spacing: 8

        RadioButton {
          text: qsTr("Icons")
          checked: toolBar.viewMode === GXFileView.IconMode
          onClicked: toolBar.viewMode = GXFileView.IconMode
        }
        RadioButton {
          text: qsTr("List")
          checked: toolBar.viewMode === GXFileView.ListMode
          onClicked: toolBar.viewMode = GXFileView.ListMode
        }
        RadioButton {
          text: qsTr("Extend")
          checked: toolBar.viewMode === GXFileView.ExtendMode
          onClicked: toolBar.viewMode = GXFileView.ExtendMode
        }
        CheckBox {
          text: qsTr("Hidden files")
          checked: fileView.model.showHidden
          onToggled: fileView.model.showHidden = checked
        }
        Slider {
          Layout.preferredWidth: 140
          enabled: fileView.viewMode === GXFileView.IconMode
          from: 0
          to: fileView.iconSizes.length - 1
          stepSize: 1
          snapMode: Slider.SnapAlways
          value: fileView.iconSizeLevel
          onMoved: fileView.iconSizeLevel = value
        }
        Label {
          Layout.fillWidth: true
          text: fileView.selectedPaths.length > 0
                ? qsTr("%n selected", "", fileView.selectedPaths.length)
                : qsTr("%n items", "", fileView.count)
          horizontalAlignment: Text.AlignRight
        }
      }

      Frame {
        Layout.fillWidth: true
        Layout.fillHeight: true
        padding: 0

        ColumnLayout {
          anchors.fill: parent
          spacing: 0

          GXFileToolBar {
            id: toolBar

            Layout.fillWidth: true
            folder: fileView.folder
            newTabButtonVisible: true
            onFolderRequested: url => fileView.folder = url
          }

          RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            GXSideBar {
              id: sideBar

              visible: toolBar.sideBarVisible
              Layout.preferredWidth: 180
              Layout.fillHeight: true
              currentUrl: fileView.folder
              onActivated: entry => {
                if (String(entry.url).startsWith("file:"))
                  fileView.folder = entry.url
              }
            }

            GXFileView {
              id: fileView

              Layout.fillWidth: true
              Layout.fillHeight: true
              clip: true
              viewMode: toolBar.viewMode
              folder: sideBar.defaultModel[0].url
              onActivated: file => {
                if (!file.isDir)
                  Qt.openUrlExternally(file.fileUrl)
              }
            }
          }
        }
      }
    }

    ColumnLayout {
      spacing: 12
      Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true

        Flickable {
          id: blurPage

          anchors.fill: parent
          contentWidth: width
          contentHeight: stripes.height

          Column {
            id: stripes

            width: blurPage.width

            Repeater {
              model: 40

              delegate: Rectangle {
                id: stripe

                required property int index

                width: stripes.width
                height: 32
                color: Qt.hsla((index * 0.07) % 1, 0.65, 0.6, 1)

                Label {
                  anchors.centerIn: parent
                  text: qsTr("Scroll me under the bar: line %1").arg(stripe.index + 1)
                  color: "#ffffff"
                }
              }
            }
          }
        }

        GXBlurEffectWidget {
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          height: 60
          sourceItem: blurPage
          radius: blurRadius.value

          RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            Label {
              text: qsTr("Blur radius")
            }

            Slider {
              id: blurRadius
              Layout.fillWidth: true
              from: 0
              to: 64
              value: 20
            }

            Button {
              text: qsTr("Show Message")
              onClicked: {
                blurMessage.visible = true
                blurMessageTimer.restart()
              }
            }
          }
        }

        GXBlurEffectWidget {
          id: blurMessage

          x: 20
          y: 20
          width: blurMessageText.implicitWidth + 28
          height: 30
          visible: false
          sourceItem: blurPage
          blurRectRadius: 4

          Label {
            id: blurMessageText
            anchors.centerIn: parent
            text: qsTr("Screenshot saved")
          }

          Timer {
            id: blurMessageTimer
            interval: 2000
            onTriggered: blurMessage.visible = false
          }
        }
      }

      RowLayout {
        spacing: 10

        Button {
          text: qsTr("Plain Window")
          onClicked: {
            plainWindow.show()
            GXWidgetUtil.moveToCenter(plainWindow)
          }
        }

        Button {
          text: qsTr("Blur Behind")
          onClicked: {
            blurWindow.show()
            GXWidgetUtil.moveToCenter(blurWindow)
          }
        }
      }
    }
  }

  // The settings dialog, with one option of each kind.  The values are kept
  // in the settings file of the gallery.
  GXTabbedWindow {
    id: tabbedWindow

    width: 856
    height: 696
    minimumWidth: 560 + frameMarginLeft + frameMarginRight
    minimumHeight: 480 + frameMarginTop + frameMarginBottom
    title: qsTr("Tabbed Window")
    titlebar.iconName: "preferences-desktop-wallpaper"
    maximizable: maximizableSwitch.checked
    quitActionVisible: false

    Page {
      title: qsTr("Wallpaper")

      RowLayout {
        anchors.centerIn: parent
        spacing: 8

        Label {
          text: qsTr("Can be maximized")
        }

        Switch {
          id: maximizableSwitch
        }
      }
    }

    Page {
      title: qsTr("Lock Screen")

      Label {
        anchors.centerIn: parent
        text: qsTr("The pages slide along with the tabs.")
      }
    }

    Page {
      title: qsTr("Screensaver")

      BusyIndicator {
        anchors.centerIn: parent
      }
    }
  }

  Component {
    id: colorEditor

    Row {
      id: colorRow

      required property var option
      required property var dialog

      height: 24
      spacing: 8

      Repeater {
        model: ["#2ca7f8", "#ff8f00", "#e5484d", "#46a758"]

        delegate: Rectangle {
          id: swatch

          required property string modelData

          anchors.verticalCenter: parent.verticalCenter
          width: 20
          height: 20
          radius: 10
          color: modelData
          border.width: colorRow.dialog.value(colorRow.option.key) === modelData ? 3 : 0
          border.color: GxdePalette.text

          TapHandler {
            onTapped: colorRow.dialog.setValue(colorRow.option.key, swatch.modelData)
          }
        }
      }
    }
  }

  // A plain window in the frame of DTK's DPlatformWindowHandle.
  Window {
    id: plainWindow

    width: 360 + handle.frameMarginLeft + handle.frameMarginRight
    height: 220 + handle.frameMarginTop + handle.frameMarginBottom
    title: qsTr("Plain Window")

    GXPlatformWindowHandle {
      id: handle

      windowRadius: 8

      GXWindowCloseButton {
        anchors.right: parent.right
        onClicked: plainWindow.close()
      }

      Label {
        anchors.centerIn: parent
        width: parent.width - 40
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: qsTr("A plain Window with a GXPlatformWindowHandle.\nDrag it anywhere, or resize it at its edges.")
      }
    }
  }

  // See-through, so that the desktop blurs what is behind it.
  Window {
    id: blurWindow

    width: 320
    height: 160
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"
    title: qsTr("Blur Behind")

    GXBlurEffectWidget {
      anchors.fill: parent
      blendMode: GXBlurEffectWidget.BehindWindowBlend
      blurRectRadius: 8

      DragHandler {
        target: null
        onActiveChanged: {
          if (active) {
            blurWindow.startSystemMove()
          }
        }
      }

      GXWindowCloseButton {
        anchors.right: parent.right
        onClicked: blurWindow.close()
      }

      Label {
        anchors.centerIn: parent
        text: qsTr("The desktop blurs what is behind")
      }
    }
  }

  GXSettingsDialog {
    id: settingsDialog

    Component.onCompleted: widgetFactory.registerWidget("color", colorEditor)

    backend: Settings {
      category: "settings"
    }
    settings: ({ groups: [
      { key: "base", name: qsTr("Basic"), groups: [
        { key: "open_action", name: qsTr("Open behavior"), options: [
          { key: "new_window", type: "checkbox", default: false,
            text: qsTr("Always open folder in new window") },
          { key: "open_file", name: qsTr("Open file:"), type: "combobox", default: 1,
            items: [qsTr("Click"), qsTr("Double click")] }
        ]},
        { key: "view", name: qsTr("View"), options: [
          { key: "mode", name: qsTr("Default view:"), type: "combobox", default: "icon",
            items: { keys: ["icon", "list"], values: [qsTr("Icon"), qsTr("List")] } },
          { key: "icon_size", name: qsTr("Icon size:"), type: "slider", min: 0, max: 4, default: 1 },
          { key: "save_to", name: qsTr("Save to:"), type: "selectableEdit", default: "~/Pictures" },
          { key: "color", name: qsTr("Color:"), type: "color", default: "#2ca7f8" },
          { key: "columns", name: qsTr("Columns:"), type: "spinbutton", min: 1, max: 12, default: 4 },
          { key: "align", name: qsTr("Alignment:"), type: "buttongroup", items: ["L", "C", "R"], default: 0 }
        ]}
      ]},
      { key: "advance", name: qsTr("Advanced"), groups: [
        { key: "shortcuts", name: qsTr("Shortcuts"), options: [
          { key: "new_window", name: qsTr("New window:"), type: "shortcut", default: "Ctrl+N" },
          { key: "search", name: qsTr("Search:"), type: "shortcut", default: "Ctrl+F" }
        ]},
        { key: "terminal", name: qsTr("Terminal"), options: [
          { key: "command", name: qsTr("Command:"), type: "lineedit", default: "gxde-terminal" },
          { key: "exit", type: "radiogroup", default: 0,
            items: [qsTr("Minimize to tray"), qsTr("Exit")] }
        ]}
      ]}
    ]})
  }

  GXDialog {
    id: testDialog
    title: qsTr("GXDE Style")
    text: qsTr("Dialogs follow DDialog: a rounded panel and a full-width row of action buttons.")
    standardButtons: Dialog.Cancel | Dialog.Ok
  }
}
