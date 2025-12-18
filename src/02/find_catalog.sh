#!/bin/bash

# Using /usr/local for shuf as it might not be in default PATH on some systems.
# The 'Permission' exclusion is redundant if 2>/dev/null is used effectively.
array=$(find / -mindepth 4 -maxdepth 4 -type d 2> /dev/null -perm /g+w,u+w | grep -v -E "(/bin/|/sbin/|/sys/|/snap/)" | shuf -n 1500)