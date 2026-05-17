#!/bin/bash

. include/elements.sh
. include/jspaths.sh
. finder.config

#
#
getDisplaySize() {
    xdotool getdisplaygeometry
}

getDraggingPositions() {
    read -r X Y <<< $(getDisplaySize)
    X=$(expr $X / 2)
    Y=$(expr $Y / 2)

    OFFSET_X=$(echo "$X * .10" | bc)
    X=$(echo "$X - $OFFSET_X" | bc)

    OFFSET_Y=$(echo "$Y * .10" | bc)
    Y=$(echo "$Y - $OFFSET_Y" | bc)

    echo $X $Y $OFFSET_X $OFFSET_Y
}

# CONTROL FUNCTIONS
#
# input script using address bar 
click() {
    xdotool key ctrl+l
    sleep 0.3
    xdotool type "${1}.click();"
    sleep 0.5
    xdotool key Return
    sleep 0.5
}

clickOnPos() {
    xdotool mousemove $1 $2
    sleep 0.3
    xdotool click 1
    sleep 0.3
}

focus() {
    xdotool key ctrl+l
    sleep 0.5
    xdotool type "${1}.focus();"
    sleep 0.5
    xdotool key Return
    sleep 0.5
}

typeText () {
    xdotool type "$1"
    sleep 0.5
}

# send Tab key
tab(){
    xdotool key Tab
    sleep 0.5
}

# send Return key
enter(){
    xdotool key Return
    sleep 0.5
}

# movement
moveleft() {
    read -r X Y OFFSET_X OFFSET_Y <<< $(getDraggingPositions)
    xdotool mousemove $OFFSET_X $Y
    sleep 0.15
    xdotool mousedown 1
    sleep 0.15
    xdotool mousemove_relative -- +$X 0
    sleep 0.15
    xdotool mouseup 1
    sleep 0.15
}

moveright() {
    read -r X Y OFFSET_X OFFSET_Y <<< $(getDraggingPositions)
    xdotool mousemove $X $Y
    sleep 0.15
    xdotool mousedown 1
    sleep 0.15
    xdotool mousemove_relative -- -$X 0
    sleep 0.15
    xdotool mouseup 1
    sleep 0.15
}

movedown() {
    read -r X Y OFFSET_X OFFSET_Y <<< $(getDraggingPositions)
    xdotool mousemove $X $Y
    sleep 0.3
    xdotool mousedown 1
    sleep 0.3
    xdotool mousemove_relative -- 0 -$OFFSET_Y
    sleep 0.3
    xdotool mouseup 1
    sleep 0.3
}

moveup() {
    read -r X Y OFFSET_X OFFSET_Y <<< $(getDraggingPositions)
    xdotool mousemove $X $Y
    sleep 0.3
    xdotool mousedown 1
    sleep 0.3
    xdotool mousemove_relative -- 0 +$OFFSET_Y
    sleep 0.3
    xdotool mouseup 1
    sleep 0.3
}

# misc
magnify() {
    size=$1
    clickOnPos 1175 970
    clickOnPos 1175 970
    clickOnPos 1175 970
    clickOnPos 1175 970
    for zoom in 50 75 100 125; do
        clickOnPos ${ELEMENTS["magnificationButton_X"]} ${ELEMENTS["magnificationButton_Y"]}
        if [ "$zoom" -eq "$1" ]; then
            break
        fi
    done
}

# GAME FUNCTIONS
#
login() {
    click "${LOGIN_LINK}"
    sleep 0.3
    focus "${EMAIL_INPUT}"
    sleep 0.3
    typeText "${USERNAME}"
    tab
    typeText "${PASSWORD}"
    enter
}

