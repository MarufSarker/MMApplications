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
    color: BookmarksColors.listBg
    radius: 10
    bottomLeftRadius: 0
    bottomRightRadius: 0

    function loadQmlComponent(itemData) {
        // it is necessary to make this a global function,
        // otherwise as the bookmarks list gets updated,
        // the edit view fails to lookup parent-child visibility check and show info

        let qmlFilename = "BookmarksEditDialog.qml"
        let _parentItem = bookmarksManagerUIMain
        let comp = Qt.createComponent(qmlFilename, _parentItem)

        let onLoadFunc = (_item, _parent) => {
            let dlg = _item.createObject(_parent, { bookmarkData: itemData }) // parent for positioning
            dlg.open()
        }

        if (comp.status === Component.Ready) {
            onLoadFunc(comp, _parentItem)
        } else {
            comp.statusChanged.connect(function() {
                console.log('comp status', comp.status)
                if (comp.status === Component.Ready) {
                    onLoadFunc(comp, _parentItem)
                }
            })
        }
    }

    Rectangle {
        width: parent.width
        height: parent.height
        color: "transparent"
        visible: (!bookmarksManagerSettings.dbFile)

        Text {
            width: parent.width
            height: parent.height
            padding: 5
            color: BookmarksColors.textLight
            text: qsTr("Please add Database File in Settings...")
            font.family: "sans"
            font.pointSize: 14
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            visible: parent.visible
        }
    }

    ListView {
        id: bookmarksListView

        width: parent.width
        height: parent.height
        anchors.centerIn: parent
        clip: true
        spacing: 10
        model: bookmarksListModel
        cacheBuffer: height * 2 // prevents stuttering
        reuseItems: false // true, probably sometimes causes artifacts for RectangularShadow

        delegate: Rectangle {
            id: bookmarksListItemContainer // TODO: Qt 6.9+, won't be needed when RectangularShadow is used

            width: parent ? parent.width - 10 : 0
            // implicitHeight: childrenRect ? childrenRect.height : 0
            implicitHeight: bookmarksListItemBase.height // TODO: Qt 6.9+, won't be needed when RectangularShadow is used
            anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
            radius: 10
            visible: parent ? true : false

            color: {
                if (model.selected)
                    return Qt.darker(BookmarksColors.listItemBg, 1.2)
                else if (model.cut)
                    return Qt.darker(BookmarksColors.listItemBg, 1.5)
                return BookmarksColors.listItemBg
            }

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
                width: bookmarksListItemContainer.width + 5
                height: bookmarksListItemContainer.height + 5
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
                width: bookmarksListItemContainer.width + 5
                height: bookmarksListItemContainer.height + 5
                anchors.centerIn: parent
                radius: parent.radius
                x: parent.x - 3
                y: parent.y - 3
                z: parent.z - 1
                color: Qt.darker(parent.color, 2)
            }

            function _selectToggle() {
                if (model.title !== "../") {
                    bookmarksListModel.toggleSelection(model.index)
                }
            }

            Rectangle {
                id: bookmarksListItemBase // TODO: Qt 6.9+, won't be needed when RectangularShadow is used

                width: parent.width
                height: childrenRect ? childrenRect.height : 0
                radius: parent.radius
                color: parent.color

                RowLayout {
                    width: parent.width

                    Rectangle {
                        id: iconRect
                        implicitWidth: (parent.width * 0.05) < 32 ? 32 : (parent.width * 0.05)
                        Layout.fillHeight: true
                        color: "transparent"

                        Image {
                            source: {
                                if (model.type === "CONTAINER")
                                    return "qrc:/assets/bookmarksmanager/folder.svg"
                                else if (model.type === "URL")
                                    return "qrc:/assets/bookmarksmanager/link.svg"
                                else
                                    return ""
                            }
                            anchors.fill: parent
                            anchors.margins: 3
                            sourceSize.width: width
                            sourceSize.height: height
                            fillMode: Image.PreserveAspectFit
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: _selectToggle()
                        }
                    }

                    Rectangle {
                        id: infoRect
                        Layout.fillWidth: true
                        implicitHeight: childrenRect.height
                        color: "transparent"

                        ColumnLayout {
                            width: parent.width
                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 2
                            }

                            Label {
                                id: titleId
                                text: title
                                Layout.fillWidth: true
                                font.bold: true
                                color: BookmarksColors.textDark
                                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                padding: 2
                            }

                            Label {
                                id: urlId
                                text: url
                                Layout.fillWidth: true
                                color: BookmarksColors.textDark
                                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                padding: 2
                                visible: !(!text)
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 2
                            }
                        }

                        MouseArea {
                            implicitWidth: titleId.width + urlId.width
                            implicitHeight: titleId.height + urlId.height
                            onClicked: {
                                if (bookmarksListModel.hasAnySelection)
                                    _selectToggle()
                                else if (model.type === "CONTAINER")
                                    bookmarksListModel.fetchContainerItems(model.identifier)
                            }
                        }
                    }

                    ToolButton {
                        text: {
                            if (pressed)
                                return "-"
                            return ":"
                        }
                        font.bold: true
                        Layout.rightMargin: 5
                        visible: model.title !== "../"
                        onClicked: bookmarkOptions.open()

                        background: Rectangle {
                            color: parent.pressed ? BookmarksColors.buttonPressed : "transparent"
                            opacity: parent.enabled ? 1 : 0.3
                            radius: 5
                        }

                        contentItem: Text {
                            color: BookmarksColors.textDarkMuted
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            text: parent.text
                            verticalAlignment: Text.AlignVCenter
                        }

                        Menu {
                            id: bookmarkOptions
                            closePolicy: Menu.CloseOnPressOutside | Menu.CloseOnEscape

                            MenuItem {
                                text: qsTr("Edit")
                                onClicked: loadQmlComponent(model)
                            }

                            MenuSeparator {}

                            MenuItem {
                                text: qsTr("Copy Title")
                                visible: (model.type === "CONTAINER" || model.type === "URL")
                                onClicked: bookmarksListModel.copyToClipboard(model.title)
                            }

                            MenuItem {
                                text: qsTr("Copy URL")
                                visible: (model.type === "URL")
                                onClicked: bookmarksListModel.copyToClipboard(model.url)
                            }
                        }
                    }
                }
            }
        }

        header: Item {
            height: 5
        }

        footer: Item {
            height: 5
        }
    }
}
