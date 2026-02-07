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


import QtQuick
import QtQuick.Controls
import MMApplications // TODO: remove when Qt 6.8+


Rectangle {
    width: parent?.width ?? 0
    height: parent?.height ?? 0
    radius: 5
    color: Colors.background

    GridView {
        width: parent.width - 10
        height: parent.height - 10
        anchors.centerIn: parent

        cellWidth: {
            let divisor = 6

            if (width <= 140)
                divisor = 1
            else if (width <= 360)
                divisor = 2
            else if (width <= 480)
                divisor = 3
            else if (width <= 768)
                divisor = 4
            else if (width <= 1024)
                divisor = 5

            return width / divisor
        }
        cellHeight: cellWidth * (4 / 3)

        cacheBuffer: (height > 0) ? (height * 2) : 100

        model: ListModel {
            ListElement {
                name: "Dictionary"
                ui: "qrc:/qt/qml/MMApplications/sources/dictionary/Dictionary.qml"
                icon: "qrc:/assets/dictionary/Dictionary.svg"
            }
            ListElement {
                name: "Bookmarks Manager"
                ui: "qrc:/qt/qml/MMApplications/sources/bookmarksmanager/BookmarksManager.qml"
                icon: "qrc:/assets/bookmarksmanager/bookmarks.svg"
            }
        }

        delegate: AppItem {}
    }
}
