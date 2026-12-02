#!/bin/bash
pgrep -x rofi >/dev/null && exit 0
# Launch picked apps in their own systemd scope (uwsm), not as children of rofi.
exec rofi -show drun -modi drun,run,window,filebrowser -run-command 'uwsm app -- {cmd}'
