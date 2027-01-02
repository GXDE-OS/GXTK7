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

#include <bernese/window_effects.h>

#include <algorithm>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusReply>
#include <QGuiApplication>
#include <QLibraryInfo>
#include <QList>
#include <QMargins>
#include <QRect>
#include <QVersionNumber>
#include <QtGui/qpa/qplatformwindow_p.h>
#include <QPoint>

#include "src/style/window_effects/window_effects.h"

namespace gxde {

WindowEffects::WindowEffects(QObject* parent) : QObject(parent) {}

bool WindowEffects::isBlurSupported() const {  // NOLINT
  return bernese::window_effects::IsBlurBehindSupported();
}

bool WindowEffects::setBlurBehind(QWindow* window,  // NOLINT
                                  const QRectF& area, int radius) {
  return setBlurArea(window, window, area, radius);
}

bool WindowEffects::setBlurArea(QWindow* window, QObject* owner,  // NOLINT
                                const QRectF& area, int radius) {
  if (window == nullptr || owner == nullptr) {
    return false;
  }

  if (!blur_areas_.contains(window)) {
    connect(window, &QObject::destroyed, this,
            [this](QObject* object) { blur_areas_.remove(object); });
  }

  blur_areas_[window][owner] = {area.toAlignedRect(), radius};
  return SendBlur(window);
}

bool WindowEffects::removeBlurArea(QWindow* window,  // NOLINT
                                   QObject* owner) {
  const auto areas = blur_areas_.find(window);
  if (areas == blur_areas_.end() || !areas->remove(owner)) {
    return false;
  }

  return SendBlur(window);
}

bool WindowEffects::SendBlur(QWindow* window) {
  QList<QRect> rects;
  int radius = 0;
  for (const BlurArea& area : blur_areas_.value(window)) {
    rects.append(area.rect);
    radius = std::max(radius, area.radius);
  }

  // No areas would mean the whole window.
  if (rects.isEmpty()) {
    return bernese::window_effects::ClearBlurBehind(window);
  }

  return bernese::window_effects::SetBlurBehind(window, rects, radius);
}

bool WindowEffects::clearBlurBehind(QWindow* window) {  // NOLINT
  return removeBlurArea(window, window);
}

bool WindowEffects::hasCompositing() const {  // NOLINT
  if (QGuiApplication::platformName() != QLatin1String("xcb")) {
    return true;
  }
  return bernese::window_effects::HasCompositingManager();
}

bool WindowEffects::setNoTitleBar(QWindow* window, bool no_title_bar) {  // NOLINT
  return bernese::window_effects::SetNoTitleBar(window, no_title_bar);
}

bool WindowEffects::setWindowRadius(QWindow* window, int radius) {  // NOLINT
  return bernese::window_effects::SetWindowRadius(window, radius);
}

bool WindowEffects::setWindowMargins(QWindow* window, int left,  // NOLINT
                                     int top, int right, int bottom) {
#if QT_CONFIG(wayland)
  if (window == nullptr || window->handle() == nullptr) {
    return false;
  }
  auto* wayland =
      window->nativeInterface<QNativeInterface::Private::QWaylandWindow>();
  if (wayland == nullptr) {
    return false;
  }
  // Qt grows the window by the margins, as for a window that drew none
  // before.  The window here has its room for them already.
  const QRect geometry = window->geometry();
  wayland->setCustomMargins(QMargins(left, top, right, bottom));
  if (window->geometry() != geometry) {
    window->setGeometry(geometry);
  }
  return true;
#else
  Q_UNUSED(window)
  Q_UNUSED(left)
  Q_UNUSED(top)
  Q_UNUSED(right)
  Q_UNUSED(bottom)
  return false;
#endif
}

int WindowEffects::compositorRadius() const {  // NOLINT
  if (!QGuiApplication::platformName().startsWith(QLatin1String("wayland"))) {
    return -1;
  }

  QDBusMessage call = QDBusMessage::createMethodCall(
      QStringLiteral("top.gxde.Wlcom"),
      QStringLiteral("/top/gxde/Wlcom/WindowCorner"),
      QStringLiteral("top.gxde.Wlcom.WindowCorner"),
      QStringLiteral("GetCornerRadius"));
  call.setAutoStartService(false);
  
  // This runs as the window is shown, so do not hold it up for long.
  constexpr int kTimeoutMs = 300;
  const QDBusReply<int> reply =
      QDBusConnection::sessionBus().call(call, QDBus::Block, kTimeoutMs);
  return reply.isValid() ? reply.value() : -1;
}

bool WindowEffects::popupIgnoresInsets() const {  // NOLINT
  return QGuiApplication::platformName().startsWith(QLatin1String("wayland")) &&
         QLibraryInfo::version() >= QVersionNumber(6, 11, 1);
}

void WindowEffects::setPopupOffset(QWindow* window, int x, int y) {  // NOLINT
  if (window != nullptr) {
    window->setProperty("_q_waylandPopupOffset", QPoint(x, y));
  }
}

}  // namespace gxde
