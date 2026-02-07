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
    radius: 10
    topLeftRadius: 0
    topRightRadius: 0
    color: BookmarksColors.header

    function loadQmlComponent(qmlFilename, parentItem = null) {
        let _parentItem = !parentItem ? bookmarksManagerUIMain : parentItem
        let comp = Qt.createComponent(qmlFilename, _parentItem)

        let onLoadFunc = (_item, _parent) => {
            let dlg = _item.createObject(_parent) // parent for positioning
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

    // TODO: Qt 6.9+
    // RectangularShadow {
    //     anchors.fill: parent
    //     blur: 2
    //     color: Qt.darker(parent.color, 1.6)
    //     offset.x: 3
    //     offset.y: 3
    //     radius: parent.radius
    //     spread: 0
    //     z: parent.z - 1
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

    RowLayout {
        anchors.fill: parent

        Label {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignLeft
            Layout.leftMargin: 10
            text: qsTr("Bookmarks")
            color: BookmarksColors.textLight
            font.pointSize: height > 20 ? height * 0.5 : 12
            font.bold: true

            MouseArea {
                anchors.fill: parent
                onClicked: bookmarksListModel.fetchCurrentContainerItems()
            }
        }

        RowLayout {
            Button {
                implicitWidth: parent.height
                Layout.fillHeight: true
                font.bold: true
                font.family: "sans-serif"
                text: qsTr("Add")

                onClicked: loadQmlComponent("BookmarksAddDialog.qml")

                background: Rectangle {
                    color: parent.pressed ? BookmarksColors.buttonPressed : "transparent"
                    opacity: parent.enabled ? 1 : 0.3
                    radius: 5
                }

                contentItem: Text {
                    color: BookmarksColors.textDarkMuted
                    font: parent.font
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                implicitWidth: parent.height
                Layout.fillHeight: true
                font.bold: true
                font.family: "sans-serif"
                text: qsTr("Search")

                onClicked: bookmarksSearch.visible = !bookmarksSearch.visible

                background: Rectangle {
                    color: parent.pressed ? BookmarksColors.buttonPressed : "transparent"
                    opacity: parent.enabled ? 1 : 0.3
                    radius: 5
                }

                contentItem: Text {
                    color: BookmarksColors.textDarkMuted
                    font: parent.font
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                implicitWidth: parent.height
                Layout.fillHeight: true
                font.bold: true
                font.family: "sans-serif"

                onClicked: bookmarksManagerTopHeaderMenu.popup()

                text: {
                    if (pressed || (bookmarksManagerTopHeaderMenu && bookmarksManagerTopHeaderMenu.visible))
                        return "-"
                    return ":"
                }

                background: Rectangle {
                    color: parent.pressed ? BookmarksColors.buttonPressed : "transparent"
                    opacity: parent.enabled ? 1 : 0.3
                    radius: 5
                }

                contentItem: Text {
                    color: BookmarksColors.textDarkMuted
                    font: parent.font
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Menu {
                    id: bookmarksManagerTopHeaderMenu

                    MenuItem {
                        text: qsTr("Select All")
                        onClicked: bookmarksListModel.selectAll()
                    }

                    MenuItem {
                        text: qsTr("Select None")
                        onClicked: bookmarksListModel.selectNone()
                    }

                    MenuSeparator {}

                    MenuItem {
                        text: qsTr("Cut")
                        enabled: bookmarksListModel.hasAnySelection
                        onClicked: bookmarksListModel.cutSelections()
                    }

                    MenuItem {
                        text: qsTr("Paste")
                        enabled: bookmarksListModel.cutHasSelection
                        onClicked: {
                            if (bookmarksListModel.cutPaste())
                                bookmarksListModel.fetchCurrentContainerItems()
                        }
                    }

                    MenuSeparator {}

                    MenuItem {
                        text: qsTr("Delete")
                        enabled: bookmarksListModel.hasAnySelection
                        onClicked: loadQmlComponent("BookmarksManagerDeleteDialog.qml")
                    }

                    MenuSeparator {}

                    MenuItem {
                        text: qsTr("Import")
                        onClicked: loadQmlComponent("BookmarksManagerImportDialog.qml")
                    }

                    MenuItem {
                        text: qsTr("Export")
                        onClicked: loadQmlComponent("BookmarksManagerExportDialog.qml")
                    }

                    MenuItem {
                        text: qsTr("Vacuum")
                        onClicked: loadQmlComponent("BookmarksManagerVacuumDialog.qml")
                    }

                    MenuSeparator {}

                    MenuItem {
                        text: qsTr("Settings")
                        onClicked: loadQmlComponent("BookmarksManagerSettingsDialog.qml")
                    }

                    MenuSeparator {}

                    MenuItem {
                        enabled: appsStack ? true : false
                        onTriggered: appsStack?.resetToInitialItem()
                        text: qsTr("Close")
                    }

                    MenuItem {
                        onTriggered: Qt.quit()
                        text: qsTr("Exit")
                    }
                }
            }
        }
    }
}
