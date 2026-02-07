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


#include "bookmarkslistmodel.h"
#include "bookmarkssql.h"
#include "utilities/utilities.h"

#include <QFile>
#include <QSqlError>
#include <QSqlRecord>
#include <stdexcept>


BookmarksListModel::BookmarksListModel(QObject *parent)
    : QAbstractListModel{parent}
{
}


BookmarksListModel::~BookmarksListModel()
{
    clearSelections();
    clearCutData();
    clearData();
    unloadDb();
}


int BookmarksListModel::rowCount(QModelIndex const& parent) const
{
    return parent.isValid() ? 0 : dbData.size();
}


QVariant BookmarksListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return {};

    switch (role) {
    case IdentifierRole: {
        return dbData.at(index.row()).value("identifier", "");
        break;
    }
    case ContainerRole: {
        return dbData.at(index.row()).value("container", "");
        break;
    }
    case TypeRole: {
        return dbData.at(index.row()).value("type", "");
        break;
    }
    case UrlRole: {
        return dbData.at(index.row()).value("url", "");
        break;
    }
    case TitleRole: {
        return dbData.at(index.row()).value("title", "");
        break;
    }
    case NoteRole: {
        return dbData.at(index.row()).value("note", "");
        break;
    }
    case CreatedRole: {
        return dbData.at(index.row()).value("created", "");
        break;
    }
    case ModifiedRole: {
        return dbData.at(index.row()).value("modified", "");
        break;
    }
    case SelectedRole: {
        return dbData.at(index.row()).value("selected", false);
        break;
    }
    case CutRole: {
        return dbData.at(index.row()).value("cut", "");
        break;
    }
    default:
        return {};
    }
}


QHash<int, QByteArray> BookmarksListModel::roleNames() const
{
    static QHash<int, QByteArray> const roles {
        {IdentifierRole, "identifier"},
        {ContainerRole, "container"},
        {TypeRole, "type"},
        {UrlRole, "url"},
        {TitleRole, "title"},
        {NoteRole, "note"},
        {CreatedRole, "created"},
        {ModifiedRole, "modified"},
        {SelectedRole, "selected"},
        {CutRole, "cut"},
    };
    return roles;
}


QString BookmarksListModel::dbFile() const
{
    return mDbFile;
}


void BookmarksListModel::setDbFile(const QString& path)
{
    clearSelections();
    clearCutData();
    clearData();
    unloadDb();

    mDbFile = path;

    prepareDb();

    emit dbFileChanged();

    fetchContainerItems(); // to reload data
}


bool BookmarksListModel::loadDb()
{
    if (!QSqlDatabase::drivers().contains("QSQLITE"))
        return false;

    QSqlDatabase db;

    if (QSqlDatabase::contains(dbConnectionName)) {
        db = QSqlDatabase::database(dbConnectionName);

        if (db.isOpen() && db.isValid())
            return true;
    }

    QString dbPath = mDbFile;
    if (dbPath.isEmpty())
        return false;

    db = QSqlDatabase::addDatabase("QSQLITE", dbConnectionName);
    db.setDatabaseName(dbPath);

    if (!db.open()) {
        qDebug() << db.lastError();
        return false;
    }

    return db.isOpen() && db.isValid();
}


void BookmarksListModel::unloadDb()
{
    // scoping is required.
    // otherwise, removeDatabase would error on db acquisition
    {
        QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
        if (db.isOpen())
            db.close();
    }

    if (!dbConnectionName.isEmpty())
        QSqlDatabase::removeDatabase(dbConnectionName);
}


void BookmarksListModel::clearData()
{
    beginRemoveRows(QModelIndex(), 0, dbData.size() - 1);
    dbData.clear();
    endRemoveRows();
}


