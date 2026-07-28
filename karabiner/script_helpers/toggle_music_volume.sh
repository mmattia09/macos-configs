#!/bin/bash

osascript <<EOF
tell application "Music"
	set currentVolume to sound volume
	if currentVolume < 100 then
		set sound volume to 100
	else
		set sound volume to 10
	end if
end tell
EOF
