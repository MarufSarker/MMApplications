#!/usr/bin/bash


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


generate_android_icons() {
    declare inputFile="$1"
    declare outputDir="$2"
    declare outputFilename="$3"

    if [[ -z "$inputFile" || ! -f "$inputFile" ]]; then
        echo "Please provide image file path to generate icons from!"
        exit 1
    fi

    if [[ -e "$outputDir" && ! -d "$outputDir" ]]; then
        echo "Output directory path exists and is not a directory!"
        exit 1
    fi

    if [[ -z "$outputFilename" ]]; then
        outputFilename="ic_launcher.png"
    fi

    declare MAGICK_CMD=/usr/bin/magick

    if ! command -v "$MAGICK_CMD" >/dev/null 2>&1; then
        echo "ImageMagick not found in $MAGICK_CMD!"
        exit 1
    fi

    declare -A dirsAndSizes=(
        ["mipmap-ldpi"]="36x36"
        ["mipmap-mdpi"]="48x48"
        ["mipmap-hdpi"]="72x72"
        ["mipmap-xhdpi"]="96x96"
        ["mipmap-xxhdpi"]="144x144"
        ["mipmap-xxxhdpi"]="192x192"
    )

    for dirKey in "${!dirsAndSizes[@]}"; do
        declare sizeVal="${dirsAndSizes[$dirKey]}"
        declare targetDir="$outputDir/$dirKey"
        declare outputFile="$targetDir/$outputFilename"

        /usr/bin/mkdir -p "$targetDir" || { echo "Failed to create $targetDir"; exit 1; }

        "$MAGICK_CMD" -background none "$inputFile" -resize "$sizeVal" "$outputFile"

        declare retCode="$?"

        if [[ $retCode -eq 0 ]]; then
            echo "$inputFile -> $outputFile"
        else
            echo "Failed to generate $outputFile from $inputFile"
            exit 1
        fi
    done
}


# generate_android_icons "../assets/app.svg" "../android/res" "ic_launcher.png"

generate_android_icons "$@"
