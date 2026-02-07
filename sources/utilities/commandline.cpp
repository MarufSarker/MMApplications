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


#include "bookmarksmanager/bookmarkslistmodel.h"
#include "bookmarksmanager/bookmarksmanagersettings.h"
#include "dictionary/DictionaryWordListModel.h"

#include <QCommandLineOption>
#include <QCommandLineParser>
#include <QCoreApplication>
#include <QString>
#include <QStringList>
#include <iostream>


bool processCommandLineArguments(int argc, char *argv[])
{
    QCommandLineParser parser;

    parser.addHelpOption();
    parser.addVersionOption();

    // Options

    QCommandLineOption dictionarySearch(QStringList{"ds", "dictionarySearch"});
    dictionarySearch.setDescription("Search Words within Dictionary");
    dictionarySearch.setValueName("word");

    parser.addOption(dictionarySearch);

    QCommandLineOption bookmarksImportType(QStringList{"bmit", "bookmarksImportType"});
    bookmarksImportType.setDescription("Set Bookmarks Import Type. [FIREFOX_SQLITE, MMBOOKMARKS]");
    bookmarksImportType.setValueName("type");

    parser.addOption(bookmarksImportType);

    QCommandLineOption bookmarksImportFile(QStringList{"bmif", "bookmarksImportFile"});
    bookmarksImportFile.setDescription("Set Bookmarks Import File");
    bookmarksImportFile.setValueName("file");

    parser.addOption(bookmarksImportFile);

    // Passed Arguments

    QStringList args;

    for (int i = 0; i < argc; ++i)
        args << QString::fromLocal8Bit(argv[i]);

    // Parse

    parser.parse(args);

    // Process

    if (parser.isSet("help") || parser.isSet("help-all")) {
        parser.showHelp();
        return true;
    }

    if (parser.isSet("version")) {
        parser.showVersion();
        return true;
    }

    bool cliUsed = false;

    if (parser.isSet(dictionarySearch)) {
        QString searchWord = parser.value(dictionarySearch);

        if (!searchWord.isEmpty()) {
            QCoreApplication cliApp(argc, argv);

            DictionaryWordListModel model;
            model.search(searchWord);
            model.cliPrintRows();

            cliApp.quit();
        }

        cliUsed = true;
    }

    if (parser.isSet(bookmarksImportType) && parser.isSet(bookmarksImportFile)) {
        QString importType = parser.value(bookmarksImportType);
        QString importFile = parser.value(bookmarksImportFile);

        if ((importType == "FIREFOX_SQLITE" || importType == "MMBOOKMARKS")
            && (!importFile.isEmpty())) {
            QCoreApplication cliApp(argc, argv);

            BookmarksManagerSettings settings;
            BookmarksListModel model;
            model.setDbFile(settings.dbFile());

            QMap<QString, QVariant> res = model.importFrom(importType, importFile);

            if (res["success"] == true) {
                QString txt = (
                    QString("Bookmarks Imported!")
                    + "\nContainers"
                    + "\nPrevious: " + res["previousContainersCount"].toString()
                    + "\nCurrent: " + res["currentContainersCount"].toString()
                    + "\nDifference: " + res["differenceInContainersCount"].toString()
                    + "\nURLs"
                    + "\nPrevious: " + res["previousURLsCount"].toString()
                    + "\nCurrent: " + res["currentURLsCount"].toString()
                    + "\nDifference: " + res["differenceInURLsCount"].toString()
                );
                std::cout << txt.toStdString() << std::endl;
            } else {
                std::cout << "Error Importing Bookmarks From File!" << std::endl;
            }

            cliApp.quit();
        } else if (importType != "FIREFOX_SQLITE" && importType != "MMBOOKMARKS") {
            std::cout << "Invalid Import Type" << std::endl;
        } else if (importFile.isEmpty()) {
            std::cout << "Invalid Import File" << std::endl;
        }

        cliUsed = true;
    }

    return cliUsed;
}
