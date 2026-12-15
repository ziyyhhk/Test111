#!/bin/bash
# attach strace to the running FlowOS shell to see what it reads
pid=$(pgrep -f flow-shell-native | head -1)
echo "PID=$pid"
strace -f -p "$pid" -e trace=openat,execve,readlink -o /tmp/tr.log &
echo $! > /tmp/strace.pid
sleep 1
echo TRACING
