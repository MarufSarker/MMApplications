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
// import QtQuick.Effects
import QtQuick.Layouts
import MMApplications // TODO: remove when Qt 6.8+


Rectangle {
    required property string name
    required property string ui
    required property string icon

    width: parent?.parent?.cellWidth ?? 0
    height: parent?.parent?.cellHeight ?? 0
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        anchors.margins: 10
        color: "transparent"

        // TODO: Qt 6.9+
        // RectangularShadow {
        //     id: nonHoveredShadow
        //     anchors.fill: parent
        //     blur: 2
        //     color: Colors.listItemShadowDark
        //     offset.x: 3
        //     offset.y: 3
        //     radius: 10
        //     spread: 0
        //     z: parent.z - 1
        // }
        Rectangle {
            id: nonHoveredShadow
            width: parent.width + 5
            height: parent.height + 5
            anchors.centerIn: parent
            radius: 10
            x: parent.x - 3
            y: parent.y - 3
            z: parent.z - 1
            color: {
                let c = Qt.color(Colors.listItemShadowDark)
                c.a = 0.2
                return c
            }
            visible: false
        }

        // TODO: Qt 6.9+
        // RectangularShadow {
        //     id: hoveredShadow
        //     anchors.fill: parent
        //     blur: 5
        //     color: Colors.listItemShadowBright
        //     offset.x: 0
        //     offset.y: 0
        //     radius: 10
        //     spread: 3
        //     visible: false
        //     z: parent.z - 1
        // }
        Rectangle {
            id: hoveredShadow
            width: parent.width + 5
            height: parent.height + 5
            anchors.centerIn: parent
            radius: 10
            z: parent.z - 1
            color: {
                let c = Qt.color(Colors.listItemShadowBright)
                c.a = 0.5
                return c
            }
            visible: false
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                hoveredShadow.visible = true
                nonHoveredShadow.visible = false
            }
            onExited: {
                hoveredShadow.visible = false
                nonHoveredShadow.visible = true
            }
            onClicked: {
                if (appsStack)
                    appsStack.push(ui)
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Colors.listItemTopBg
                topLeftRadius: 10
                topRightRadius: 10
                Image {
                    width: parent.width - 10
                    height: parent.height - 10
                    anchors.centerIn: parent
                    fillMode: Image.PreserveAspectFit
                    source: icon
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: parent.height * 0.05
                color: "transparent"

                // TODO: Qt 6.9+
                // RectangularShadow {
                //     anchors.fill: parent
                //     blur: 2
                //     color: Colors.listItemMiddleBg
                //     radius: parent.radius
                //     spread: 2
                // }
                Rectangle {
                    width: parent.width + 5
                    height: parent.height + 5
                    anchors.centerIn: parent
                    radius: 5
                    color: Colors.listItemMiddleBg
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: parent.height * 0.25
                color: Colors.listItemBottomBg
                bottomLeftRadius: 10
                bottomRightRadius: 10

                Text {
                    anchors.fill: parent
                    padding: 10
                    text: name
                    color: Colors.textLight
                    font.bold: true
                    font.family: "sans"
                    font.pointSize: height > 0 ? height * 0.25 : 14
                    wrapMode: Text.NoWrap
                    elide: Text.ElideRight
                    textFormat: TextEdit.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