bool BookmarksListModel::prepareDb()
{
    if (!loadDb())
        return false;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery sql(db);

    try
    {
        for (auto const& v : mm::bookmarks::sql::versions::create)
        {
            sql.prepare(QString::fromStdString(v));
            sql.exec();
            sql.finish();
        }

        for (auto const& v : mm::bookmarks::sql::bookmarks::create)
        {
            sql.prepare(QString::fromStdString(v));
            sql.exec();
            sql.finish();
        }

        return true;
    }
    catch (std::runtime_error const& e)
    {
        qDebug() << e.what();
    }
    return false;
}


QList<QMap<QString, QVariant>> BookmarksListModel::queryDb(QSqlQuery &query)
{
    QList<QMap<QString, QVariant>> results;

    if (!query.exec()) {
        qDebug() << query.lastError();
        query.finish();
        return results;
    }

    int idxIdentifier = query.record().indexOf("identifier");
    int idxContainer  = query.record().indexOf("container");
    int idxType       = query.record().indexOf("type");
    int idxUrl        = query.record().indexOf("url");
    int idxTitle      = query.record().indexOf("title");
    int idxNote       = query.record().indexOf("note");
    int idxCreated    = query.record().indexOf("created");
    int idxModified   = query.record().indexOf("modified");

    while (query.next()) {
        QMap<QString, QVariant> res;
        res.insert("identifier", query.value(idxIdentifier).toString());
        res.insert("container", query.value(idxContainer).toString());
        res.insert("type", query.value(idxType).toString());
        res.insert("url", query.value(idxUrl).toString());
        res.insert("title", query.value(idxTitle).toString());
        res.insert("note", query.value(idxNote).toString());
        res.insert("created", query.value(idxCreated).toString());
        res.insert("modified", query.value(idxModified).toString());
        res.insert("selected", false);
        res.insert("cut", cutIdentifiers.contains(res.value("identifier").toString()));
        results.append(res);
    }

    query.finish();

    return results;
}


void BookmarksListModel::fetchContainerItems(QString const &containerId)
{
    qDebug() << "Fetching Container:" << containerId;

    clearSelections();
    clearData();

    if (!loadDb() || containerId.isEmpty())
        return;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery sql(db);
    currentContainer = containerId;

    const QString sqlString = R"(
SELECT * FROM (
    SELECT
        [identifier],
        [container],
        [type],
        [url],
        '../' AS [title],
        [note],
        [created],
        [modified]
    FROM mm_bookmarks
    WHERE
        [identifier] == (SELECT [container] FROM mm_bookmarks WHERE [identifier] == (:container))
UNION
    SELECT
        '0' AS [identifier],
        NULL AS [container],
        'CONTAINER' AS [type],
        NULL AS [url],
        '../' AS [title],
        NULL AS [note],
        NULL AS [created],
        NULL AS [modified]
    FROM mm_bookmarks
    WHERE
        [identifier] == (:container) AND [container] == '0'
UNION
    SELECT
        [identifier],
        [container],
        [type],
        [url],
        [title],
        [note],
        [created],
        [modified]
    FROM mm_bookmarks WHERE [container] = (:container)
) ORDER BY CASE WHEN [title] == '../' THEN 0 ELSE 1 END;
    )";

    if (sql.prepare(sqlString)) {
        sql.bindValue(":container", containerId);

        for (const auto &v : queryDb(sql)) {
            if (!dbData.contains(v))
                dbData.append(v);
        }
    }

    beginInsertRows(QModelIndex(), 0, dbData.size() - 1);
    endInsertRows();

    // redundant but resets list-view current index/ui position
    beginResetModel();
    endResetModel();
}


void BookmarksListModel::fetchCurrentContainerItems()
{
    fetchContainerItems(currentContainer.isEmpty() ? "0" : currentContainer);
}


