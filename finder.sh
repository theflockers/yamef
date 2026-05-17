#!/bin/bash

. include/functions.sh

. finder.config

GAME_URL="https://totalbattle.com/en"

main() {
    echo "Opening Game"
    startGame && sleep 20
    closeSales
    closeSpecialSales
    openMap
    closeSales
    goToLocation 241 100 100

    cols=15
    rows=15

    # snake moving


    for row in $(seq 1 $rows); do
        if [ $(expr $row % 2) -ne 0 ]; then
            for col in $(seq 1 $cols); do
                frame=tmp/$$.png
                moveright
                scrot -u $frame 
                convert -resize 50% $frame
            done
            if (( $col == $cols )); then
                movedown
                movedown
                movedown
                movedown
            fi
        else 
            for col in $(seq 1 $cols); do
                moveleft
            done
            if (( $col == $cols )); then
                movedown
                movedown
                movedown
                movedown
            fi

        fi
    done
    #searchForElement "${SPRITES["mercsExchange"]}"

}

main
