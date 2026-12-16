#!/bin/sh

/usr/bin/quickshell \
    -p /etc/greetd/midnight-authentication/shell.qml

/usr/bin/niri msg action quit --skip-confirmation