void BookmarksListModel::search(QString const& searchWord)
{
    qDebug() << "Searching Bookmarks For:" << searchWord;

    clearSelections();
    clearData();

    if (!loadDb() || searchWord.isEmpty())
        return;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery query(db);

    const QString sqlString = R"EOF(
SELECT *
FROM mm_bookmarks
WHERE [url] LIKE (:url) OR [title] LIKE (:title)
ORDER BY [title];
    )EOF";

    if (query.prepare(sqlString)) {
        query.bindValue(":url", "%" + searchWord + "%");
        query.bindValue(":title", "%" + searchWord + "%");

        for (const auto &v : queryDb(query)) {
            if (!dbData.contains(v))
                dbData.append(v);
        }
    }

    beginInsertRows(QModelIndex(), 0, dbData.size() - 1);
    endInsertRows();

    // redundant but resets list-view current index/ui position
    beginResetModel();
    endResetModel();
}


QMap<QString, QVariant> BookmarksListModel::insertBookmark(QMap<QString, QVariant> const& bookmarkData)
{
    QMap<QString, QVariant> res;
    res.insert("success", false);
    res.insert("message", "");

    if (!loadDb() || bookmarkData.isEmpty()) {
        return res;
    }

    if (!bookmarkData.contains("type")
        || (bookmarkData.value("type").toString()
            != QString::fromStdString(mm::bookmarks::sql::bookmarks::helpers::type::container)
        && bookmarkData.value("type").toString()
            != QString::fromStdString(mm::bookmarks::sql::bookmarks::helpers::type::url))) {
        return res;
    }

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery query(db);

    QString sqlString = R"EOF(
INSERT INTO mm_bookmarks
    ([container], [type], [url], [title], [note])
VALUES
    (:container, :type, :url, :title, :note);
)EOF";

    if (query.prepare(sqlString)) {
        if (bookmarkData.contains("container") && !bookmarkData.value("container").toString().isEmpty())
            query.bindValue(":container", bookmarkData.value("container"));
        else if (!currentContainer.isEmpty())
            query.bindValue(":container", currentContainer);
        else
            query.bindValue(":container", QString::fromStdString(mm::bookmarks::sql::bookmarks::helpers::defaults::container));

        query.bindValue(":type", bookmarkData.value("type").toString());

        if (bookmarkData.contains("url") && !bookmarkData.value("url").toString().isEmpty())
            query.bindValue(":url", bookmarkData.value("url").toString());

        if (bookmarkData.contains("title") && !bookmarkData.value("title").toString().isEmpty())
            query.bindValue(":title", bookmarkData.value("title").toString());

        if (bookmarkData.contains("note") && !bookmarkData.value("note").toString().isEmpty())
            query.bindValue(":note", bookmarkData.value("note").toString());

        if (!query.exec()) {
            qDebug() << query.lastError() << query.executedQuery() << bookmarkData;
            res["message"] = query.lastError().text();
            query.finish();
            return res;
        }

        query.finish();
        res["success"] = true;

        fetchCurrentContainerItems();

        return res;
    }

    return res;
}


QMap<QString, QVariant> BookmarksListModel::updateBookmark(QMap<QString, QVariant> const& bookmarkData)
{
    QMap<QString, QVariant> res;
    res.insert("success", false);
    res.insert("message", "");

    if (!loadDb() || bookmarkData.isEmpty()) {
        return res;
    }

    const bool identifierExists = (bookmarkData.contains("identifier") && !bookmarkData.value("identifier").toString().isEmpty());
    const bool urlExists = (bookmarkData.contains("url") && !bookmarkData.value("url").toString().isEmpty());
    const bool titleExists = (bookmarkData.contains("title") && !bookmarkData.value("title").toString().isEmpty());
    const bool noteExists = (bookmarkData.contains("note") && !bookmarkData.value("note").toString().isEmpty());

    if (!identifierExists) {
        return res;
    }

    if (!urlExists && !titleExists && !noteExists) {
        return res;
    }

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery query(db);

    QString sqlString = "UPDATE mm_bookmarks SET";

    bool addedSome = false;

    if (urlExists) {
        sqlString += (addedSome ? "," : "") + QString(" [url] = :url");
        addedSome = true;
    }

    if (titleExists) {
        sqlString += (addedSome ? "," : "") + QString(" [title] = :title");
        addedSome = true;
    }

    if (noteExists) {
        sqlString += (addedSome ? "," : "") + QString(" [note] = :note");
        addedSome = true;
    }

    if (!addedSome) {
        return res;
    }

    sqlString += " WHERE [identifier] == :identifier;";

    if (query.prepare(sqlString)) {
        query.bindValue(":identifier", bookmarkData.value("identifier").toString());
        if (urlExists)
            query.bindValue(":url", bookmarkData.value("url").toString());
        if (titleExists)
            query.bindValue(":title", bookmarkData.value("title").toString());
        if (noteExists)
            query.bindValue(":note", bookmarkData.value("note").toString());

        if (!query.exec()) {
            qDebug() << query.lastError() << query.executedQuery() << bookmarkData;
            res["message"] = query.lastError().text();
            query.finish();
            return res;
        }

        query.finish();
        res["success"] = true;

        fetchCurrentContainerItems();

        return res;
    }

    return res;
}


