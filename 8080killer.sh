#!/bin/bash

# Target port
PORT=8080

# Check for Administrator privileges by trying to write to a system directory
if ! [ -w "$WINDIR/system32" ]; then
    echo "Requesting Administrator privileges..."
    # Re-run the script with elevated powershell
    powershell.exe -Command "Start-Process bash -ArgumentList '\"$0\"' -Verb RunAs"
    exit 0
fi

# Find the PID listening on the port
# (Using Windows' netstat since it's a Windows process)
PID=$(netstat.exe -ano | grep "LISTENING" | grep ":$PORT" | awk '{print $5}' | head -n 1)

# Clean up any carriage returns from Windows output
PID=$(echo "$PID" | tr -d '\r')

if [ -z "$PID" ]; then
    echo "No process found listening on port $PORT."
else
    echo "Found process on port $PORT with PID: $PID. Terminating..."
    # Force kill the process
    taskkill.exe /F /PID "$PID"
    echo "Process $PID killed successfully."
fi

# Keep the window open for 3 seconds if it popped up a new terminal
sleep 3