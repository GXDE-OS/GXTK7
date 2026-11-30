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

#include "src/style/key_sequence/key_sequence.h"

#include <QKeySequence>

namespace gxde {

KeySequence::KeySequence(QObject* parent) : QObject(parent) {}

QString KeySequence::text(int key, int modifiers) const {  // NOLINT
  const auto mods = Qt::KeyboardModifiers(modifiers) & Qt::KeyboardModifierMask;
  QString result;
  if (mods != Qt::NoModifier) {
    // A modifier alone reads as "Ctrl+", the prefix of the key.
    result = QKeySequence(mods.toInt()).toString(QKeySequence::PortableText);
  }
  if (key != 0 && key != Qt::Key_unknown && !isModifier(key)) {
    result += QKeySequence(key).toString(QKeySequence::PortableText);
  }
  return result;
}

bool KeySequence::isModifier(int key) const {  // NOLINT
  switch (key) {
    case Qt::Key_Shift:
    case Qt::Key_Control:
    case Qt::Key_Alt:
    case Qt::Key_AltGr:
    case Qt::Key_Meta:
    case Qt::Key_Super_L:
    case Qt::Key_Super_R:
    case Qt::Key_Hyper_L:
    case Qt::Key_Hyper_R:
      return true;
    default:
      return false;
  }
}

}  // namespace gxde