QMap<QString, QVariant> BookmarksListModel::deleteBookmarks(QList<QMap<QString, QVariant>> const& bookmarksData)
{
    QMap<QString, QVariant> res;
    res.insert("success", false);
    res.insert("message", "");

    if (!loadDb() || bookmarksData.isEmpty()) {
        return res;
    }

    bool anyValid = false;

    for (auto const& v : std::as_const(bookmarksData)) {
        const bool identifierExists = (v.contains("identifier") && !v.value("identifier").toString().isEmpty());
        if (identifierExists)
            anyValid = true;
    }

    if (!anyValid) {
        return res;
    }

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery query(db);

    QString sqlString = "DELETE FROM mm_bookmarks WHERE ";
    QMap<QString, QString> bindings;

    for (int i = 0; i < bookmarksData.size(); ++i) {
        const bool identifierExists = (bookmarksData[i].contains("identifier") && !bookmarksData[i].value("identifier").toString().isEmpty());
        if (!identifierExists)
            continue;

        const QString identifier = bookmarksData[i].value("identifier").toString();

        if (i > 0) {
            sqlString += " OR ";
        }

        sqlString += "[identifier] = :identifier" + QString::number(i);

        if (i + 1 == bookmarksData.size()) {
            sqlString += ";";
        }

        bindings[":identifier" + QString::number(i)] = identifier;
    }

    if (query.prepare(sqlString)) {
        for (auto [key, value] : bindings.asKeyValueRange())
            query.bindValue(key, value);

        if (!query.exec()) {
            qDebug() << query.lastError() << query.executedQuery();
            res["message"] = query.lastError().text();
            query.finish();
            return res;
        }

        query.finish();
        res["success"] = true;

        fetchCurrentContainerItems();

        return res;
    }

    return res;
}


void BookmarksListModel::toggleSelection(int const& _index)
{
    QModelIndex idx = this->index(_index, 0);

    if (!idx.isValid())
        return;

    if (_index == 0 && dbData[idx.row()]["title"] == "../") // is a selection bug in brewing?
        return;

    if (selectedRows.contains(idx.row()))
        selectedRows.remove(idx.row());
    else
        selectedRows.insert(idx.row());

    dbData[idx.row()]["selected"] = selectedRows.contains(idx.row());

    emit dataChanged(idx, idx, {SelectedRole});
    emit selectionsSizeChanged();
    emit hasAnySelectionChanged();
}


void BookmarksListModel::selectAll() {
    for (int i = 0; i < this->rowCount(); ++i) {
        QModelIndex idx = this->index(i);
        if (!idx.isValid())
            continue;
        if (i == 0 && dbData[idx.row()]["title"] == "../")
            continue;
        selectedRows.insert(idx.row());
        dbData[idx.row()]["selected"] = selectedRows.contains(idx.row());
    }

    emit dataChanged(this->index(0), this->index(this->rowCount() - 1), {SelectedRole});
    emit selectionsSizeChanged();
    emit hasAnySelectionChanged();
}


