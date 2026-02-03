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


#include "DictionaryWordListModel.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSqlDatabase>
#include <QSqlError>
#include <QSqlRecord>
#include <QStandardPaths>
#include <iostream>


DictionaryWordListModel::DictionaryWordListModel(QObject *parent)
    : QAbstractListModel{parent}
{}


DictionaryWordListModel::~DictionaryWordListModel()
{
    clearData();
    unloadDb();
}


int DictionaryWordListModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return dbData.size();
}


QVariant DictionaryWordListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return {};

    switch (role) {
    case EnRole: {
        return dbData.at(index.row()).value("en", "");
        break;
    }
    case BnRole: {
        return dbData.at(index.row()).value("bn", "");
        break;
    }
    case EnSynonymsRole: {
        return dbData.at(index.row()).value("en_synonyms", "");
        break;
    }
    case BnSynonymsRole: {
        return dbData.at(index.row()).value("bn_synonyms", "");
        break;
    }
    case BnPronunciationsRole: {
        return dbData.at(index.row()).value("bn_pronunciations", "");
        break;
    }
    case EnLemmaRole: {
        return dbData.at(index.row()).value("en_lemma", "");
        break;
    }
    case ExplanationRole: {
        return dbData.at(index.row()).value("explanation", "");
        break;
    }
    case ExampleRole: {
        return dbData.at(index.row()).value("example", "");
        break;
    }
    case EnSentencesRole: {
        return dbData.at(index.row()).value("en_sentences", "");
        break;
    }
    default:
        return {};
    }
}


QHash<int, QByteArray> DictionaryWordListModel::roleNames() const
{
    static QHash<int, QByteArray> const roles {
        {EnRole, "en"},
        {BnRole, "bn"},
        {EnSynonymsRole, "en_synonyms"},
        {BnSynonymsRole, "bn_synonyms"},
        {BnPronunciationsRole, "bn_pronunciations"},
        {EnLemmaRole, "en_lemma"},
        {ExplanationRole, "explanation"},
        {ExampleRole, "example"},
        {EnSentencesRole, "en_sentences"},
    };
    return roles;
}


void DictionaryWordListModel::search(const QString &keyword)
{
    qDebug() << "Searching Word:" << keyword;

    clearData();

    if (!loadDb() || keyword.isEmpty())
        return;

    QSqlDatabase db = QSqlDatabase::database(dbConnectionName);
    QSqlQuery sql(db);

    const QString sqlString = R"(
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_1
WHERE ([bn] = (:bn) OR [en] = (:en))
COLLATE NOCASE
UNION
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_2
WHERE ([bn] = (:bn) OR [en] = (:en))
COLLATE NOCASE
UNION
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_3
WHERE ([bn] = (:bn) OR [en] = (:en))
COLLATE NOCASE
LIMIT 10;
    )";

    const QString sqlLikeString = R"(
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_1
WHERE ([bn] LIKE (:bn) OR [en] LIKE (:en))
COLLATE NOCASE
UNION
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_2
WHERE ([bn] LIKE (:bn) OR [en] LIKE (:en))
COLLATE NOCASE
UNION
SELECT
    COALESCE([en], '') AS [en],
    COALESCE([bn], '') AS [bn],
    COALESCE([en_synonyms], '') AS [en_synonyms],
    COALESCE([bn_synonyms], '') AS [bn_synonyms],
    COALESCE([bn_pronunciations], '') AS [bn_pronunciations],
    COALESCE([en_lemma], '') AS [en_lemma],
    COALESCE([explanation], '') AS [explanation],
    COALESCE([example], '') AS [example],
    COALESCE([en_sentences], '') AS [en_sentences]
FROM
    dictionary_3
WHERE ([bn] LIKE (:bn) OR [en] LIKE (:en))
COLLATE NOCASE
LIMIT 10;
    )";

    // Exact Match
    if (sql.prepare(sqlString)) {
        sql.bindValue(":bn", keyword);
        sql.bindValue(":en", keyword);

        for (const auto &v : queryDb(sql)) {
            if (!dbData.contains(v))
                dbData.append(v);
        }
    }

    // Prefix Words/Query
    if (sql.prepare(sqlLikeString)) {
        sql.bindValue(":bn", keyword + "%");
        sql.bindValue(":en", keyword + "%");

        for (const auto &v : queryDb(sql)) {
            if (!dbData.contains(v))
                dbData.append(v);
        }
    }

    // Postfix Words/Query
    if (sql.prepare(sqlLikeString)) {
        sql.bindValue(":bn", "%" + keyword);
        sql.bindValue(":en", "%" + keyword);

        for (const auto &v : queryDb(sql)) {
            if (!dbData.contains(v))
                dbData.append(v);
        }
    }

    if (keyword.size() >= 2) {
        if (sql.prepare(sqlLikeString)) {
            sql.bindValue(":bn", "%" + keyword + "%");
            sql.bindValue(":en", "%" + keyword + "%");

            for (const auto &v : queryDb(sql)) {
                if (!dbData.contains(v))
                    dbData.append(v);
            }
        }
    }

    beginInsertRows(QModelIndex(), 0, dbData.size() - 1);
    endInsertRows();

    // redundant but resets list-view current index/ui position
    beginResetModel();
    endResetModel();
}


