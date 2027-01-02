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

#include "src/style/widget_util/widget_util.h"

#include <bernese/window_effects.h>

#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QPoint>
#include <QRect>
#include <QScreen>

// Helper functions for QML: centering windows and checking paths.
namespace gxde {
namespace {

QString ExpandHome(const QString& path) {
  const QString trimmed = path.trimmed();
  if (trimmed == QLatin1String("~") || trimmed.startsWith(QLatin1String("~/"))) {
    return QDir::homePath() + trimmed.mid(1);
  }

  return trimmed;
}

}  // namespace

WidgetUtil::WidgetUtil(QObject* parent) : QObject(parent) {}

bool WidgetUtil::moveToCenter(QWindow* window) const {  // NOLINT
  if (window == nullptr) {
    return false;
  }

  const bool wayland =
      QGuiApplication::platformName().startsWith(QLatin1String("wayland"));
  const QWindow* parent = window->transientParent();
  const QScreen* screen = window->screen();
  QRect area;
  if (parent != nullptr) {
    if (wayland) {
      return false;
    }

    area = parent->geometry();
  } else if (screen != nullptr) {
    area = screen->availableGeometry();
  } else {
    return false;
  }

  const QPoint position(area.x() + (area.width() - window->width()) / 2,
                        area.y() + (area.height() - window->height()) / 2);
  if (wayland) {
    return bernese::window_effects::SetWindowPosition(window, position);
  }

  window->setPosition(position);
  return true;
}

WidgetUtil::FolderState WidgetUtil::checkFolder(  // NOLINT
    const QString& path) const {
  const QString folder = ExpandHome(path);
  if (folder.isEmpty()) {
    return EmptyPath;
  }

  const QFileInfo info(folder);
  if (!info.exists()) {
    return ValidFolder;
  }

  if (!info.isDir()) {
    return InvalidFolder;
  }

  if (!info.isReadable() || !info.isWritable()) {
    return NoPermission;
  }

  return ValidFolder;
}

QString WidgetUtil::localPath(const QUrl& url) const {  // NOLINT
  return url.toLocalFile();
}

QUrl WidgetUtil::folderUrl(const QString& path) const {  // NOLINT
  const QString expanded = ExpandHome(path);
  if (expanded.isEmpty()) {
    return QUrl();
  }

  const QFileInfo info(expanded);
  QString folder = info.absolutePath();
  if (info.isDir()) {
    folder = info.absoluteFilePath();
  }

  if (!QFileInfo(folder).isDir()) {
    return QUrl();
  }

  return QUrl::fromLocalFile(folder);
}

}  // namespace gxde
