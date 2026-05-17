#!/bin/bash

cd /vagrant

. include/functions.sh

. finder.config

GAME_URL="https://totalbattle.com/en"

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

startApp() {
    echo "Opening Game"
    startGame && sleep 15
    closeSales
    sleep 0.5
    closeSpecialSales
    sleep 0.5
    openMap
    sleep 0.5
    closeSales
    sleep 0.5
    magnify 100
}

main() {

    startApp

    # where to search for the tile
    declare -A squares
    squares=(
       ["248"]="140 70;60 240;35 450;19 500"
    )

    for kingdom in ${!squares[@]}; do

        IFS=";" read -a COORDS <<< "${squares[$kingdom]}"
        for((i=0;i<${#COORDS[@]};i++)); do
            goToLocation $kingdom ${COORDS[$i]}
    
            cols=7
            rows=14
    
            # snake moving
            convert src/rare-crypt-100.png -trim -scale "${SAMPLE_SCALE}%" +repage src/template.png
    
            for row in $(seq 1 $rows); do
                found=0
                if [ $(expr $row % 2) -ne 0 ]; then
                    for col in $(seq 1 $cols); do
                        frame=/dev/shm/${RANDOM}.png
                        scrot -u $frame
                        coords=$(isSampleInSnapshot "$frame" "src/template.png")
                        if [ $? -eq 0 ]; then
                            echo "🎯 Found at $coords (${frame}-cropped.png)"
                            clickOnPos $(echo $coords)
                            pasteCoords
                            found=1
                            break
                        fi
                        rm -f $frame $frame-cropped.png
                        moveright
                    done
                    if [ $found -eq 1 ]; then
                        break
                    fi
    
                    if (( $col == $cols )); then
                        movedown
                        movedown
                        movedown
                        movedown
                    fi
                else 
                    for col in $(seq 1 $cols); do
                        frame=/dev/shm/${RANDOM}.png
                        scrot -u $frame
                        coords=$(isSampleInSnapshot "$frame" "src/template.png")
                        if [ $? -eq 0 ]; then
                            echo "🎯 Found at $coords (${frame}-cropped.png)"
                            clickOnPos $(echo $coords)
                            pasteCoords
                            found=1
                            break
                        fi
                        rm -f $frame $frame-cropped.png
                        moveleft
                    done
                    if [ $found -eq 1 ]; then
                        break
                    fi

                    if (( $col == $cols )); then
                        movedown
                        movedown
                        movedown
                        movedown
                    fi
    
                fi
            done
        done
        #searchForElement "${SPRITES["mercsExchange"]}"
    done
}

main