void DictionaryWordListModel::cliPrintRows()
{
    QHash<int, QByteArray> roles = roleNames();
    QMap<int, QByteArray> rolesMap;

    for (auto key : roles.keys())
        rolesMap.insert(key, roles.value(key));

    for (int row = 0; row < rowCount(); ++row) {
        QModelIndex idx = index(row, 0);
        QString str;
        for (auto key : rolesMap.keys()) {
            QVariant v = data(idx, key);
            if (!v.toString().isEmpty())
                str += rolesMap.value(key) + " : " + v.toString() + "\n";
        }
        std::cout << str.toStdString() << "\n";
    }
    std::cout << std::endl;
}


bool DictionaryWordListModel::loadDb()
{
    if (!QSqlDatabase::drivers().contains("QSQLITE"))
        return false;

    QSqlDatabase db;

    if (QSqlDatabase::contains(dbConnectionName)) {
        db = QSqlDatabase::database(dbConnectionName);

        if (db.isOpen() && db.isValid())
            return true;
    }

    QString dbPath = extractQrcDbIntoFilesystem();
    if (dbPath.isEmpty())
        return false;
    qDebug() << "Dictionary Database Path:" << dbPath;

    db = QSqlDatabase::addDatabase("QSQLITE", dbConnectionName);
    db.setConnectOptions("QSQLITE_OPEN_READONLY");
    db.setDatabaseName(dbPath);

    if (!db.open()) {
        qDebug() << db.lastError();
        return false;
    }

    qDebug() << "Dictionary Database Opened";

    return db.isOpen() && db.isValid();
}


void DictionaryWordListModel::unloadDb()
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


QList<QMap<QString, QString>> DictionaryWordListModel::queryDb(QSqlQuery &query)
{
    QList<QMap<QString, QString>> results;

    if (!query.exec()) {
        qDebug() << query.lastError();
        query.finish();
        return results;
    }

    int idxEn = query.record().indexOf("en");
    int idxBn = query.record().indexOf("bn");
    int idxEnSynonyms = query.record().indexOf("en_synonyms");
    int idxBnSynonyms = query.record().indexOf("bn_synonyms");
    int idxBnPronunciations = query.record().indexOf("bn_pronunciations");
    int idxEnLemma = query.record().indexOf("en_lemma");
    int idxExplanation = query.record().indexOf("explanation");
    int idxExample = query.record().indexOf("example");
    int idxEnSentences = query.record().indexOf("en_sentences");

    while (query.next()) {
        QMap<QString, QString> res;
        res.insert("en", query.value(idxEn).toString());
        res.insert("bn", query.value(idxBn).toString());
        res.insert("en_synonyms", query.value(idxEnSynonyms).toString());
        res.insert("bn_synonyms", query.value(idxBnSynonyms).toString());
        res.insert("bn_pronunciations", query.value(idxBnPronunciations).toString());
        res.insert("en_lemma", query.value(idxEnLemma).toString());
        res.insert("explanation", query.value(idxExplanation).toString());
        res.insert("example", query.value(idxExample).toString());
        res.insert("en_sentences", query.value(idxEnSentences).toString());
        results.append(res);
    }

    query.finish();

    return results;
}


void DictionaryWordListModel::clearData()
{
    beginRemoveRows(QModelIndex(), 0, dbData.size() - 1);
    dbData.clear();
    endRemoveRows();
}


QString DictionaryWordListModel::extractQrcDbIntoFilesystem() const
{
    QFile srcPath(":/assets/dictionary/dictionary.sqlite");
    QDir dstDir(QStandardPaths::writableLocation(QStandardPaths::TempLocation));
    QFile dstPath(dstDir.filePath("dictionary.sqlite"));
    QFileInfo dstPathInfo(dstPath);
    QString dstPathString = dstPathInfo.absoluteFilePath();

    dstDir.mkpath(".");

    if (!dstDir.exists())
        return {};

    if (dstPath.exists() && dstPathInfo.lastModified().daysTo(QDateTime::currentDateTime()) < 1)
        return dstPathString;

    if (dstPath.exists() && !dstPath.remove())
        if (dstPath.exists())
            return dstPathString;

    if (!srcPath.copy(dstPathString))
        return {};

    return dstPathString;
}
