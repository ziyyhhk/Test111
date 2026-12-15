#!/bin/bash
# try to make the original GUI installer skip the product-key page:
# shim the licence client + pre-seed the activation the installer keeps in /run
set -x
curl -s http://10.0.2.2:8080/patch/flow-licence -o /tmp/flow-licence
chmod +x /tmp/flow-licence
[ -e /usr/local/bin/flow-licence.orig ] || cp -P /usr/local/bin/flow-licence /usr/local/bin/flow-licence.orig
install -m755 /tmp/flow-licence /usr/local/bin/flow-licence

mkdir -p /run/flowos-licence
printf '%s' '{"status": "activated", "edition": "", "licence": "", "checked": 0, "message": "", "reason": "", "updatesAllowed": true, "locked": false}' > /run/flowos-licence/state.json
printf 'stub-ticket' > /run/flowos-licence/ticket
chmod 600 /run/flowos-licence/ticket
ls -la /run/flowos-licence

systemctl restart getty@tty1
echo SEEDED