startGame() {
    WINDOW=$(xdotool search --name "Total Battle: Tactical War Game")
    if [ -z "$WINDOW" ]; then
        echo "No running session found..."
        WINDOW=$(xdotool search --name "Play free online")
        if [ -z "$WINDOW" ]; then
            echo "No window found. Opening..."
            xdg-open "$GAME_URL"
            #google-chrome --incognito --profile-directory=Default --app="$GAME_URL"
            sleep 5
            WINDOW=$(xdotool search --name "Total Battle: Tactical War Game")
            if [ -z "$WINDOW" ]; then
                WINDOW=$(xdotool search --name "Play free online")
                xdotool windowactivate $WINDOW
                sleep 0.3
                login
            fi
        else
            xdotool windowactivate $WINDOW
            sleep 0.3
            login
        fi
    fi
    xdotool windowactivate $WINDOW

}
closeSales(){
    clickOnPos ${ELEMENTS["salesCloseButton_X"]} ${ELEMENTS["salesCloseButton_Y"]}
    sleep 1
}

closeSpecialSales() {
    clickOnPos ${ELEMENTS["specialSalesCloseButton_X"]} ${ELEMENTS["specialSalesCloseButton_Y"]}
}

openMap() {
    clickOnPos ${ELEMENTS["worldMapButton_X"]} ${ELEMENTS["worldMapButton_Y"]}
    sleep 1
}

goToLocation() {
    clickOnPos ${ELEMENTS["coordinatesButton_X"]} ${ELEMENTS["coordinatesButton_Y"]}
    typeText $1
    tab
    typeText $2
    tab
    typeText $3
    enter
}

pasteCoords() {
    # 1280x1024
    clickOnPos 723 385 # copy coords
    clickOnPos 934 368 # close window
    clickOnPos 652 1000 # open chat
    clickOnPos 285 457 # click clan chat
    clickOnPos 622 882 # paste
    clickOnPos 559 661 # confirm
    clickOnPos 1103 334 # close chat

    # 2560x1440
    # clickOnPos 1471 2066 # open chat
    #clickOnPos 903 1265 # click clan chat
    #clickOnPos 1280 1838 # paste
    # clickOnPos 1205 1549 # confirm
    #clickOnPos 1918 1110 #close chat
}

getPreCropSnapshotCoords() {
    scale=$1
    x=$2
    y=$3
    offset_x=$4
    offset_y=$5

    template_x=81
    template_y=62

    template_x=$(expr 110 / 2)
    template_y=$(expr 103 / 2)

    set -x

    X_ORIG=$(echo "($x * $scale) + $template_x" | bc -l)
    original_size_y=$(echo "$y * $scale" | bc)
    #if (( $(echo "$original_size_y >= 720" | bc -l) )); then
    #    Y_ORIG=$(echo "(($y * $scale) * 2) + ($offset_y ) + ($template_y/2)" | bc -l)
    #else
    Y_ORIG=$(echo "($y * $scale) + $template_y" | bc -l)
    #fi
    echo "${X_ORIG} ${Y_ORIG}"
    set +x
}

isSampleInSnapshot() {

    snapshot=$1
    template=$2

    SAMPLE_SCALE="${SAMPLE_SCALE:-"40"}"
    THRESHOULD=${THRESHOULD:-12500}

    WIDTH=2560
    HEIGHT=1408
    OFFSET_X=280
    OFFSET_Y=200

    FRAME="${WIDTH}x${HEIGHT}+${OFFSET_X}+${OFFSET_Y}"

    # crop to frame
    #convert $frame -crop "$FRAME" -scale "${SAMPLE_SCALE}%" +repage "${snapshot}-cropped.png"
    convert $frame -scale "${SAMPLE_SCALE}%" +repage "${snapshot}-cropped.png"
    result="$(./compare_opencv.py -metric RMSE -subimage-search -dissimilarity-threshold 0.5 ${snapshot}-cropped.png ${template} ${frame}-result.png 2>&1)"

    score="$(echo $result |awk '{ print $1 }')"
    coords=$(echo $result |awk -F "@" '{ print $2 }' )
   
    logger "Score: $score ${frame}-result-0.png" 
    if (( $(echo "$score > $THRESHOULD" |bc -l) )); then
        return 1
    fi

    IFS="," read X Y <<< $(echo "${coords}")
    scale_float=$(echo "scale=2;1/0.${SAMPLE_SCALE}" |bc -l)
    getPreCropSnapshotCoords $scale_float $X $Y $OFFSET_X $OFFSET_Y
    return 0
}
