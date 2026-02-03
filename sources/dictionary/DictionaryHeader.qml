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
    property string previousWord: ""

    function doWordSearch() {
        if (searchField && dictionaryWordListModel) {
            let word = searchField.text

            let doSearch = (previousWord !== word)
            doSearch |= (dictionaryWordListModel.rowCount() > 0 && !word)

            if (doSearch) {
                dictionaryWordListModel.search(word)
                previousWord = word
            }
        }
    }

    Layout.fillWidth: true
    Layout.preferredHeight: Math.max(parent.width * (0.025 + 0.025), (40 + 48 + 5))
    color: DictionaryColors.header
    radius: 10
    topLeftRadius: 0
    topRightRadius: 0

    // TODO: Qt 6.9+
    // RectangularShadow {
    //     anchors.fill: parent
    //     blur: 2
    //     color: Qt.darker(parent.color, 1.6)
    //     offset.x: 3
    //     offset.y: 3
    //     radius: parent.radius
    //     spread: 0
    // }
    Rectangle {
        width: parent.width + 5
        height: parent.height + 5
        anchors.centerIn: parent
        radius: parent.radius
        x: parent.x - 3
        y: parent.y - 3
        z: parent.z - 1
        color: Qt.darker(parent.color, 1.6)
    }

    Rectangle {
        width: parent.width
        height: parent.height
        color: parent.color
        radius: parent.radius

        ColumnLayout {
            width: parent.width
            spacing: 0

            // Header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(parent.width * 0.022, 42)
                color: "transparent"

                RowLayout {
                    width: parent.width
                    height: parent.height
                    spacing: 0

                    Image {
                        Layout.preferredWidth: height
                        Layout.fillHeight: true
                        Layout.leftMargin: 5
                        fillMode: Image.PreserveAspectFit
                        source: "qrc:/assets/dictionary/Dictionary.svg"
                    }

                    Image {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.leftMargin: 1
                        Layout.rightMargin: 1
                        fillMode: Image.PreserveAspectFit
                        source: "qrc:/assets/dictionary/Dictionary_Horizontal.svg"
                    }

                    Button {
                        implicitWidth: parent.height
                        Layout.fillHeight: true
                        Layout.rightMargin: 5
                        font.bold: true
                        font.family: "sans-serif"
                        onClicked: dictionaryTopHeaderMenu.popup()
                        text: (pressed || dictionaryTopHeaderMenu.visible) ? "-" : ":" // ┄⋮

                        background: Rectangle {
                            color: parent.pressed ? DictionaryColors.buttonPressed : "transparent"
                            opacity: parent.enabled ? 1 : 0.3
                            radius: 5
                        }

                        contentItem: Text {
                            color: DictionaryColors.textLight
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: parent.text
                        }

                        Menu {
                            id: dictionaryTopHeaderMenu

                            MenuItem {
                                text: qsTr("Close")
                                enabled: appsStack ? true : false
                                onTriggered: appsStack?.resetToInitialItem()
                            }

                            MenuItem {
                                text: qsTr("Exit")
                                onTriggered: Qt.quit()
                            }
                        }
                    }
                }
            }

            // Search
            Rectangle {
                Layout.bottomMargin: 5
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(parent.width * 0.025, 48)
                color: "transparent"

                RowLayout {
                    width: parent.width
                    height: parent.height
                    spacing: 0

                    TextField {
                        id: searchField

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.topMargin: 2
                        Layout.rightMargin: 0
                        Layout.bottomMargin: 5
                        Layout.leftMargin: 10
                        color: DictionaryColors.textLight
                        font.pointSize: 12
                        placeholderText: qsTr("Enter Word To Search...")
                        placeholderTextColor: Qt.darker(color, 1.6)
                        onAccepted: doWordSearch()

                        background: Rectangle {
                            border.color: parent.focus ? DictionaryColors.inputBorder : "transparent"
                            border.width: parent.focus ? 1 : 1
                            color: parent.focus ? DictionaryColors.inputBg : Qt.darker(DictionaryColors.inputBg, 1.6)
                            topLeftRadius: 20
                            bottomLeftRadius: 20
                        }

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
                                searchFieldContextMenu.popup()
                            }
                        }

                        TapHandler {
                            acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                            onLongPressed: {
                                searchFieldContextMenu.popup()
                            }
                        }
                    }

                    Button {
                        Layout.fillHeight: true
                        Layout.topMargin: 2
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 5
                        Layout.leftMargin: 0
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
                            border.color: DictionaryColors.buttonBorder
                            border.width: parent.down ? 1 : 0
                            color: parent.down ? DictionaryColors.buttonPressed : DictionaryColors.button
                            opacity: parent.enabled ? 1 : 0.3
                            topRightRadius: 20
                            bottomRightRadius: 20
                        }

                        contentItem: Text {
                            color: parent.down ? DictionaryColors.textDark : DictionaryColors.textLight
                            font: parent.font
                            text: parent.text
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
