#!/bin/bash

. include/functions.sh
. include/elements.sh
. include/jspaths.sh

. finder.config

GAME_URL="https://totalbattle.com/en"

login() {
    WINDOW=$(xdotool search --name "Tactical War Game")
    if [ -z "$WINDOW" ]; then
        echo "No running session found.. trying to login"
        WINDOW=$(xdotool search --name "Play free online")
        if [ -z "$WINDOW" ]; then
            echo "No window found. Opening..."
            xdg-open "$GAME_URL"
            sleep 5
            WINDOW=$(xdotool search --name "Play free online")
        fi
        xdotool windowactivate $WINDOW
        sleep 1
        click "${LOGIN_LINK}"
        input "${EMAIL_INPUT} "${USERNAME}"
        tab
        input "${PASSWORD_INPUT}" ${PASSWORD}"
        enter
    fi

}

login
