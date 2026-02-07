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
    id: addDialogRoot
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
        color: BookmarksColors.listBg //dialogHeader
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
            text: qsTr("Add Bookmark")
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
                        color: BookmarksColors.listBg
                        radius: 10

                        ColumnLayout {
                            id: mainViewSection
                            width: parent.width - 20
                            anchors.centerIn: parent
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5

                                Label {
                                    text: qsTr("Bookmark Type")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                ComboBox {
                                    id: selectedType
                                    Layout.fillWidth: true

                                    textRole: "text"
                                    valueRole: "value"
                                    currentIndex: 0

                                    model: ListModel {
                                        ListElement {
                                            text: qsTr("URL")
                                            value: "URL"
                                        }
                                        ListElement {
                                            text: qsTr("Container")
                                            value: "CONTAINER"
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5

                                Label {
                                    text: qsTr("Title")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                ScrollView {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    TextArea {
                                        id: titleField
                                        font.pointSize: 12
                                        color: BookmarksColors.textLight
                                        placeholderText: qsTr("Enter Title...")
                                        placeholderTextColor: Qt.darker(color, 1.6)
                                        topPadding: 10
                                        rightPadding: 10
                                        bottomPadding: 10
                                        leftPadding: 10
                                        wrapMode: TextArea.WrapAtWordBoundaryOrAnywhere

                                        background: Rectangle {
                                            border.color: parent.focus ? BookmarksColors.inputBorder : "transparent"
                                            border.width: parent.focus ? 1 : 1
                                            color: parent.focus ? BookmarksColors.inputBg : Qt.darker(BookmarksColors.inputBg, 1.6)
                                            radius: 10
                                        }

                                        Menu {
                                            id: titleCtxMenu

                                            MenuItem {
                                                enabled: titleField.selectedText.length > 0 && (!titleField.readOnly)
                                                onTriggered: titleField.cut()
                                                text: qsTr("Cut")
                                            }

                                            MenuItem {
                                                enabled: titleField.selectedText.length > 0
                                                onTriggered: titleField.copy()
                                                text: qsTr("Copy")
                                            }

                                            MenuItem {
                                                enabled: titleField.canPaste
                                                onTriggered: titleField.paste()
                                                text: qsTr("Paste")
                                            }

                                            MenuSeparator {}

                                            MenuItem {
                                                onTriggered: titleField.selectAll()
                                                text: qsTr("Select All")
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: PointerDevice.Mouse
                                            acceptedButtons: Qt.RightButton
                                            onTapped: function(eventPoint, button) {
                                                titleCtxMenu.popup();
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                                            onLongPressed: {
                                                titleCtxMenu.popup();
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5
                                visible: selectedType.currentValue === "URL"

                                Label {
                                    visible: parent.visible
                                    text: qsTr("URL")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                ScrollView {
                                    visible: parent.visible
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    TextArea {
                                        id: urlField
                                        visible: parent.visible
                                        font.pointSize: 12
                                        color: BookmarksColors.textLight
                                        placeholderText: qsTr("Enter URL...")
                                        placeholderTextColor: Qt.darker(color, 1.6)
                                        topPadding: 10
                                        rightPadding: 10
                                        bottomPadding: 10
                                        leftPadding: 10
                                        wrapMode: TextArea.WrapAtWordBoundaryOrAnywhere

                                        background: Rectangle {
                                            color: parent.focus ? BookmarksColors.inputBg : Qt.darker(BookmarksColors.inputBg, 1.6)
                                            radius: 10
                                        }

                                        Menu {
                                            id: urlCtxMenu

                                            MenuItem {
                                                enabled: urlField.selectedText.length > 0 && (!urlField.readOnly)
                                                onTriggered: urlField.cut()
                                                text: qsTr("Cut")
                                            }

                                            MenuItem {
                                                enabled: urlField.selectedText.length > 0
                                                onTriggered: urlField.copy()
                                                text: qsTr("Copy")
                                            }

                                            MenuItem {
                                                enabled: urlField.canPaste
                                                onTriggered: urlField.paste()
                                                text: qsTr("Paste")
                                            }

                                            MenuSeparator {}

                                            MenuItem {
                                                onTriggered: urlField.selectAll()
                                                text: qsTr("Select All")
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: PointerDevice.Mouse
                                            acceptedButtons: Qt.RightButton
                                            onTapped: function(eventPoint, button) {
                                                urlCtxMenu.popup();
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                                            onLongPressed: {
                                                urlCtxMenu.popup();
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 5
                                Layout.rightMargin: 5

                                Label {
                                    text: qsTr("Note")
                                    color: BookmarksColors.textLight
                                    font.bold: true
                                }

                                ScrollView {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    TextArea {
                                        id: noteField
                                        font.pointSize: 12
                                        color: BookmarksColors.textLight
                                        placeholderText: qsTr("Enter Note...")
                                        placeholderTextColor: Qt.darker(color, 1.6)
                                        topPadding: 10
                                        rightPadding: 10
                                        bottomPadding: 10
                                        leftPadding: 10
                                        wrapMode: TextArea.WrapAtWordBoundaryOrAnywhere

                                        background: Rectangle {
                                            color: parent.focus ? BookmarksColors.inputBg : Qt.darker(BookmarksColors.inputBg, 1.6)
                                            radius: 10
                                        }

                                        Menu {
                                            id: noteCtxMenu

                                            MenuItem {
                                                enabled: noteField.selectedText.length > 0 && (!noteField.readOnly)
                                                onTriggered: noteField.cut()
                                                text: qsTr("Cut")
                                            }

                                            MenuItem {
                                                enabled: noteField.selectedText.length > 0
                                                onTriggered: noteField.copy()
                                                text: qsTr("Copy")
                                            }

                                            MenuItem {
                                                enabled: noteField.canPaste
                                                onTriggered: noteField.paste()
                                                text: qsTr("Paste")
                                            }

                                            MenuSeparator {}

                                            MenuItem {
                                                onTriggered: noteField.selectAll()
                                                text: qsTr("Select All")
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: PointerDevice.Mouse
                                            acceptedButtons: Qt.RightButton
                                            onTapped: function(eventPoint, button) {
                                                noteCtxMenu.popup();
                                            }
                                        }

                                        TapHandler {
                                            acceptedDevices: (PointerDevice.TouchScreen
                                                | PointerDevice.TouchPad
                                                | PointerDevice.Stylus
                                                | PointerDevice.Airbrush
                                                | PointerDevice.Puck)
                                            onLongPressed: {
                                                noteCtxMenu.popup();
                                            }
                                        }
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
                    //     color: Qt.darker(infoViewSectionParent.color, 2)
                    //     blur: 1
                    //     offset.x: 1
                    //     offset.y: 1
                    //     spread: 0
                    //     opacity: 0.2
                    //     radius: infoViewSectionParent.radius
                    //     visible: parent.visible
                    // }

                    // RectangularShadow {
                    //     anchors.fill: parent
                    //     blur: 2
                    //     color: Qt.darker(infoViewSectionParent.color, 2)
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
                                visible: parent.visible
                                color: "white"
                                Layout.fillWidth: true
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
            text: qsTr("Add")
            DialogButtonBox.buttonRole: DialogButtonBox.ActionRole // DialogButtonBox.AcceptRole causes dialog closure

            onClicked: {
                infoContainer.visible = false
                infoLabel.text = ""

                urlField.background.border.color = "transparent"
                urlField.background.border.width = 0
                titleField.background.border.color = "transparent"
                titleField.background.border.width = 0

                let bmType = selectedType.currentValue
                let bmTitle = titleField.text
                let bmUrl = urlField.text
                let bmNote = noteField.text

                if (bmType === "URL" && !bmUrl) {
                    urlField.background.border.color = "#FF0000"
                    urlField.background.border.width = 2

                    infoContainer.visible = true
                    infoLabel.text = qsTr("Please add <b>URL</b>!")
                    return
                }

                if (bmType === "CONTAINER" && !bmTitle) {
                    titleField.background.border.color = "#FF0000"
                    titleField.background.border.width = 2

                    infoContainer.visible = true
                    infoLabel.text = qsTr("Please add <b>Title</b>!")
                    return
                }

                let res = bookmarksListModel.insertBookmark({"type": bmType, "title": bmTitle, "url": bmUrl, "note": bmNote})

                if (res["success"] !== true) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("<b>Error Adding Bookmark!</b><br/>" + res["message"])
                    return
                }

                if (res["success"] === true) {
                    infoContainer.visible = true
                    infoLabel.text = qsTr("<b>Bookmark Added!</b>")
                }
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
            onClicked: addDialogRoot.destroy()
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
