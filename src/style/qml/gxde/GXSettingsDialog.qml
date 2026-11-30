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
import QtQuick.Templates as T
import QtQuick.Controls.Gxde

// The settings dialog of the applications, after DTK's DSettingsDialog: the
// groups on the left, and on the right their options, built from the JSON
// layout of DSettings.
//
//   GXSettingsDialog {
//     settings: ({ groups: [{
//       key: "base", name: "Basic",
//       groups: [{
//         key: "view", name: "View",
//         options: [
//           { key: "hidden", type: "checkbox", text: "Show hidden files", default: false },
//           { key: "size", name: "Icon size:", type: "combobox",
//             items: ["Small", "Large"], default: 0 }
//         ]
//       }]
//     }] })
//     backend: Settings { category: "settings" }  // from QtCore
//   }
//
// Options are known by their full keys, such as "base.view.hidden": read one
// with value(), and change it with setValue().  The option types are those
// of DTK: checkbox, lineedit, combobox (items as a list, whose index is the
// value, or as {keys, values}, whose key is), spinbutton and slider (with
// min and max), buttongroup, radiogroup and shortcut (a string, or a
// [modifiers, key] list of numbers in strings).  Any other type takes its
// component from delegates.
//
// Like DSettingsDialog, it is a window of its own, modal to the window it is
// declared in, which open() shows it over.  Dragging the strip at its top
// moves it, and Escape closes it.  The groups and the options scroll by the
// wheel, by dragging, and by flicking, and bounce back at their ends.
Window {
  id: control

  // The layout of the settings, as DSettings reads it from JSON.
  property var settings: ({ groups: [] })
  // Where the values are kept: an object with value(key, default) and
  // setValue(key, value) methods, such as a Settings of QtCore.  Without it,
  // the values live as long as the dialog.  Lists go to it as JSON text, as
  // JavaScript arrays do not pass through QVariant to QSettings.
  property var backend: null
  // The context to translate names and texts in, by qsTranslate().  DTK
  // uses "QObject" without one.
  property string translationContext
  // Components for option types, by type name, which may replace the
  // built-in ones.  Each component gets the properties option, the object of
  // the option in the layout with its full key, and dialog, this dialog.  It
  // is placed after the name of the option, if it has one.
  property var delegates: ({})

  property font font: Qt.application.font

  // The frame, after DAbstractDialog.  Where the compositor draws the frame
  // (see compositorFrame), it draws the shadow and the corners instead.
  property int windowRadius: 8
  property int shadowRadius: 20
  property point shadowOffset: Qt.point(0, 4)
  property color shadowColor: Qt.rgba(0, 0, 0, 0.25)
  // Blurs what is behind the window where the platform can, as DTK dialogs
  // do; the dialog is then 78% opaque.
  property bool enableBlurWindow: true

  readonly property bool blurActive: enableBlurWindow && priv.blurSupported
  readonly property bool compositorFrame: priv.compositorFrame

  // The key of the group or subgroup shown at the top.
  readonly property string currentGroup: priv.currentKey
  readonly property bool dark: GxdeTheme.isDark

  // An option was set to another value.
  signal optionChanged(string key, var value)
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
      priv.compositorFrame = true
    // The compositor draws the corners then, by the radius it is given.
    if (priv.compositorFrame)
      WindowEffects.setWindowRadius(control, control.windowRadius)
    if (blurActive) {
      WindowEffects.setBlurBehind(control, Qt.rect(frame.x, frame.y, frame.width, frame.height),
                                  control.windowRadius)
      priv.blurSent = true
    } else if (priv.blurSent) {
      WindowEffects.clearBlurBehind(control)
      priv.blurSent = false
    }
  }

  // The value of an option, by its full key.
  function value(key) {
    // Bindings that call this depend on the revision, to update with the
    // values.
    return priv.revision >= 0 ? priv.values[key] : undefined
  }

  function defaultValue(key) {
    return priv.options[key]?.default
  }

  function setValue(key, value) {
    if (!(key in priv.options) || JSON.stringify(priv.values[key]) === JSON.stringify(value))
      return
    priv.values[key] = value
    ++priv.revision
    if (backend && typeof backend.setValue === "function")
      backend.setValue(key, isList(value) ? JSON.stringify(Array.from(value)) : value)
    optionChanged(key, value)
  }

  // Puts every option back to its default value.
  function restoreDefaults() {
    for (const key in priv.options)
      setValue(key, priv.options[key].default)
  }

  // Scrolls the options to a group or subgroup, by its key.
  // It glides there, unless animated is false.  The group stays selected
  // on the way, as the titles it passes do not select theirs.
  function scrollToGroup(key, animated = true) {
    const title = priv.titleItem(key)
    if (!title)
      return
    const target = Math.max(0, Math.min(title.y, content.contentHeight - content.height))
    contentScroll.stop()
    priv.currentKey = key
    priv.scrolling = true
    if (!animated || target === content.contentY) {
      content.contentY = target
      priv.scrolling = false
      return
    }
    contentScroll.scrollTo(target, priv.groupScrollDuration)
  }

  // Whether a value is a list.  Lists in the option of a delegate are not
  // JavaScript arrays, as they pass through QVariant.
  function isList(value) {
    return Array.isArray(value)
        || (value !== null && typeof value === "object" && typeof value.length === "number")
  }

  function tr(text) {
    return text ? qsTranslate(translationContext || "QObject", String(text)) : ""
  }

  flags: Qt.Dialog | Qt.FramelessWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
  modality: Qt.WindowModal
  color: "transparent"
  // DSettingsDialog is 680 wide, and takes the size hint of its scroll
  // area, which is at most 24 lines high.
  width: priv.windowWidth
  height: priv.windowHeight
  minimumWidth: priv.windowWidth
  maximumWidth: priv.windowWidth
  minimumHeight: priv.windowHeight
  maximumHeight: priv.windowHeight

  onSettingsChanged: priv.load()
  onBackendChanged: priv.load()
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
  Component.onCompleted: priv.load()

  Shortcut {
    sequences: [StandardKey.Cancel]
    onActivated: control.close()
  }

  QtObject {
    id: priv

    readonly property int closeHeight: 40

    property bool compositorFrame: false
    property bool blurSent: false
    readonly property bool blurSupported: WindowEffects.isBlurSupported()
    // Without a compositor, the room for the shadow would show black.
    readonly property bool decorated: WindowEffects.hasCompositing() && !compositorFrame
    // Under a frame of the compositor the window is clipped round, and the
    // fill keeps its radius so as not to show in the corners before that.
    readonly property int radius: decorated || compositorFrame ? control.windowRadius : 0
    readonly property int shadowExtent: decorated ? Math.max(0, control.shadowRadius) : 0
    readonly property int marginLeft: Math.max(0, shadowExtent - control.shadowOffset.x)
    readonly property int marginRight: Math.max(0, shadowExtent + control.shadowOffset.x)
    readonly property int marginTop: Math.max(0, shadowExtent - control.shadowOffset.y)
    readonly property int marginBottom: Math.max(0, shadowExtent + control.shadowOffset.y)
    readonly property int windowWidth: 680 + marginLeft + marginRight
    readonly property int windowHeight: closeHeight + marginTop + marginBottom
        + Math.round(Math.min(column.height, 24 * fontMetrics.height))

    // {level, key, text} for the navigation.
    property var navigation: []
    // {kind, key, text, option} for the content, in order.
    property var entries: []
    // The options by their full keys.
    property var options: ({})
    property var values: ({})
    property int revision: 0
    property string currentKey
    // While scrollToGroup() moves the content, which must not move the
    // selection.
    property bool scrolling: false
    readonly property int groupScrollDuration: 300

    function load() {
      const navigation = []
      const entries = []
      const options = {}
      for (const group of control.settings?.groups ?? []) {
        if (group.hide)
          continue
        if (navigation.length > 0)
          navigation.push({ level: 0, key: "", text: "" })
        navigation.push({ level: 1, key: group.key, text: control.tr(group.name) })
        entries.push({ kind: "title", key: group.key, text: control.tr(group.name) })

        for (const subgroup of group.groups ?? []) {
          if (subgroup.hide)
            continue
          const subgroupKey = group.key + "." + subgroup.key
          if (subgroup.name) {
            navigation.push({ level: 2, key: subgroupKey, text: control.tr(subgroup.name) })
            entries.push({ kind: "subtitle", key: subgroupKey, text: control.tr(subgroup.name) })
          }
          for (const item of subgroup.options ?? []) {
            if (item.hide)
              continue
            const option = Object.assign({}, item, { key: subgroupKey + "." + item.key })
            options[option.key] = option
            entries.push({ kind: "option", key: option.key, option: option })
          }
          entries.push({ kind: "space", key: "" })
        }
      }

      const values = {}
      for (const key in options) {
        const fallback = options[key].default
        values[key] = control.backend && typeof control.backend.value === "function"
            ? coerce(control.backend.value(key, fallback), fallback)
            : fallback
      }

      priv.options = options
      priv.values = values
      ++priv.revision
      priv.navigation = navigation
      priv.entries = entries
      priv.currentKey = navigation.length > 0 ? navigation[0].key : ""
      content.contentY = 0
    }

    // Values come back from QSettings as strings; give them the type of the
    // default.
    function coerce(value, fallback) {
      if (value === undefined || value === null)
        return fallback
      switch (typeof fallback) {
      case "boolean":
        return typeof value === "string" ? value === "true" : Boolean(value)
      case "number": {
        const number = Number(value)
        return isNaN(number) ? fallback : number
      }
      case "string":
        return String(value)
      }
      if (control.isList(fallback)) {
        if (control.isList(value))
          return Array.from(value)
        const text = String(value).trim()
        if (text.startsWith("[")) {
          try {
            const list = JSON.parse(text)
            if (Array.isArray(list))
              return list
          } catch (error) {
            return fallback
          }
        }
        // As QSettings writes a list of strings.
        return text ? text.split(",").map(item => item.trim()) : []
      }
      return value
    }

    // The rows of the group and subgroup titles, in order.
    function titleRows() {
      const list = []
      for (let i = 0; i < titles.count; ++i) {
        const item = titles.itemAt(i)
        // The delegate is not a type of its own; isTitle is its property.
        if (item && item["isTitle"])  // qmllint disable missing-property
          list.push(item)
      }
      return list
    }

    function titleItem(key) {
      return titleRows().find(item => item["entry"].key === key) ?? null
    }

    // The last title above a line that goes down the view as it scrolls:
    // at the top of the view while it is at the top, and at its bottom at
    // the end, where the last titles can never reach the top.  DTK picks
    // the last title in view once the view is 180 pixels from the end,
    // which is from the start when the options are few.
    function updateCurrent() {
      if (scrolling)
        return
      const list = titleRows()
      if (list.length === 0)
        return
      const most = Math.max(0, content.contentHeight - content.height)
      // Where the content bounces past its ends, as at the ends.
      const top = Math.max(0, Math.min(content.contentY, most))
      // Clear of the bottom edge, so that the title there shows whole.
      const line = top + (most > 0 ? top / most : 0) * Math.max(0, content.height - 20)
      let current = list[0]
      for (const title of list) {
        if (title.y > line)
          break
        current = title
      }
      currentKey = current["entry"].key
    }

    function editorFor(type) {
      return control.delegates[type]
          ?? {
               checkbox: checkBoxEditor,
               lineedit: lineEditEditor,
               combobox: comboBoxEditor,
               shortcut: shortcutEditor,
               spinbutton: spinBoxEditor,
               buttongroup: buttonGroupEditor,
               radiogroup: radioGroupEditor,
               slider: sliderEditor
             }[type]
          ?? unsupportedEditor
    }
  }

  FontMetrics {
    id: fontMetrics

    font: control.font
  }

  // The shadow, cut out under the frame, which may be see-through.
  Item {
    id: shadow

    anchors.fill: parent
    visible: priv.decorated && control.shadowRadius > 0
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
      radius: priv.radius
      blur: control.shadowRadius
      color: control.shadowColor
    }
  }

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
      radius: priv.radius
    }
  }

  Item {
    id: frame

    x: priv.marginLeft
    y: priv.marginTop
    width: control.width - priv.marginLeft - priv.marginRight
    height: control.height - priv.marginTop - priv.marginBottom

    Rectangle {
      anchors.fill: parent
      radius: priv.radius
      // DTK dialogs over a blur are 78% opaque.
      color: control.blurActive ? Qt.alpha(GxdePalette.dialogBackground, 0.78)
                                : GxdePalette.dialogBackground
    }

    Rectangle {
      anchors.fill: parent
      visible: !priv.compositorFrame
      radius: priv.radius
      color: "transparent"
      border.width: 1
      border.color: GxdePalette.dialogBorder
    }

    // Dragging where no control takes the mouse, which is the strip at the
    // top as the views scroll by dragging, moves the window.
    MouseArea {
      property bool moveOnDrag: false

      anchors.fill: parent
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

    // Inside the border, and clear of the rounded corner below.
    SettingsNavigation {
      x: 1
      y: 30
      width: 189
      height: parent.height - y - 8
      font: control.font
      model: priv.navigation
      currentKey: priv.currentKey
      onGroupClicked: key => control.scrollToGroup(key)
    }

    Rectangle {
      x: 190
      y: 1
      width: 1
      height: parent.height - 2
      color: control.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.1)
    }

    TitleBarButton {
      anchors.right: parent.right
      anchors.rightMargin: 1
      anchors.top: parent.top
      anchors.topMargin: 1
      name: "close"
      hasDisabledPicture: false
      onClicked: control.close()
    }

    Flickable {
      id: content

      x: 192
      y: priv.closeHeight
      width: parent.width - x - 1
      height: parent.height - y - 1
      clip: true
      contentWidth: width
      contentHeight: column.height
      // Dragged with the mouse or a finger too, and bounces back at the ends.
      boundsBehavior: Flickable.DragAndOvershootBounds
      onContentYChanged: priv.updateCurrent()
      // A drag takes over from the scrolling of the wheel or of
      // scrollToGroup().
      onMovementStarted: contentScroll.stop()

      T.ScrollBar.vertical: ScrollBar {
        // Clear of the rounded corner.
        bottomPadding: 8
      }

      WheelScroller {
        id: contentScroll

        view: content
        // The wheel takes over from scrollToGroup() by stopping it, after
        // which the selection follows the content again.
        onRunningChanged: {
          if (!running)
            priv.scrolling = false
        }
      }

      Column {
        id: column

        x: 20
        width: content.width - x - 12

        Repeater {
          id: titles

          model: priv.entries

          delegate: Item {
            id: row

            required property var modelData

            readonly property var entry: modelData
            readonly property bool isTitle: entry.kind === "title" || entry.kind === "subtitle"
            readonly property string type: entry.option?.type ?? ""
            // Check boxes and radio groups take the whole row, as in DTK.
            readonly property bool fullRow: (type === "checkbox" || type === "radiogroup")
                                            && !(type in control.delegates)

            width: column.width
            height: {
              switch (entry.kind) {
              case "title": return 20 + 8
              case "subtitle": return 20 + 10
              case "space": return 4
              }
              return Math.max(30, holder.height)
            }

            Component.onCompleted: {
              if (entry.kind === "option") {
                priv.editorFor(type).createObject(holder, {
                  option: entry.option,
                  dialog: control
                })
              }
            }

            Row {
              width: parent.width
              height: 20
              spacing: 10
              visible: row.entry.kind === "title"

              Text {
                id: titleText

                anchors.verticalCenter: parent.verticalCenter
                text: row.entry.text ?? ""
                font.family: control.font.family
                font.pixelSize: 14
                font.weight: 550
                color: GxdePalette.text
              }

              Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - titleText.width - parent.spacing
                height: 1
                color: control.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.1)
              }
            }

            Text {
              height: 20
              visible: row.entry.kind === "subtitle"
              verticalAlignment: Text.AlignVCenter
              text: row.entry.text ?? ""
              font.family: control.font.family
              font.pixelSize: control.font.pixelSize > 0 ? control.font.pixelSize : 13
              font.weight: 520
              color: GxdePalette.text
            }

            // The name of an option, before its editor.
            Text {
              x: 5
              width: 155
              anchors.verticalCenter: parent.verticalCenter
              visible: row.entry.kind === "option" && !row.fullRow && !!row.entry.option.name
              text: visible ? control.tr(row.entry.option.name) : ""
              elide: Text.ElideRight
              font: control.font
              color: GxdePalette.text
            }

            Item {
              id: holder

              x: row.fullRow ? 0 : row.entry.option?.name ? 180 : 5
              anchors.verticalCenter: parent.verticalCenter
              width: childrenRect.width
              height: childrenRect.height
            }
          }
        }

        Item {
          width: 1
          height: 40
        }

        Button {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 310
          height: 36
          highlighted: true
          text: qsTranslate("QObject", "Restore Defaults")
          onClicked: control.restoreDefaults()
        }

        Item {
          width: 1
          height: 40
        }
      }
    }
  }

  Component {
    id: checkBoxEditor

    CheckBox {
      required property var option
      required property var dialog

      height: Math.max(30, implicitHeight)
      text: dialog.tr(option.text)
      checked: dialog.value(option.key) === true
      onToggled: dialog.setValue(option.key, checked)
    }
  }

  Component {
    id: lineEditEditor

    TextField {
      required property var option
      required property var dialog

      width: 240
      height: 24
      text: String(dialog.value(option.key) ?? "")
      onEditingFinished: dialog.setValue(option.key, text)
    }
  }

  Component {
    id: comboBoxEditor

    ComboBox {
      id: comboBox

      required property var option
      required property var dialog

      readonly property var items: option.items ?? []
      // Items as {keys, values} store the key of the choice, and a list
      // stores its index.
      readonly property bool mapped: !dialog.isList(items)
      readonly property var keys: mapped ? (items.keys ?? []) : []

      width: 240
      height: 24
      model: (mapped ? (items.values ?? []) : items).map(item => dialog.tr(item))
      currentIndex: {
        const value = dialog.value(option.key)
        return mapped ? keys.findIndex(key => String(key) === String(value)) : Number(value)
      }
      onActivated: index => dialog.setValue(option.key, mapped ? keys[index] : index)
    }
  }

  Component {
    id: shortcutEditor

    ShortcutEdit {
      required property var option
      required property var dialog

      // A shortcut is kept as text, or as [modifiers, key] in strings.
      readonly property bool listed: dialog.isList(option.default)

      sequence: {
        const value = dialog.value(option.key)
        if (dialog.isList(value))
          return value.length === 2 ? GXKeySequence.text(Number(value[1]), Number(value[0])) : ""
        return String(value ?? "")
      }
      onEdited: (key, modifiers) => {
        dialog.setValue(option.key, listed ? [String(modifiers), String(key)]
                                           : GXKeySequence.text(key, modifiers))
      }
    }
  }

  Component {
    id: spinBoxEditor

    SpinBox {
      required property var option
      required property var dialog

      width: 240
      height: 24
      from: option.min ?? 0
      to: option.max ?? 99
      editable: true
      value: Number(dialog.value(option.key))
      onValueModified: dialog.setValue(option.key, value)
    }
  }

  Component {
    id: buttonGroupEditor

    SettingsButtonGroup {
      required property var option
      required property var dialog

      model: option.items ?? []
      currentIndex: Number(dialog.value(option.key))
      onActivated: index => dialog.setValue(option.key, index)
    }
  }

  Component {
    id: radioGroupEditor

    Column {
      id: radioGroup

      required property var option
      required property var dialog

      topPadding: 4
      bottomPadding: 4

      Repeater {
        model: radioGroup.option.items ?? []

        delegate: RadioButton {
          required property var modelData
          required property int index

          height: 24
          text: radioGroup.dialog.tr(modelData)
          checked: Number(radioGroup.dialog.value(radioGroup.option.key)) === index
          onClicked: radioGroup.dialog.setValue(radioGroup.option.key, index)
        }
      }
    }
  }

  Component {
    id: sliderEditor

    Slider {
      required property var option
      required property var dialog

      width: 240
      height: 24
      from: option.min ?? 0
      to: option.max ?? 100
      stepSize: 1
      snapMode: T.Slider.SnapAlways
      value: Number(dialog.value(option.key))
      onMoved: dialog.setValue(option.key, Math.round(value))
    }
  }

  Component {
    id: unsupportedEditor

    Text {
      required property var option
      required property var dialog

      height: 24
      verticalAlignment: Text.AlignVCenter
      text: "Unsupported option type: " + option.type
      font: dialog.font
      color: GxdePalette.text
    }
  }
}
