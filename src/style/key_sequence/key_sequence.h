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

#ifndef SRC_STYLE_KEY_SEQUENCE_KEY_SEQUENCE_H_
#define SRC_STYLE_KEY_SEQUENCE_KEY_SEQUENCE_H_

#include <QtQmlIntegration/qqmlintegration.h>

#include <QObject>
#include <QString>

namespace gxde {

/**
 * @class KeySequence
 * @brief The text of key sequences for QML, which has no QKeySequence.
 */
class KeySequence : public QObject {
  Q_OBJECT
  QML_NAMED_ELEMENT(GXKeySequence)
  QML_SINGLETON

 public:
  /**
   * @brief The constructor.
   * @param parent The optional QObject parent.
   */
  explicit KeySequence(QObject* parent = nullptr);

  /**
   * @brief Returns the text of a key pressed with modifiers.
   *
   * The text is in the portable format of QKeySequence, as DTK's shortcut
   * edit writes it, such as "Ctrl+Shift+N".
   * @param key A Qt::Key, or 0 for none.
   * @param modifiers The Qt::KeyboardModifiers.
   * @return The text, empty when there is neither key nor modifier.
   */
  Q_INVOKABLE QString text(int key, int modifiers) const;  // NOLINT

  /**
   * @brief Checks if a key is a modifier, which alone makes no shortcut.
   * @param key A Qt::Key.
   * @return True for Shift, Control, Alt, Meta and the like.
   */
  Q_INVOKABLE bool isModifier(int key) const;  // NOLINT
};

}  // namespace gxde

#endif  // SRC_STYLE_KEY_SEQUENCE_KEY_SEQUENCE_H_
