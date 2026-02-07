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


#include "platform.h"
#include "bookmarksmanagerjni.h"

#include <algorithm>

#ifdef __ANDROID__
    #include <QtCore/private/qandroidextras_p.h>
    #include <jni.h>
#endif


namespace mm
{
namespace qt
{
void initializePlatform()
{
#ifdef __ANDROID__
    initializeAndroidPlatform();
#endif
}


#ifdef __ANDROID__
void initializeAndroidPlatform()
{
    if (!requestUnauthorizedAndroidPermissions())
        qDebug() << "Not All Android Permissions are Authorized";

    registerJNIMethods();
}
#endif


#ifdef __ANDROID__
bool requestUnauthorizedAndroidPermissions()
{
#ifdef __ANDROID__
    QList<QString> permissions ({
        (QNativeInterface::QAndroidApplication::sdkVersion() >= 30)
        ? "android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"
        : "android.permission.WRITE_EXTERNAL_STORAGE",
    });

    QList<bool> results;

    for (auto const& permission : std::as_const(permissions))
    {
        auto res = QtAndroidPrivate::checkPermission(permission).result();
        bool authoried = (res == QtAndroidPrivate::Authorized);

        if (authoried)
        {
            results.append(authoried);
            continue;
        }

        authoried = QtAndroidPrivate::requestPermission(permission).result();
        results.append(authoried);

        qDebug() << "ANDROID PERMISSION:" << permission << "AUTHORIZED:" << authoried;
    }

    return std::all_of(results.constBegin(), results.constEnd(), [](bool v) { return v; });
#else
    return false;
#endif
}
#endif


#ifdef __ANDROID__
void registerJNIMethods()
{
#ifdef __ANDROID__
    const JNINativeMethod methods[] = {
        {
            "jniInsertBookmark",
            "(Ljava/lang/String;Ljava/lang/String;)Z",
            reinterpret_cast<void *>(jniInsertBookmark)
        }
    };

    QJniEnvironment env;
    QString className = "mm/android/applications/BookmarksAdd";

    env.registerNativeMethods(className.toUtf8().constData(),
                              methods, sizeof(methods) / sizeof(methods[0]));
#endif
}
#endif
} // namespace qt
} // namespace mm
