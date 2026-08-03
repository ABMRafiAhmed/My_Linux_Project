#!/bin/bash
# Define variables using command substitution
USER_NAME=$(whoami)
CURRENT_DATE=$(date)
CURRENT_DIR=$(pwd)

clear
echo "========================================================"
echo "                SYSTEM SUPPORT LOG                      "
echo "========================================================"
echo "Logged in User : $USER_NAME"
echo "Execution Time : $CURRENT_DATE"
echo "Working Folder : $CURRENT_DIR"
echo "======================================================="


if [ -d "logs" ]
then
   echo "Log Directory Found. Ready to save telemetry."
else 
    echo "Log Directory Missing, Creating log directory now..."
    mkdir logs
fi

echo "Report generated at $CURRENT_DATE by $USER_NAME" >> logs/activity.log
echo "Log saved to logs/activity.log"

echo "-------------------------------------------------------------------"
echo "                            MEMORY TELEMETRY                       "
echo "-------------------------------------------------------------------"
free -h

