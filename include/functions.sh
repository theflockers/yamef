#!/bin/bash

. include/elements.sh
. include/jspaths.sh

# CONTROL FUNCTIONS
#
# input script using address bar 
click() {
    xdotool key ctrl+l
    sleep 0.3
    xdotool type "${1}.click();"
    sleep 0.3
    xdotool key Return
    sleep 0.5
}

clickOnPos() {
    xdotool mousemove $1 $2
    sleep 0.3
    xdotool click 1
    sleep 0.5
}

focus() {
    xdotool key ctrl+l
    sleep 0.3
    xdotool type "${1}.focus();"
    sleep 0.3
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


# GAME FUNCTIONS
#
login() {
    click "${LOGIN_LINK}"
    sleep 0.5
    focus "${EMAIL_INPUT}"
    sleep 0.5
    typeText "${USERNAME}"
    tab
    typeText "${PASSWORD}"
    enter
}

startGame() {
    WINDOW=$(xdotool search --name "Total Battle: Tactical War Game")
    if [ -z "$WINDOW" ]; then
        echo "No running session found.. trying to login"
        WINDOW=$(xdotool search --name "Play free online")
        if [ -z "$WINDOW" ]; then
            echo "No window found. Opening..."
            xdg-open "$GAME_URL"
            sleep 5
            WINDOW=$(xdotool search --name "Total Battle: Tactical War Game")
            if [ -z "$WINDOW" ]; then
                WINDOW=$(xdotool search --name "Play free online")
                xdotool windowactivate $WINDOW
                sleep 0.5
                login
            fi
        else
            xdotool windowactivate $WINDOW
            sleep 0.5
            login
        fi
    fi
    xdotool windowactivate $WINDOW

}
closeSales(){
    clickOnPos ${ELEMENTS["salesCloseButton_X"]} ${ELEMENTS["salesCloseButton_Y"]}
    sleep 1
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
