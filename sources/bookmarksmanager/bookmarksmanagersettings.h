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


#pragma once


#include <QObject>
#include <QSettings>
#include <QtQmlIntegration/qqmlintegration.h>


class BookmarksManagerSettings : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString dbDirectory READ dbDirectory WRITE setDbDirectory NOTIFY dbDirectoryChanged FINAL)
    Q_PROPERTY(QString dbFile READ dbFile WRITE setDbFile NOTIFY dbFileChanged FINAL)

public:
    explicit BookmarksManagerSettings(QObject *parent = nullptr);

    QString dbDirectory() const;
    void setDbDirectory(const QString& path);

    QString dbFile() const;
    void setDbFile(const QString& path);

public slots:
    void resetDatabaseDirectory();
    void copyToClipboard(QString const& text) const;

signals:
    void dbDirectoryChanged();
    void dbFileChanged();

private:
    QString getLocalPath(const QString& path) const;

private:
    QSettings mSettings;
    const QString mDbFileName = "mm_bookmarks.db";
    QString mDbDirectory;
    QString mDbFile;
    QString mDbDirStandard;

    const QString keyDbDirectory = "bookmarks/directory";
    const QString keyDbFile = "bookmarks/file";
};
