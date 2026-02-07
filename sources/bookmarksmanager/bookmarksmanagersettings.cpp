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


#include "bookmarksmanagersettings.h"
#include "utilities/utilities.h"

#include <QDir>
#include <QFileInfo>
#include <QStandardPaths>


BookmarksManagerSettings::BookmarksManagerSettings(QObject *parent)
    : QObject{parent}, mSettings{"mm", "BookmarksManager", parent}, mDbDirStandard{QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation)}
{
    setDbDirectory(mSettings.value(keyDbDirectory).toString());
}


QString BookmarksManagerSettings::dbDirectory() const
{
    return mSettings.value(keyDbDirectory).toString();
}


QString BookmarksManagerSettings::getLocalPath(const QString &path) const
{
    return mm::qt::getLocalPathFromUrlLikePath(path);
}


void BookmarksManagerSettings::setDbDirectory(const QString &path)
{
    QString _path = getLocalPath(path);
    if (_path.isEmpty()) {
        resetDatabaseDirectory();
        return;
    }

    QFileInfo info(_path);
    if (info.exists() && info.isDir() && info.isWritable()) {
        mDbDirectory = _path;
        mDbFile = QDir(_path).filePath(mDbFileName);
        mSettings.setValue(keyDbDirectory, mDbDirectory);
        mSettings.setValue(keyDbFile, mDbFile);
        emit dbFileChanged();
        emit dbDirectoryChanged();
        return;
    }

    resetDatabaseDirectory();
}


QString BookmarksManagerSettings::dbFile() const
{
    return mSettings.value(keyDbFile).toString();
}


void BookmarksManagerSettings::setDbFile(const QString &path)
{
    QString _path = getLocalPath(path);
    if (_path.isEmpty())
        return;

    QFileInfo info(_path);
    if (info.exists() && info.isFile() && info.isWritable()) {
        mDbDirectory = info.absoluteDir().absolutePath();
        mDbFile = info.absoluteFilePath(); // _path;
        mSettings.setValue(keyDbDirectory, mDbDirectory);
        mSettings.setValue(keyDbFile, mDbFile);
        emit dbFileChanged();
        emit dbDirectoryChanged();
        return;
    }
}


void BookmarksManagerSettings::resetDatabaseDirectory()
{
    setDbDirectory(mDbDirStandard);
}


void BookmarksManagerSettings::copyToClipboard(const QString &text) const
{
    mm::qt::copyToClipboard(text);
}
