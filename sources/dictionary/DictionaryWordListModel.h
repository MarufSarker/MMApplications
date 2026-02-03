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
#include <QList>
#include <QMap>
#include <QObject>
#include <QSqlQuery>
#include <QtQmlIntegration/qqmlintegration.h>


class DictionaryWordListModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles {
        EnRole = Qt::UserRole,
        BnRole,
        EnSynonymsRole,
        BnSynonymsRole,
        BnPronunciationsRole,
        EnLemmaRole,
        ExplanationRole,
        ExampleRole,
        EnSentencesRole,
    };

public:
    explicit DictionaryWordListModel(QObject *parent = nullptr);
    ~DictionaryWordListModel() override;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void cliPrintRows();

public slots:
    void search(QString const &keyword);

signals:

private:
    bool loadDb();
    void unloadDb();
    QList<QMap<QString, QString>> queryDb(QSqlQuery &query);
    void clearData();
    QString extractQrcDbIntoFilesystem() const;

private:
    QList<QMap<QString, QString>> dbData;
    QString dbConnectionName = "Dictionary";
};
