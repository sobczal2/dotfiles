#!/bin/bash
pgrep -x wlogout >/dev/null && exit 0
exec wlogout --protocol layer-shell -b 5 -T 400 -B 400
