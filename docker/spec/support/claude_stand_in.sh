#!/bin/bash
printf '\033[2J\033[H'
echo "stand-in ready"
while read -rn 1 key; do
  echo "got $key"
  [ "$key" = q ] && break
done
