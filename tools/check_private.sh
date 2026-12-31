#!/bin/bash
# Stops a commit that holds the username, the computer's name, a home path or an email address.
# Switch it on once:  ln -s ../../tools/check_private.sh .git/hooks/pre-commit
U=$(id -un); M=$(cat /sys/class/net/*/address 2>/dev/null | grep -v 00:00:00:00:00:00 | paste -sd'|')
bad=$(git diff --cached --name-only --diff-filter=ACMR -z | xargs -0 -r -I{} sh -c 'git show ":$1" | grep -aqiE "$2" && echo "$1"' _ {} "/home/[a-z]+/|\b$U\b|[a-z0-9._]+@(gmail|outlook|hotmail|yahoo|icloud)\.|$M")
[ -z "$bad" ] && exit 0
echo "STOP: personal details in:"; echo "$bad"; exit 1
