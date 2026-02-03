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
    Layout.fillHeight: true
    Layout.topMargin: 5
    radius: 10
    bottomLeftRadius: 0
    bottomRightRadius: 0
    color: DictionaryColors.listBg

    Connections {
        target: dictionaryWordListModel

        function onRowsInserted() {
            decideListViewVisibility()
        }

        function onRowsRemoved() {
            decideListViewVisibility()
        }

        function decideListViewVisibility() {
            wordsListView.visible = (dictionaryWordListModel.rowCount() > 0)
            emptyWordsListViewReplacer.visible = (dictionaryWordListModel.rowCount() <= 0)
        }

        Component.onCompleted: decideListViewVisibility()
    }

    ListView {
        id: wordsListView

        width: parent.width
        height: parent.height
        anchors.centerIn: parent
        cacheBuffer: height * 2 // should prevent stuttering
        clip: true
        reuseItems: true
        spacing: 10
        model: dictionaryWordListModel

        delegate: SearchResult {}

        header: Rectangle {
            color: "transparent"
            height: 5
        }

        footer: Rectangle {
            color: "transparent"
            height: 5
        }
    }

    Rectangle {
        id: emptyWordsListViewReplacer

        width: parent.width
        height: parent.height
        color: "transparent"

        Text {
            width: parent.width
            height: parent.height
            padding: 5
            text: qsTr("Please Search Word...")
            color: DictionaryColors.textLight
            font.family: "sans"
            font.pointSize: 14
            wrapMode: TextEdit.WordWrap
            textFormat: TextEdit.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            visible: parent.visible
        }
    }

    // Search Results Word View
    component WordTextComponent: ColumnLayout {
        required property string itemName
        required property string itemText

        Layout.fillWidth: true
        Layout.leftMargin: 10
        Layout.rightMargin: 10
        spacing: 0
        visible: !!itemText

        Label {
            Layout.fillWidth: true
            text: itemName
            color: DictionaryColors.textDarkMuted
            font.family: "sans-serif"
            font.italic: true
            font.pointSize: 8
            visible: parent.visible
        }

        TextEdit {
            id: wordView

            Layout.fillWidth: true
            text: itemText
            color: DictionaryColors.textDark
            font.family: "sans"
            font.pointSize: 12
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.WordWrap
            padding: 2
            readOnly: true
            visible: parent.visible

            Menu {
                id: wordViewContextMenu

                MenuItem {
                    enabled: wordView.selectedText.length > 0
                    onTriggered: wordView.copy()
                    text: qsTr("Copy")
                }

                MenuItem {
                    onTriggered: wordView.selectAll()
                    text: qsTr("Select All")
                }
            }

            TapHandler {
                acceptedDevices: PointerDevice.Mouse
                acceptedButtons: Qt.RightButton
                onTapped: function(eventPoint, button) {
                    wordViewContextMenu.popup()
                }
            }

            TapHandler {
                acceptedDevices: (PointerDevice.TouchScreen
                                    | PointerDevice.TouchPad
                                    | PointerDevice.Stylus
                                    | PointerDevice.Airbrush
                                    | PointerDevice.Puck)
                onLongPressed: {
                    wordViewContextMenu.popup()
                }
            }
        }
    }

    component SearchResult: Rectangle {
        required property string bn
        required property string bn_pronunciations
        required property string bn_synonyms
        required property string en
        required property string en_lemma
        required property string en_sentences
        required property string en_synonyms
        required property string example
        required property string explanation

        id: searchResultContainer // TODO: Qt 6.9+, won't be needed when RectangularShadow is used

        Layout.fillWidth: true
        width: parent ? parent.width - 10 : 0
        // height: childrenRect ? childrenRect.height : 0 // TODO: Qt 6.9+, enable when RectangularShadow is used
        height: searchResultBase.height // TODO: Qt 6.9+, won't be needed when RectangularShadow is used
        anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
        color: DictionaryColors.listItemBg
        radius: 10
        visible: parent ? true : false

        // TODO: Qt 6.9+
        // RectangularShadow {
        //     anchors.fill: parent
        //     blur: 2
        //     color: Qt.darker(parent.color, 2)
        //     offset.x: 3
        //     offset.y: 3
        //     radius: parent.radius
        //     spread: 0
        // }
        Rectangle {
            width: searchResultContainer.width + 5
            height: searchResultContainer.height + 5
            anchors.centerIn: parent
            radius: parent.radius
            x: parent.x + 3
            y: parent.y + 3
            z: parent.z - 1
            color: Qt.darker(parent.color, 2)
        }

        // TODO: Qt 6.9+
        // RectangularShadow {
        //     anchors.fill: parent
        //     blur: 2
        //     color: Qt.darker(parent.color, 2)
        //     offset.x: -3
        //     offset.y: -3
        //     radius: parent.radius
        //     spread: 0
        // }
        Rectangle {
            width: searchResultContainer.width + 5
            height: searchResultContainer.height + 5
            anchors.centerIn: parent
            radius: parent.radius
            x: parent.x - 3
            y: parent.y - 3
            z: parent.z - 1
            color: Qt.darker(parent.color, 2)
        }

        Rectangle {
            id: searchResultBase // TODO: Qt 6.9+, won't be needed when RectangularShadow is used

            width: parent.width
            height: childrenRect ? childrenRect.height : 0
            color: parent.color
            radius: parent.radius

            ColumnLayout {
                width: parent.width

                Rectangle {
                    Layout.fillWidth: true
                    color: "transparent"
                    height: 10
                }

                WordTextComponent {
                    itemName: "English"
                    itemText: en
                }

                WordTextComponent {
                    itemName: "Bangla"
                    itemText: bn
                }

                WordTextComponent {
                    itemName: "English Synonyms"
                    itemText: en_synonyms
                }

                WordTextComponent {
                    itemName: "Bangla Synonyms"
                    itemText: bn_synonyms
                }

                WordTextComponent {
                    itemName: "Bangla Pronunciations"
                    itemText: bn_pronunciations
                }

                WordTextComponent {
                    itemName: "English Lemma"
                    itemText: en_lemma
                }

                WordTextComponent {
                    itemName: "Explanation"
                    itemText: explanation
                }

                WordTextComponent {
                    itemName: "Example"
                    itemText: example
                }

                WordTextComponent {
                    itemName: "English Sentences"
                    itemText: en_sentences
                }

                Rectangle {
                    Layout.fillWidth: true
                    color: "transparent"
                    height: 10
                }
            }
        }
    }
}
