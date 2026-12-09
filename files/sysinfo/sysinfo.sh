#!/bin/bash
# Prints what the process inside the container can see about itself.
source /etc/os-release
echo "image OS : $PRETTY_NAME"
echo "hostname : $(cat /proc/sys/kernel/hostname)"
echo "user     : uid $(id -u), gid $(id -g)"
echo "kernel   : $(uname -r)   <- shared with the host"
echo "processes: $(ls -d /proc/[0-9]* | wc -l) visible"
