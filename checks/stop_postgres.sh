#!/bin/sh
exec su postgres -c "$1/pg_ctl -D $2 -m immediate stop"
