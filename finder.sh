#!/bin/bash

. include/functions.sh

. finder.config

GAME_URL="https://totalbattle.com/en"

main() {
    echo "Opening Game"
    startGame && sleep 20
    closeSales
    # need to close again after open map
    openMap
    closeSales
    goToLocation 241 100 100
}

main
