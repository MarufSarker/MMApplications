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


ApplicationWindow {
    id: applicationWindow
    width: 640
    height: 480
    visible: true
    title: qsTr("MMApplications")
    color: Qt.darker(Colors.background, 1.6)

    StackView {
        id: appsStack
        anchors.fill: parent
        initialItem: "qrc:/qt/qml/MMApplications/sources/appsList/AppsList.qml"

        property var resetToInitialItem: function() {
            appsStack.clear()
            appsStack.push(appsStack.initialItem)
        }
    }

    Component.onCompleted: {
        contentItem.Keys.released.connect(function(event) {
            if (event.key === Qt.Key_Back) {
                event.accepted = true
                if (appsStack && appsStack.depth > 1) {
                    appsStack.pop()
                } else {
                    applicationWindow.close()
                }
            }
        })
    }
}
