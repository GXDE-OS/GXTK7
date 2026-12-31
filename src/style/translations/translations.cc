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

#include <QCoreApplication>
#include <QLocale>
#include <QTranslator>
#include <QWriteLocker>
#include <QtCore/private/qcoreapplication_p.h>

// Q_INIT_RESOURCE does not work inside a namespace.
static void InitTranslationResource() {
  Q_INIT_RESOURCE(gxde_style_plugin_translations);
}

namespace {

// Loads the style's own translations, so that programs need not carry them.
//
// Qt asks the translators from the last one installed to the first.  The style
// is loaded after the program installed its own, so installTranslator() would
// put the style's in front of them.  Appending it instead keeps it the last to
// be asked, and the program can still override any text.
void InstallTranslations() {
  // The program may load the style while this library is still running its
  // static initializers, before the one that registers the translations.
  InitTranslationResource();

  auto* app = QCoreApplication::instance();
  auto* translator = new QTranslator;
  if (!translator->load(QLocale(), QStringLiteral("gxtk7"),
                        QStringLiteral("_"),
                        QStringLiteral(":/gxde/translations"))) {
    delete translator;
    return;
  }

  // The QML engine may load the style in its type loader's thread.
  translator->moveToThread(app->thread());
  auto* app_private =
      static_cast<QCoreApplicationPrivate*>(QObjectPrivate::get(app));
  const QWriteLocker locker(&app_private->translateMutex);
  app_private->translators.append(translator);
}

}  // namespace

// Runs now if there is an application already, as when the QML engine loads
// the style, or else once there is one.
Q_COREAPP_STARTUP_FUNCTION(InstallTranslations)
