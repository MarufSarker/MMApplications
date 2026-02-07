/*
 * MMApplications
 * Copyright (C) 2026  Maruf Sarker
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */


#include "utilities.h"

#include <QClipboard>
#include <QFileInfo>
#include <QGuiApplication>
#include <QUrl>


namespace mm
{
namespace qt
{
QString getLocalPathFromUrlLikePath(const QString& urlPath)
{
    if (urlPath.isEmpty())
        return "";

    if (urlPath.startsWith("file://", Qt::CaseInsensitive)) {
        QUrl url = QUrl::fromUserInput(urlPath);

        if (url.isLocalFile())
            return url.toLocalFile();
    }

    QFileInfo info(urlPath);

    if (info.isNativePath()) {
        return urlPath;
    }

    return "";
}


void copyToClipboard(QString const& text)
{
    QClipboard *clipboard = QGuiApplication::clipboard();
    clipboard->setText(text);
}
} // namespace qt
} // namespace mm