void BookmarksListModel::selectNone() {
    for (int i = 0; i < this->rowCount(); ++i) {
        QModelIndex idx = this->index(i);
        if (!idx.isValid())
            continue;
        selectedRows.remove(idx.row());
        dbData[idx.row()]["selected"] = selectedRows.contains(idx.row());
    }

    emit dataChanged(this->index(0), this->index(this->rowCount() - 1), {SelectedRole});
    emit selectionsSizeChanged();
    emit hasAnySelectionChanged();
}


bool BookmarksListModel::hasAnySelection() const
{
    return !selectedRows.isEmpty();
}


QList<QMap<QString, QVariant>> BookmarksListModel::getSelectedBookmarks()
{
    QList<QMap<QString, QVariant>> res;
    for (auto const& v : std::as_const(selectedRows))
    {
        QModelIndex idx = this->index(v);
        if (!idx.isValid())
            continue;
        res.append(dbData[idx.row()]);
    }
    return res;
}


void BookmarksListModel::clearSelections()
{
    for (auto const& v : std::as_const(selectedRows)) {
        toggleSelection(v);
    }
}


void BookmarksListModel::clearCutData() {
    for (int i = 0; i < this->rowCount(); ++i) {
        QModelIndex idx = this->index(i);
        if (!idx.isValid())
            continue;
        dbData[idx.row()]["cut"] = false;
    }
    cutIdentifiers.clear();
    emit dataChanged(this->index(0), this->index(this->rowCount() - 1), {SelectedRole});
    emit cutHasSelectionChanged();
}


void BookmarksListModel::cutSelections()
{
    clearCutData();

    for (auto const& v : std::as_const(selectedRows)) {
        QModelIndex idx = this->index(v);
        if (!idx.isValid())
            continue;
        dbData[idx.row()]["cut"] = true;
        cutIdentifiers.insert(dbData.at(idx.row()).value("identifier").toString());
        emit dataChanged(idx, idx);
        emit cutHasSelectionChanged();
    }

    clearSelections();
}


bool BookmarksListModel::cutHasSelection() const
{
    return !cutIdentifiers.isEmpty();
}


bool BookmarksListModel::cutPaste()
{
    if (cutIdentifiers.isEmpty())
        return false;
    if (currentContainer.isEmpty())
        return false;

    QList<QMap<QString, QString>> bms;

    for (auto const& v : std::as_const(cutIdentifiers))
    {
        QMap<QString, QString> bm;
        bm["identifier"] = v;
        bm["container"] = currentContainer;
        bms.append(bm);
    }

    if (!loadDb() || currentContainer.isEmpty() || bms.isEmpty())
        return false;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery sql(db);
    bool failedAny = false;

    for (auto const& bm : std::as_const(bms))
    {
        if (bm.value("identifier").isEmpty())
            continue;
        if (bm.value("container").isEmpty())
            continue;

        const QString sqlString = "UPDATE mm_bookmarks SET [container] = :container WHERE [identifier] == :identifier";

        if (sql.prepare(sqlString)) {
            sql.bindValue(":container", bm.value("container"));
            sql.bindValue(":identifier", bm.value("identifier"));

            if (!sql.exec()) {
                qDebug() << sql.lastError();
                sql.finish();
                failedAny = true;
            }

            sql.finish();
        }
    }

    cutIdentifiers.clear();

    emit cutHasSelectionChanged();

    fetchCurrentContainerItems();

    return failedAny;
}


