#!/bin/bash
echo " Привет, $(whoami)!"
echo " Сегодня: $(date '+%Y-%m-%d %H:%M')"
echo " Хост: $(hostname)"

if [ -d /var/www/html ]; then
    echo " Nginx установлен"
else
    echo " Nginx не найден"
fi
# v1.1 - added timestamp
# v1.1 - updated
