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

#ifndef SRC_STYLE_WIDGET_UTIL_WIDGET_UTIL_H_
#define SRC_STYLE_WIDGET_UTIL_WIDGET_UTIL_H_

#include <QtQmlIntegration/qqmlintegration.h>

#include <QObject>
#include <QString>
#include <QUrl>
#include <QWindow>

namespace gxde {

// Helper functions for QML: centering windows and checking paths.
class WidgetUtil : public QObject {
  Q_OBJECT
  QML_NAMED_ELEMENT(GXWidgetUtil)
  QML_SINGLETON

 public:
  enum FolderState {
    EmptyPath,
    ValidFolder,
    InvalidFolder,
    NoPermission,
  };
  Q_ENUM(FolderState)

  explicit WidgetUtil(QObject* parent = nullptr);

  Q_INVOKABLE bool moveToCenter(QWindow* window) const;  // NOLINT

  Q_INVOKABLE gxde::WidgetUtil::FolderState checkFolder(  // NOLINT
      const QString& path) const;

  Q_INVOKABLE QString localPath(const QUrl& url) const;  // NOLINT

  Q_INVOKABLE QUrl folderUrl(const QString& path) const;  // NOLINT
};

}  // namespace gxde

#endif  // SRC_STYLE_WIDGET_UTIL_WIDGET_UTIL_H_
