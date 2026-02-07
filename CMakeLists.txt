# MMApplications
# Copyright (C) 2026  Maruf Sarker
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.


cmake_minimum_required(VERSION 3.16)

project(MMApplications VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core)
find_package(Qt6 REQUIRED COMPONENTS Quick)
find_package(Qt6 REQUIRED COMPONENTS Sql)

if(ANDROID AND Qt6Core_VERSION VERSION_GREATER_EQUAL 6.10.0)
    find_package(Qt6 REQUIRED COMPONENTS CorePrivate)
endif()

qt_standard_project_setup(REQUIRES 6.7)

set(MNAME mmapplications)

qt_add_executable(${MNAME}
    "sources/main.cpp"
)

if(Qt6Core_VERSION VERSION_GREATER_EQUAL 6.8.0)
    qt_policy(SET QTP0004 NEW)
endif()

set(MSINGLETON_QML
    "sources/Colors.qml"
    "sources/dictionary/DictionaryColors.qml"
    "sources/bookmarksmanager/BookmarksColors.qml"
)

set_source_files_properties(
    ${MSINGLETON_QML}
PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(${MNAME}
    URI MMApplications
    VERSION 1.0
    QML_FILES
        "sources/Main.qml"
        ${MSINGLETON_QML}
        "sources/appsList/AppsList.qml"
        "sources/appsList/AppItem.qml"
        # Dictionary
        "sources/dictionary/Dictionary.qml"
        "sources/dictionary/DictionaryHeader.qml"
        "sources/dictionary/DictionaryWords.qml"
        # Bookmarks Manager
        "sources/bookmarksmanager/BookmarksAddDialog.qml"
        "sources/bookmarksmanager/BookmarksEditDialog.qml"
        "sources/bookmarksmanager/BookmarksManager.qml"
        "sources/bookmarksmanager/BookmarksManagerBody.qml"
        "sources/bookmarksmanager/BookmarksManagerDeleteDialog.qml"
        "sources/bookmarksmanager/BookmarksManagerExportDialog.qml"
        "sources/bookmarksmanager/BookmarksManagerHeader.qml"
        "sources/bookmarksmanager/BookmarksManagerImportDialog.qml"
        "sources/bookmarksmanager/BookmarksManagerSettingsDialog.qml"
        "sources/bookmarksmanager/BookmarksManagerVacuumDialog.qml"
        "sources/bookmarksmanager/BookmarksSearch.qml"
    SOURCES
        "sources/utilities/commandline.cpp"
        "sources/utilities/commandline.h"
        "sources/utilities/platform.cpp"
        "sources/utilities/platform.h"
        "sources/utilities/utilities.cpp"
        "sources/utilities/utilities.h"
        # Dictionary
        "sources/dictionary/DictionaryWordListModel.cpp"
        "sources/dictionary/DictionaryWordListModel.h"
        # Bookmarks Manager
        "sources/bookmarksmanager/bookmarkslistmodel.cpp"
        "sources/bookmarksmanager/bookmarkslistmodel.h"
        "sources/bookmarksmanager/bookmarksmanagerjni.cpp"
        "sources/bookmarksmanager/bookmarksmanagerjni.h"
        "sources/bookmarksmanager/bookmarksmanagersettings.cpp"
        "sources/bookmarksmanager/bookmarksmanagersettings.h"
        "sources/bookmarksmanager/bookmarkssql.cpp"
        "sources/bookmarksmanager/bookmarkssql.h"
)

set(MBIG_RESOURCES "")

if(ANDROID)
    set(MBIG_RESOURCES "BIG_RESOURCES")
endif()

qt_add_resources(${MNAME} "assets" "${MBIG_RESOURCES}"
FILES
    "assets/app.svg"
    # Dictionary
    "assets/dictionary/dictionary.sqlite"
    "assets/dictionary/Dictionary.svg"
    "assets/dictionary/Dictionary_Horizontal.svg"
    # Bookmarks Manager
    "assets/bookmarksmanager/bookmarks.svg"
    "assets/bookmarksmanager/folder.svg"
    "assets/bookmarksmanager/link.svg"
)

target_link_libraries(${MNAME} PRIVATE Qt6::Core)
target_link_libraries(${MNAME} PRIVATE Qt6::Quick)
target_link_libraries(${MNAME} PRIVATE Qt6::Sql)

if (ANDROID AND Qt6Core_VERSION VERSION_GREATER_EQUAL 6.10.0)
    target_link_libraries(${MNAME} PRIVATE Qt6::CorePrivate)
endif()

target_include_directories(${MNAME} PRIVATE
    "${CMAKE_SOURCE_DIR}/sources"
    # All headers that declare QML types need to be accessible without any prefix from the project's include path.
    "${CMAKE_SOURCE_DIR}/sources/dictionary"
    "${CMAKE_SOURCE_DIR}/sources/bookmarksmanager"
)

include(GNUInstallDirs)
install(TARGETS ${MNAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(ANDROID)
    set(QT_ANDROID_BUILD_ALL_ABIS TRUE CACHE BOOL "" FORCE)

    set_target_properties(${MNAME}
    PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_SOURCE_DIR}/android"

        QT_ANDROID_PACKAGE_NAME "mm.android.applications" # TODO: Qt 6.8+
        QT_ANDROID_APP_NAME "MM Applications" # TODO: Qt 6.9+
        QT_ANDROID_APP_ICON "@mipmap/ic_launcher" # TODO: Qt 6.9+
        QT_ANDROID_TARGET_SDK_VERSION 36
        QT_ANDROID_MIN_SDK_VERSION 27
        QT_ANDROID_VERSION_CODE "${CMAKE_PROJECT_VERSION_MAJOR}${CMAKE_PROJECT_VERSION_MINOR}${CMAKE_PROJECT_VERSION_PATCH}"
        QT_ANDROID_VERSION_NAME "${CMAKE_PROJECT_VERSION}"
    )
endif()

if(APPLE)
    set_target_properties(${MNAME}
    PROPERTIES
        MACOSX_BUNDLE_GUI_IDENTIFIER "mm.apple.${MNAME}"
        MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
        MACOSX_BUNDLE TRUE
    )
endif()

if(WIN32)
    set_target_properties(${MNAME}
    PROPERTIES
        WIN32_EXECUTABLE TRUE
    )
endif()
