#!/bin/bash
# sample the process table for 40 s while the installer processes a key
rm -f /tmp/spawn.log
for i in $(seq 1 400); do
    ps -eo pid,ppid,comm,args --noheader \
        | grep -E 'licence|pkexec|flow|curl|wget|python|sh -c' >> /tmp/spawn.log
    sleep 0.1
done
sort -u /tmp/spawn.log -o /tmp/spawn.log
