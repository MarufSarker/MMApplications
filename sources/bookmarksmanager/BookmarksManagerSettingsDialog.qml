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


import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Effects
import QtQuick.Layouts


Dialog {
    id: dialogRoot
    modal: true
    closePolicy: Dialog.NoAutoClose // workaround for modal true

    width: parent ? parent.width * 0.8 : 0
    height: parent ? parent.height * 0.8 : 0
    x: parent ? ((parent.width - width) / 2) : 0
    y: parent ? ((parent.height - height) / 2) : 0

    padding: 0
    margins: 0

    background: Rectangle {
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        color: BookmarksColors.listBg
        radius: 10
    }

    header: Rectangle {
        width: parent ? parent.width : 0
        height: Math.max((parent?.height || 0) * 0.07, 50)
        radius: 10
        color: "transparent"

        Label {
            anchors.fill: parent
            anchors.centerIn: parent
            text: qsTr("Settings")
            horizontalAlignment: Label.AlignHCenter
            verticalAlignment: Label.AlignVCenter
            font.pointSize: height > 50 ? height * 0.75 : 12
            font.bold: true
            color: BookmarksColors.textDark
        }
    }

    contentItem: Rectangle {
        width: parent ? parent.width : 0
        height: Math.max(parent?.height || 0, 100)
        color: Qt.darker(BookmarksColors.listBg, 1.2)
        radius: 10

        Flickable {
            anchors.fill: parent
            anchors.centerIn: parent
            contentWidth: width
            contentHeight: bodyContent.height
            clip: true

            ColumnLayout {
                id: bodyContent
                width: parent.width

                // Database Directory and File
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: dbFileMainViewSectionParent.height + 10 // preferredHeight is required to recalculate height on dynamic height changes. using id is required to prevent binding loop
                    color: "transparent"

                    // RectangularShadow {
                    //     anchors.fill: parent
                    //     blur: 2
                    //     color: Qt.darker(parent.color, 2)
                    //     offset.x: 3
                    //     offset.y: 3
                    //     radius: parent.radius
                    //     spread: 0
                    // }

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
                        id: dbFileMainViewSectionParent
                        width: parent.width - 10
                        height: dbFileMainViewSection.height + 20
                        anchors.centerIn: parent
                        radius: 10
                        color: BookmarksColors.listBg

                        ColumnLayout {
                            id: dbFileMainViewSection
                            width: parent.width - 20
                            anchors.centerIn: parent
                            spacing: 10

                            // Database File
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5
                                spacing: 5

                                Label {
                                    text: qsTr("Database File")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                RowLayout {
                                    spacing: 10

                                    Label {
                                        id: dbFileField
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: BookmarksColors.textLight
                                        font.pointSize: 12
                                        text: bookmarksManagerSettings.dbFile

                                        background: Rectangle {
                                            bottomLeftRadius: 10
                                            color: BookmarksColors.inputBg
                                            topLeftRadius: 10
                                            radius: 10
                                        }

                                        topPadding: 10
                                        rightPadding: 10
                                        bottomPadding: 10
                                        leftPadding: 10
                                        wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                                        verticalAlignment: Label.AlignVCenter
                                    }

                                    Menu {
                                        id: dbFileCtxMenu

                                        MenuItem {
                                            onTriggered: bookmarksManagerSettings.copyToClipboard(dbFileField.text)
                                            text: qsTr("Copy")
                                        }
                                    }

                                    TapHandler {
                                        acceptedDevices: PointerDevice.Mouse
                                        acceptedButtons: Qt.RightButton
                                        onTapped: function(eventPoint, button) {
                                            dbFileCtxMenu.popup();
                                        }
                                    }

                                    TapHandler {
                                        acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                                        onLongPressed: {
                                            dbFileCtxMenu.popup();
                                        }
                                    }

                                    Button {
                                        text: qsTr("Edit")

                                        background: Rectangle {
                                            border.color: BookmarksColors.buttonBorder
                                            border.width: parent.down ? 1 : 0
                                            color: parent.down ? BookmarksColors.buttonPressed : Qt.darker(BookmarksColors.button, 2)
                                            opacity: parent.enabled ? 1 : 0.3
                                            radius: 5
                                        }

                                        contentItem: Text {
                                            color: parent.down ? BookmarksColors.textDark : BookmarksColors.textLight
                                            font: parent.font
                                            text: parent.text
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }

                                        onClicked: dbFileDialog.open()

                                        FileDialog {
                                            id: dbFileDialog
                                            currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
                                            modality: Qt.ApplicationModal
                                            onAccepted: bookmarksManagerSettings.dbFile = selectedFile
                                            options: FileDialog.ReadOnly
                                            nameFilters: ["SQlite Databases (*.db *.sqlite)", "All Files (*)"]
                                        }
                                    }
                                }
                            }

                            // Database Directory
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5
                                spacing: 5

                                Label {
                                    text: qsTr("Database Directory")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                RowLayout {
                                    spacing: 10

                                    Label {
                                        id: dbDirField
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: BookmarksColors.textLight
                                        font.pointSize: 12
                                        text: bookmarksManagerSettings.dbDirectory
                                        topPadding: 10
                                        rightPadding: 10
                                        bottomPadding: 10
                                        leftPadding: 10

                                        background: Rectangle {
                                            bottomLeftRadius: 10
                                            color: BookmarksColors.inputBg
                                            topLeftRadius: 10
                                            radius: 10
                                        }

                                        wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                                        verticalAlignment: Label.AlignVCenter
                                    }

                                    Menu {
                                        id: dbDirCtxMenu

                                        MenuItem {
                                            onTriggered: bookmarksManagerSettings.copyToClipboard(dbDirField.text)
                                            text: qsTr("Copy")
                                        }
                                    }

                                    TapHandler {
                                        acceptedDevices: PointerDevice.Mouse
                                        acceptedButtons: Qt.RightButton
                                        onTapped: function(eventPoint, button) {
                                            dbDirCtxMenu.popup();
                                        }
                                    }

                                    TapHandler {
                                        acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                                        onLongPressed: {
                                            dbDirCtxMenu.popup();
                                        }
                                    }

                                    Button {
                                        text: qsTr("Edit")
                                        background: Rectangle {
                                            border.color: BookmarksColors.buttonBorder
                                            border.width: parent.down ? 1 : 0
                                            color: parent.down ? BookmarksColors.buttonPressed : Qt.darker(BookmarksColors.button, 2)
                                            opacity: parent.enabled ? 1 : 0.3
                                            radius: 5
                                        }

                                        contentItem: Text {
                                            color: parent.down ? BookmarksColors.textDark : BookmarksColors.textLight
                                            font: parent.font
                                            text: parent.text
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }

                                        onClicked: dbDirDialog.open()

                                        FolderDialog {
                                            id: dbDirDialog
                                            currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
                                            modality: Qt.ApplicationModal
                                            onAccepted: bookmarksManagerSettings.dbDirectory = selectedFolder
                                        }
                                    }
                                }
                            }

                            // Reset Database Directory and File
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5
                                spacing: 5

                                RowLayout {
                                    Label {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        text: qsTr("Reset Location")
                                        verticalAlignment: Label.AlignVCenter
                                        font.bold: true
                                    }

                                    Button {
                                        text: "Reset"
                                        background: Rectangle {
                                            border.color: BookmarksColors.buttonBorder
                                            border.width: parent.down ? 1 : 0
                                            color: parent.down ? BookmarksColors.buttonPressed : Qt.darker(BookmarksColors.button, 2)
                                            opacity: parent.enabled ? 1 : 0.3
                                            radius: 5
                                        }

                                        contentItem: Text {
                                            color: parent.down ? BookmarksColors.textDark : BookmarksColors.textLight
                                            font: parent.font
                                            text: parent.text
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }

                                        onClicked: bookmarksManagerSettings.resetDatabaseDirectory()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    footer: DialogButtonBox {
        background: Rectangle {
            width: parent?.width ?? 0
            height: parent?.height ?? 0
            color: "transparent"
        }

        Button {
            text: qsTr("Close")
            DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole
            onClicked: dialogRoot.destroy()
            font.bold: true
            font.family: "sans-serif"

            background: Rectangle {
                border.color: BookmarksColors.buttonBorder
                border.width: parent.down ? 1 : 0
                color: parent.down ? BookmarksColors.buttonPressed : Qt.darker(BookmarksColors.button, 2)
                opacity: parent.enabled ? 1 : 0.3
                radius: 5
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
