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
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Dialogs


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
        width: parent?.width || 0
        height: parent?.height || 0
        color: BookmarksColors.listBg
        radius: 10
    }

    header: Rectangle {
        width: parent?.width || 0
        height: Math.max((parent?.height || 0) * 0.07, 50)
        radius: 10
        color: "transparent"

        Label {
            anchors.fill: parent
            anchors.centerIn: parent
            text: qsTr("Import Bookmarks Database")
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

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: mainViewSectionParent.height + 10 // preferredHeight is required to recalculate height on dynamic height changes. using id is required to prevent binding loop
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
                        id: mainViewSectionParent
                        width: parent.width - 10
                        height: mainViewSection.height + 20
                        anchors.centerIn: parent
                        radius: 10
                        color: BookmarksColors.listBg

                        ColumnLayout {
                            id: mainViewSection
                            width: parent.width - 20
                            anchors.centerIn: parent
                            spacing: 10

                            // Type
                            RowLayout {
                                Layout.fillWidth: true

                                Label {
                                    text: qsTr("File Type")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                Item {
                                    Layout.fillWidth: true
                                }

                                ComboBox {
                                    id: importFileSelectedType
                                    model: ListModel {
                                        ListElement {
                                            text: "Firefox SQlite Database"
                                            value: "FIREFOX_SQLITE"
                                        }
                                        ListElement {
                                            text: "MM Bookmarks SQlite Database"
                                            value: "MMBOOKMARKS"
                                        }
                                    }
                                    textRole: "text"
                                    valueRole: "value"
                                    currentIndex: 0
                                    Component.onCompleted: importFileSelectedFile.text = ""
                                    onCurrentIndexChanged: importFileSelectedFile.text = ""
                                }
                            }

                            // File
                            RowLayout {
                                Layout.fillWidth: true

                                Label {
                                    text: qsTr("File")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                Label {
                                    id: importFileSelectedFile
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                    font.pointSize: 12
                                    text: ""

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

                                Button {
                                    text: qsTr("Open")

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

                                    onClicked: importFileSelectingDialog.open()

                                    FileDialog {
                                        id: importFileSelectingDialog
                                        currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
                                        modality: Qt.ApplicationModal
                                        fileMode: FileDialog.OpenFile
                                        options: FileDialog.ReadOnly
                                        onAccepted: importFileSelectedFile.text = selectedFile
                                        nameFilters: ["SQlite Databases (*.db *.sqlite)", "All Files (*)"]
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: infoContainer
                    Layout.fillWidth: true
                    Layout.preferredHeight: infoViewSectionParent.height + 10 // preferredHeight is required to recalculate height on dynamic height changes. using id is required to prevent binding loop
                    color: "transparent"
                    visible: false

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

                    Rectangle {
                        id: infoViewSectionParent
                        width: parent.width - 10
                        height: infoViewSection.height + 20
                        anchors.centerIn: parent
                        radius: 10
                        color: BookmarksColors.listBg
                        visible: parent.visible

                        ColumnLayout {
                            id: infoViewSection
                            width: parent.width - 20
                            anchors.centerIn: parent
                            spacing: 10
                            visible: parent.visible

                            Label {
                                id: infoLabel
                                Layout.fillWidth: true
                                visible: parent.visible
                                color: BookmarksColors.textLight
                                horizontalAlignment: Label.AlignHCenter
                                verticalAlignment: Label.AlignVCenter
                                wrapMode: Label.WordWrap
                                textFormat: Label.StyledText
                                padding: 5
                                text: "-"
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
            text: qsTr("Import")
            DialogButtonBox.buttonRole: DialogButtonBox.ActionRole // DialogButtonBox.AcceptRole causes dialog closure

            onClicked: {
                let importFile = importFileSelectedFile.text
                let importType = importFileSelectedType.currentValue

                infoContainer.visible = false
                infoLabel.text = ""

                if (importFile.length <= 0 && importType.length <= 0) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("Please select <b>Import Type</b> and <b>Importing File</b>!")
                    return
                } else if (importType.length <= 0) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("Please select <b>Import Type</b>!")
                    return
                } else if (importFile.length <= 0) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("Please select <b>Importing File</b>!")
                    return
                }

                let res = bookmarksListModel.importFrom(importType, importFile)

                if (res["success"] !== true) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("Error Importing Bookmarks From File!")
                    return
                }

                let txt = qsTr("<b>Bookmarks Imported!</b>"
                               + "<br/><b><u>Containers</u></b>"
                               + "<br/>Previous: " + res["previousContainersCount"]
                               + "<br/>Current: " + res["currentContainersCount"]
                               + "<br/>Difference: <b>" + res["differenceInContainersCount"] + "</b>"
                               + "<br/><b><u>URLs</u></b>"
                               + "<br/>Previous: " + res["previousURLsCount"]
                               + "<br/>Current: " + res["currentURLsCount"]
                               + "<br/>Difference: <b>" + res["differenceInURLsCount"] + "</b>"
                )

                infoContainer.visible = true
                infoLabel.text = txt
            }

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
                horizontalAlignment: Text.AlignHCenter
                text: parent.text
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
