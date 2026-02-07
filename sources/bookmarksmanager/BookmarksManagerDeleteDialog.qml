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

    property var listModel: ListModel {}

    Component.onCompleted: {
        listModel = bookmarksListModel.getSelectedBookmarks()
    }

    Connections {
        target: bookmarksListModel
        function onHasAnySelectionChanged() {
            listModel = bookmarksListModel.getSelectedBookmarks()
        }
    }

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
            text: qsTr("Delete Bookmarks")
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
                spacing: 2

                Label {
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    Layout.rightMargin: 10
                    Layout.bottomMargin: 8
                    Layout.leftMargin: 10
                    wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                    font.bold: true
                    text: qsTr("Delete " + listModel.length + " Bookmark" + (listModel.length > 1 ? "s" : "") + "?")
                }

                Repeater {
                    model: listModel

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: mainViewSectionParent.height + 10 // preferredHeight is required to recalculate height on dynamic height changes. using id is required to prevent binding loop
                        color: "transparent"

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

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: 5
                                    Layout.rightMargin: 5

                                    Label {
                                        text: modelData.title
                                        Layout.fillWidth: true
                                        color: BookmarksColors.textLight
                                        font.bold: true
                                        wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                                        visible: !!text
                                    }

                                    Label {
                                        text: modelData.url
                                        Layout.fillWidth: true
                                        color: BookmarksColors.textLight
                                        font.bold: false
                                        wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                                        font.italic: true
                                        visible: !!text
                                    }

                                    Label {
                                        text: (modelData.type === "CONTAINER" ? qsTr("Container")
                                               : modelData.type === "URL" ? qsTr("URL")
                                               : modelData.type)
                                        Layout.fillWidth: true
                                        color: BookmarksColors.textLight
                                        font.bold: false
                                        wrapMode: Label.WrapAtWordBoundaryOrAnywhere
                                        font.italic: true
                                        visible: !!text
                                        font.pointSize: height > 0 ? height * 0.5 : 8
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
                                color: "white"
                                horizontalAlignment: Label.AlignHCenter
                                verticalAlignment: Label.AlignVCenter
                                wrapMode: Label.WordWrap
                                textFormat: Label.StyledText
                                padding: 5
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
            text: qsTr("Delete")
            DialogButtonBox.buttonRole: DialogButtonBox.ActionRole // DialogButtonBox.AcceptRole causes dialog closure

            onClicked: {
                infoContainer.visible = false
                infoLabel.text = ""

                let res = bookmarksListModel.deleteBookmarks(listModel)

                if (res["success"] !== true) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("<b>Error Deleting Bookmarks!</b><br/>" + res["message"])
                    return
                }

                if (res["success"] === true) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("<b>Bookmarks Deleted!</b>")
                }

                // editDialogRoot.destroy()
            }

            font.bold: true
            font.family: "sans-serif"

            background: Rectangle {
                border.color: BookmarksColors.buttonBorder
                border.width: parent.down ? 1 : 0
                color: parent.down ? BookmarksColors.buttonPressed : BookmarksColors.buttonDanger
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
