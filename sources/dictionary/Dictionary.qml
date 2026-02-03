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
import QtQuick.Effects
import QtQuick.Layouts
import MMApplications // TODO: is it still required at Qt 6.8+


Rectangle {
    width: parent?.width ?? 0
    height: parent?.height ?? 0
    color: DictionaryColors.background

    DictionaryWordListModel {
        id: dictionaryWordListModel
    }

    ColumnLayout {
        width: parent.width
        height: parent.height
        spacing: 10

        DictionaryHeader {}

        DictionaryWords {}
    }
}