QMap<QString, QVariant> BookmarksListModel::importFrom(QString const &importType,
                                                       QString const &importPath)
{
    QMap<QString, QVariant> res;
    res.insert("success", false);
    res.insert("previousContainersCount", 0);
    res.insert("previousURLsCount", 0);
    res.insert("currentContainersCount", 0);
    res.insert("currentURLsCount", 0);
    res.insert("differenceInContainersCount", 0);
    res.insert("differenceInURLsCount", 0);

    static QString const typeFF = "FIREFOX_SQLITE";
    static QString const typeMM = "MMBOOKMARKS";

    if (importType != typeFF && importType != typeMM) {
        return res;
    }

    const QString path = mm::qt::getLocalPathFromUrlLikePath(importPath);

    if (path.isEmpty()) {
        return res;
    }

    if (!loadDb()) {
        return res;
    }

    QList<QString> cleanup;
    QString detach;
    QString attach;
    QList<QString> preparation;
    QList<QString> process;

    if (importType == typeMM) {
        namespace ns = mm::bookmarks::sql::imports::mm_bookmarks;
        for (auto const &v : ns::cleanup)
            cleanup.append(QString::fromStdString(v));
        detach = QString::fromStdString(ns::detach);
        attach = QString::fromStdString(ns::attach);
        for (auto const &v : ns::preparation)
            preparation.append(QString::fromStdString(v));
        for (auto const &v : ns::process)
            process.append(QString::fromStdString(v));
    } else if (importType == typeFF) {
        namespace ns = mm::bookmarks::sql::imports::firefox_places_sqlite;
        for (auto const &v : ns::cleanup)
            cleanup.append(QString::fromStdString(v));
        detach = QString::fromStdString(ns::detach);
        attach = QString::fromStdString(ns::attach);
        for (auto const &v : ns::preparation)
            preparation.append(QString::fromStdString(v));
        for (auto const &v : ns::process)
            process.append(QString::fromStdString(v));
    } else {
        return res;
    }

    static auto _import_cleanup =
        [](QSqlDatabase &_db, QList<QString> const &cl, QString const &dt) {
            // cleanup
            qDebug() << "Import: Cleanup";
            for (auto const &v : cl) {
                QSqlQuery query(_db);
                query.prepare(v);
                if (!query.exec())
                    qDebug() << query.lastError() << query.executedQuery();
                query.finish();
            }

            // detach
            qDebug() << "Import: Detach";
            QSqlQuery query(_db);
            query.prepare(dt);
            if (!query.exec())
                qDebug() << query.lastError() << query.executedQuery();
            query.finish();
        };

    static auto _import_prepare_and_process = [](QSqlDatabase &_db,
                                                 QString const &att,
                                                 QString const &path_,
                                                 QList<QString> const &prep,
                                                 QList<QString> const &proc) {
        // prepare
        QString _att = att.arg(path_);

        qDebug() << "Import: Attach";

        QSqlQuery query(_db);
        query.prepare(_att);

        if (!query.exec())
            qDebug() << query.lastError() << query.executedQuery();

        query.finish();

        qDebug() << "Import: Prepare";

        for (auto const &v : prep) {
            QSqlQuery query(_db);
            query.prepare(v);

            if (!query.exec())
                qDebug() << query.lastError() << query.executedQuery();

            query.finish();
        }

        // process
        qDebug() << "Import: Process";

        for (auto const &v : proc) {
            QSqlQuery query(_db);
            query.prepare(v);
            if (!query.exec())
                qDebug() << query.lastError() << query.executedQuery();

            query.finish();
        }
    };

    static auto _query_type_count = [](QSqlDatabase &_db, QString const &_sql) {
        QSqlQuery query(_db);

        if (!query.prepare(_sql)) {
            qDebug() << query.lastError();
            query.finish();
            return 0;
        }
        if (!query.exec()) {
            qDebug() << query.lastError() << query.executedQuery();
            query.finish();
            return 0;
        }
        int countIdx = query.record().indexOf("COUNT([type])");
        QString count;
        while (query.next())
            count = query.value(countIdx).toString();
        query.finish();
        return count.toInt();
    };

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);

    qDebug() << "Import: Previous Items Count";
    res.insert("previousContainersCount",
               _query_type_count(
                   db, "SELECT COUNT([type]) FROM mm_bookmarks WHERE [type] == 'CONTAINER'"));
    res.insert("previousURLsCount",
               _query_type_count(db,
                                 "SELECT COUNT([type]) FROM mm_bookmarks WHERE [type] == 'URL'"));

    qDebug() << "Import: Starting Importing";
    _import_cleanup(db, cleanup, detach);
    _import_prepare_and_process(db, attach, path, preparation, process);
    _import_cleanup(db, cleanup, detach);

    qDebug() << "Import: Current Items Count";
    res.insert("currentContainersCount",
               _query_type_count(
                   db, "SELECT COUNT([type]) FROM mm_bookmarks WHERE [type] == 'CONTAINER'"));
    res.insert("currentURLsCount",
               _query_type_count(db,
                                 "SELECT COUNT([type]) FROM mm_bookmarks WHERE [type] == 'URL'"));

    res.insert("differenceInContainersCount",
               res.value("currentContainersCount", 0).toInt()
                   - res.value("previousContainersCount", 0).toInt());
    res.insert("differenceInURLsCount",
               res.value("currentURLsCount", 0).toInt() - res.value("previousURLsCount", 0).toInt());

    res.insert("success", true);

    return res;
}


