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


#include <QAbstractListModel>
#include <QMap>
#include <QObject>
#include <QSet>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QtQmlIntegration/qqmlintegration.h>


class BookmarksListModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString dbFile READ dbFile WRITE setDbFile NOTIFY dbFileChanged FINAL)
    Q_PROPERTY(bool hasAnySelection READ hasAnySelection NOTIFY hasAnySelectionChanged FINAL)
    Q_PROPERTY(bool cutHasSelection READ cutHasSelection NOTIFY cutHasSelectionChanged FINAL)
    Q_PROPERTY(bool vacuumingDatabase READ vacuumingDatabase NOTIFY vacuumingDatabaseChanged FINAL)

public:
    enum Roles {
        IdentifierRole = Qt::UserRole,
        ContainerRole,
        TypeRole,
        UrlRole,
        TitleRole,
        NoteRole,
        CreatedRole,
        ModifiedRole,
        SelectedRole,
        CutRole,
    };

    explicit BookmarksListModel(QObject *parent = nullptr);
    ~BookmarksListModel() override;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString dbFile() const;
    void setDbFile(const QString& path);

    bool hasAnySelection() const;
    bool cutHasSelection() const;
    bool vacuumingDatabase() const;

public slots:
    void fetchContainerItems(QString const &containerId = "0");
    void fetchCurrentContainerItems();

    void search(QString const& searchWord);

    QMap<QString, QVariant> insertBookmark(QMap<QString, QVariant> const& bookmarkData);
    QMap<QString, QVariant> updateBookmark(QMap<QString, QVariant> const& bookmarkData);
    QMap<QString, QVariant> deleteBookmarks(QList<QMap<QString, QVariant>> const& bookmarksData);

    QMap<QString, QVariant> importFrom(QString const& importType, QString const& path);
    QMap<QString, QVariant> exportTo(QString const& path);
    bool vacuum();

    void toggleSelection(int const& index);
    void selectAll();
    void selectNone();
    QList<QMap<QString, QVariant>> getSelectedBookmarks();

    void cutSelections();
    bool cutPaste();

    void copyToClipboard(QString const& text) const;

signals:
    void dbFileChanged();
    void selectionsSizeChanged();
    void hasAnySelectionChanged();
    void cutHasSelectionChanged();
    void vacuumingDatabaseChanged();

private:
    bool loadDb();
    void unloadDb();

    void clearData();
    bool prepareDb();

    QList<QMap<QString, QVariant>> queryDb(QSqlQuery &query);

    void clearSelections();
    void clearCutData();

private:
    QString mDbFile;
    QString dbConnectionName = "BookmarksManager";
    QList<QMap<QString, QVariant>> dbData;
    QString currentContainer = "";
    QSet<int> selectedRows;
    QSet<QString> cutIdentifiers;
    bool mVacuumingDatabase = false;
};
