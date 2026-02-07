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


#include "bookmarksmanagerjni.h"
#include "bookmarksmanagersettings.h"
#include "bookmarkslistmodel.h"
#include "bookmarkssql.h"

#ifdef __ANDROID__
    #include <QtCore/private/qandroidextras_p.h>
#endif


#ifdef __ANDROID__
jboolean jniInsertBookmark(JNIEnv *env, jobject thiz, jstring title, jstring url)
{
    Q_UNUSED(env);
    Q_UNUSED(thiz);

    QString _title = QJniObject(title).toString();
    QString _url = QJniObject(url).toString();

    BookmarksManagerSettings settings;
    BookmarksListModel model;
    model.setDbFile(settings.dbFile());

    QMap<QString, QVariant> bookmarkData;
    bookmarkData["type"] = QString::fromStdString(mm::bookmarks::sql::bookmarks::helpers::type::url);
    bookmarkData["url"] = _url;
    bookmarkData["title"] = _title;

    QMap<QString, QVariant> res = model.insertBookmark(bookmarkData);

    return res["success"].toBool();
}
#endif