QMap<QString, QVariant> BookmarksListModel::exportTo(QString const& exportPath)
{
    qDebug() << "Export Path:" << exportPath;

    const QString path = mm::qt::getLocalPathFromUrlLikePath(exportPath);

    qDebug() << "Export Local Path:" << path;

    QMap<QString, QVariant> res;
    res.insert("success", false);
    res.insert("message", "");
    res.insert("exportingFile", mDbFile);
    res.insert("exportingFileExists", "");
    res.insert("exportedToDirectory", exportPath);
    res.insert("nativeExportedToDirectory", path);
    res.insert("exportedToFile", "");
    res.insert("exportedToFileAlreadyExists", "");
    res.insert("exportedToFileExistsAfterwards", "");

    if (path.isEmpty()) {
        res.insert("message", "Failed resolving into native filepath.");
        return res;
    }

    unloadDb();

    QString from = mDbFile;
    qDebug() << "Export From:" << from;

    if (!QFile::exists(from))
    {
        qDebug() << "Exporting file does not exists";
        setDbFile(mDbFile);
        res.insert("exportingFileExists", false);
        res.insert("message", "File to be exported does not exists!");
        return res;
    }

    res.insert("exportingFileExists", true);

    QString to = path + "/mm_bookmarks.db";
    qDebug() << "Export To:" << to;

    res.insert("exportedToFile", to);

    if (QFile::exists(to))
    {
        qDebug() << "Exported to file already exists";
        setDbFile(mDbFile);
        res.insert("exportedToFileAlreadyExists", true);
        res.insert("message", "Destination file path already exists!");
        return res;
    }

    res.insert("exportedToFileAlreadyExists", false);

    bool copied = QFile::copy(from, to);
    qDebug() << "Exported:" << copied;

    res.insert("success", copied);
    res.insert("exportedToFileExistsAfterwards", QFile::exists(to));

    setDbFile(mDbFile);

    return res;
}


bool BookmarksListModel::vacuumingDatabase() const
{
    return mVacuumingDatabase;
}


bool BookmarksListModel::vacuum()
{
    if (!loadDb())
        return false;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery query(db);

    mVacuumingDatabase = true;
    emit vacuumingDatabaseChanged();

    if (!query.prepare("VACUUM;")) {
        qDebug() << query.lastError();
        query.finish();

        mVacuumingDatabase = false;
        emit vacuumingDatabaseChanged();

        return false;
    }

    if (!query.exec()) {
        qDebug() << query.lastError() << query.executedQuery();
        query.finish();

        mVacuumingDatabase = false;
        emit vacuumingDatabaseChanged();

        return false;
    }

    mVacuumingDatabase = false;
    emit vacuumingDatabaseChanged();

    query.finish();
    return true;
}

void BookmarksListModel::copyToClipboard(QString const& text) const
{
    mm::qt::copyToClipboard(text);
}
