#!/bin/bash

# input script using address bar 
click() {
    xdotool key ctrl+l
    sleep 0.3
    xdotool type "${1}.click()"
    xdotool key Return
    sleep 0.5
}

input() {
    xdotool key ctrl+l
    sleep 0.3
    xdotool type "${1}.focus()"
    xdotool key Return
    sleep 0.5
    xdotool type "$2"
}

# send Tab key
tab(){
    xdotool key Tab
}

# send Return key
enter(){
    xdotool key Return
}
