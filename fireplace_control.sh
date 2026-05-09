#!/bin/bash

#
# Copyright (C) 2026 Jeff Sharkey, http://jsharkey.org/
# All Rights Reserved.
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

# Usage: ./fireplace_control.sh [flame_level] [fan_level]

# The RF protocol from the Honeywell HS9-RT8220A remote to the RV8310E
# fireplace gas controller is transmitted around 303.86Mhz and was
# reverse engineered below using a Bond Bridge. It consists of a preamble,
# and then a pattern for the flame setting 0-7, and a pattern fan setting
# 0-7.  When the input arguments request both settings as "0" then this
# script sends a special "off" signal.

# This script could possibly also work with FCC ID of HS9-RT8220A and
# HS9-RT8220A, and has been used by many fireplace brands such as
# Vermont Castings.

# https://bondhome.io/product/bond-bridge/

# IP address of Bond Bridge
bond_ip="192.168.0.0"
# Auth token for Bond Bridge
bond_header="BOND-Token: REDACTED"

prefix="00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000FFFF0000FFFF00FF00FF0000FFFF0000FFFF00FF00FF0000FFFF00FF00FFFF0000FF0000FFFF00FFFF0000FFFF0000FF0000FFFF00FF00FF00FF0000FF00FFFF00FF00FF0000FFFF0000FFFF00FF00FF0000FF00FFFF00FF0000FFFF0000FFFF00FF00FF00FF0000FFFF00FF"

if [[ $1 -eq 0 ]]; then
    flame1="0000FF00FFFF00FF00FF"
    flame2="00FF0000FFFF00FF00FF"
elif [[ $1 -eq 1 ]]; then
    flame1="00FF0000FFFF00FF00FF"
    flame2="0000FF00FF00FFFF00FF"
elif [[ $1 -eq 2 ]]; then
    flame1="0000FF00FF00FFFF00FF"
    flame2="00FF0000FF00FFFF00FF"
elif [[ $1 -eq 3 ]]; then
    flame1="00FF0000FF00FFFF00FF"
    flame2="0000FFFF00FF00FF00FF"
elif [[ $1 -eq 4 ]]; then
    flame1="0000FFFF00FF00FF00FF"
    flame2="00FF00FF00FF00FF00FF"
elif [[ $1 -eq 5 ]]; then
    flame1="00FF00FF00FF00FF00FF"
    flame2="0000FFFF0000FFFF00FF"
elif [[ $1 -eq 6 ]]; then
    flame1="0000FFFF0000FFFF00FF"
    flame2="00FF00FF0000FFFF00FF"
elif [[ $1 -eq 7 ]]; then
    flame1="0000FF00FFFF00FF00FF"
    flame2="0000FF00FFFF00FF00FF"
fi

if [[ $2 -eq 0 ]]; then
    fan1="00FF0000FFFF0000FFFF"
    fan2="00FF0000FF00FFFF00FF"
elif [[ $2 -eq 1 ]]; then
    fan1="0000FF00FF00FF00FFFF"
    fan2="0000FFFF00FF00FF00FF"
elif [[ $2 -eq 2 ]]; then
    fan1="00FF0000FF00FF00FFFF"
    fan2="00FF00FF00FF00FF00FF"
elif [[ $2 -eq 3 ]]; then
    fan1="0000FFFF00FF0000FFFF"
    fan2="0000FFFF0000FFFF00FF"
elif [[ $2 -eq 4 ]]; then
    fan1="00FF00FF00FF0000FFFF"
    fan2="00FF00FF0000FFFF00FF"
elif [[ $2 -eq 5 ]]; then
    fan1="0000FFFF0000FF00FFFF"
    fan2="0000FF00FFFF0000FFFF"
elif [[ $2 -eq 6 ]]; then
    fan1="00FF00FF0000FF00FFFF"
    fan2="00FF0000FFFF0000FFFF"
elif [[ $2 -eq 7 ]]; then
    fan1="0000FF00FFFF00FF00FF"
    fan2="0000FF00FF00FF00FFFF"
fi

if [[ $1 -eq 0 && $2 -eq 0 ]]; then
    flame1="0000FF00FFFF00FF00FF"
    flame2="0000FF00FFFF00FF00FF"
    fan1="0000FF00FFFF00FF00FF"
    fan2="0000FF00FF00FF00FFFF"
fi

data="$prefix$flame1$fan1$flame2$fan2"

curl -X PUT -H $auth_header -H "Content-Type: application/json" -d "{\"freq\":303860,\"modulation\":\"OOK\",\"encoding\":\"hex\",\"bps\":40000,\"reps\":32,\"use_scan\":false,\"data\":\"$data\"}" http://$bond_ip/v2/signal/tx
