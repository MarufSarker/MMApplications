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


Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: Math.max(parent.width * (0.025), (48))
    color: "transparent"
    radius: 10
    visible: parent.visible

    // RectangularShadow {
    //     anchors.fill: parent
    //     blur: 2
    //     color: Qt.darker(parent.color, 2)
    //     offset.x: 3
    //     offset.y: 3
    //     radius: parent.radius
    //     spread: 0
    //     visible: parent.visible
    // }

    // RectangularShadow {
    //     anchors.fill: parent
    //     blur: 2
    //     color: Qt.darker(parent.color, 2)
    //     offset.x: -3
    //     offset.y: -3
    //     radius: parent.radius
    //     spread: 0
    //     visible: parent.visible
    // }

    property string previousWord: ""

    function doWordSearch() {
        if (searchField && bookmarksListModel) {
            let word = searchField.text
            let doSearch = (previousWord !== word)
            doSearch |= (bookmarksListModel.rowCount() > 0 && !word);
            if (doSearch) {
                bookmarksListModel.search(word);
                previousWord = word;
            }
        }
    }

    Rectangle {
        width: parent.width
        height: parent.height
        color: parent.color
        radius: parent.radius

        RowLayout {
            width: parent.width
            height: parent.height
            spacing: 0

            TextField {
                id: searchField

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 10
                Layout.rightMargin: 0
                color: BookmarksColors.textLight
                font.pointSize: 12
                placeholderText: qsTr("Enter Word To Search...")
                placeholderTextColor: Qt.darker(color, 1.6)
                onAccepted: doWordSearch()

                Menu {
                    id: searchFieldContextMenu

                    MenuItem {
                        enabled: searchField.selectedText.length > 0 && (!searchField.readOnly)
                        onTriggered: searchField.cut()
                        text: qsTr("Cut")
                    }

                    MenuItem {
                        enabled: searchField.selectedText.length > 0
                        onTriggered: searchField.copy()
                        text: qsTr("Copy")
                    }

                    MenuItem {
                        enabled: searchField.canPaste
                        onTriggered: searchField.paste()
                        text: qsTr("Paste")
                    }

                    MenuSeparator {}

                    MenuItem {
                        onTriggered: searchField.selectAll()
                        text: qsTr("Select All")
                    }
                }

                TapHandler {
                    acceptedDevices: PointerDevice.Mouse
                    acceptedButtons: Qt.RightButton
                    onTapped: function(eventPoint, button) {
                        searchFieldContextMenu.popup();
                    }
                }

                TapHandler {
                    acceptedDevices: (PointerDevice.TouchScreen
                                        | PointerDevice.TouchPad
                                        | PointerDevice.Stylus
                                        | PointerDevice.Airbrush
                                        | PointerDevice.Puck)
                    onLongPressed: {
                        searchFieldContextMenu.popup();
                    }
                }

                background: Rectangle {
                    border.color: parent.focus ? BookmarksColors.inputBorder : "transparent"
                    border.width: parent.focus ? 1 : 1
                    bottomLeftRadius: 20
                    color: parent.focus ? BookmarksColors.inputBg : Qt.darker(BookmarksColors.inputBg, 1.6)
                    topLeftRadius: 20
                }
            }

            Button {
                Layout.fillHeight: true
                Layout.leftMargin: 0
                Layout.rightMargin: 10
                font.bold: down ? false : true
                font.family: "sans-serif"
                font.letterSpacing: 1
                font.pointSize: 10
                text: qsTr("Search")

                onClicked: {
                    forceActiveFocus()
                    doWordSearch()
                }

                background: Rectangle {
                    border.color: BookmarksColors.buttonBorder
                    border.width: parent.down ? 1 : 0
                    bottomRightRadius: 20
                    color: parent.down ? BookmarksColors.buttonPressed : BookmarksColors.button
                    opacity: parent.enabled ? 1 : 0.3
                    topRightRadius: 20
                }

                contentItem: Text {
                    color: parent.down ? BookmarksColors.textDark : BookmarksColors.textLight
                    font: parent.font
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
