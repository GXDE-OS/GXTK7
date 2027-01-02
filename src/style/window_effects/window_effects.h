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

#ifndef SRC_STYLE_WINDOW_EFFECTS_WINDOW_EFFECTS_H_
#define SRC_STYLE_WINDOW_EFFECTS_WINDOW_EFFECTS_H_

#include <QtQmlIntegration/qqmlintegration.h>

#include <QHash>
#include <QObject>
#include <QRect>
#include <QRectF>
#include <QWindow>

namespace gxde {

/**
 * @class WindowEffects
 * @brief Blur behind a window from QML.
 *
 * The underlying work is handled by GXDE Bernese.
 */
class WindowEffects : public QObject {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON

 public:
  /**
   * @brief The constructor.
   * @param parent The optional QObject parent.
   */
  explicit WindowEffects(QObject* parent = nullptr);

  /**
   * @brief Check if blur is supportted.
   * @return True when blur works.
   */
  Q_INVOKABLE bool isBlurSupported() const;  // NOLINT

  /**
   * @brief Do a behind window blue.
   *
   * The areas of setBlurArea() are kept.
   *
   * @note On Wayland, call this again after each show.
   * @param window The window, may be null.
   * @param area Area in logical pixels in the window.
   * @param radius Corner radius of the area in logical pixels.
   * @return True when the blur was sent.
   */
  Q_INVOKABLE bool setBlurBehind(QWindow* window, const QRectF& area,  // NOLINT
                                 int radius);

  /**
   * @brief Blurs what is behind a part of a window, such as a panel.
   *
   * A window can have many such areas, one for each owner, besides the one
   * of setBlurBehind().
   *
   * @note On Wayland, call this again after each show.
   * @note The corners of all the areas of a window are rounded by the
   *       largest of their radii.
   * @param window The window, may be null.
   * @param owner What the area belongs to; it replaces its former area.
   * @param area Area in logical pixels in the window.
   * @param radius Corner radius of the area in logical pixels.
   * @return True when the blur was sent.
   */
  Q_INVOKABLE bool setBlurArea(QWindow* window, QObject* owner,  // NOLINT
                               const QRectF& area, int radius);

  /**
   * @brief Removes the area of an owner set by setBlurArea().
   * @param window The window, may be null.
   * @param owner What the area belongs to.
   * @return True when the change was sent.
   */
  Q_INVOKABLE bool removeBlurArea(QWindow* window, QObject* owner);  // NOLINT

  /**
   * @brief Removes the blur of setBlurBehind() from a window.
   * @param window The window, may be null.
   * @return True when the blur was removed.
   */
  Q_INVOKABLE bool clearBlurBehind(QWindow* window);  // NOLINT

  /**
   * @brief Check if the desktop composites windows.
   *
   * Without a compositor, the transparent parts of a window show black, so
   * client side shadows and rounded corners must not be drawn.
   * @return True on X11 with a compositing manager and on every other
   *         platform.
   */
  Q_INVOKABLE bool hasCompositing() const;  // NOLINT

  /**
   * @brief Asks the Wayland compositor not to draw a title bar.
   *
   * @note Call this again after each show.
   * @param window The window, may be null.
   * @param no_title_bar True to remove the title bar.
   * @return True when the request was sent.
   */
  Q_INVOKABLE bool setNoTitleBar(QWindow* window, bool no_title_bar);  // NOLINT

  /**
   * @brief Sets the corner radius the Wayland compositor draws.
   *
   * Treeland rounds a window that has no title bar only by this radius, and
   * takes 0 for its default, so use 1 for a square window.
   *
   * @note Call this again after each show.
   * @param window The window, may be null.
   * @param radius The radius in logical pixels.
   * @return True when the radius was sent.
   */
  Q_INVOKABLE bool setWindowRadius(QWindow* window, int radius);  // NOLINT

  /**
   * @brief Tells the Wayland compositor that the edges of the window are
   * not part of it, such as the room for a shadow drawn by the window.
   *
   * The compositor then places, snaps, rounds and outlines the window by
   * what is inside them.
   * The window keeps its size, which has the margins in it.
   *
   * @note Call this after the window is shown.
   * @param window The window, may be null.
   * @return True when the margins were set; false off Wayland, or before
   *         the window has a native window.
   */
  Q_INVOKABLE bool setWindowMargins(QWindow* window, int left, int top,  // NOLINT
                                    int right, int bottom);

  /**
   * @brief The radius the compositor rounds window shadows by.
   *
   * Only FlakeWM tells it, on the session bus.
   * @return The radius in logical pixels, or -1 when it is not known.
   */
  Q_INVOKABLE int compositorRadius() const;  // NOLINT

  /**
   * @brief Whether Qt leaves negative insets out of popup windows.
   *
   * Qt does so on Wayland since 6.11.1.  A shadow drawn in the insets is
   * clipped there, and needs room inside the popup instead.
   * @note This checks the Qt version at run time, not at build time.
   * @return True on Wayland with Qt 6.11.1 or later.
   */
  Q_INVOKABLE bool popupIgnoresInsets() const;  // NOLINT

  /**
   * @brief Moves a Wayland popup from where the compositor puts it.
   *
   * On Wayland, a menu opens at the bottom left of its parent item.  Popups
   * that draw a shadow inside the window need moving back by its size.
   * @note Call this before the popup is shown.  Qt before 6.12 ignores it.
   * @param window The popup window, may be null.
   * @param x Offset to the right, in logical pixels.
   * @param y Offset down, in logical pixels.
   */
  Q_INVOKABLE void setPopupOffset(QWindow* window, int x, int y);  // NOLINT

 private:
  struct BlurArea {
    QRect rect;
    int radius = 0;
  };

  // Sends all the areas of a window, or removes the blur without any.
  bool SendBlur(QWindow* window);

  // By the window, and by the owner, which is the window itself for the area
  // of setBlurBehind().
  QHash<QObject*, QHash<QObject*, BlurArea>> blur_areas_;
};

}  // namespace gxde

#endif  // SRC_STYLE_WINDOW_EFFECTS_WINDOW_EFFECTS_H_
