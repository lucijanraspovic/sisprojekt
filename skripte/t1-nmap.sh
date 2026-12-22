#!/bin/bash
nmap -Pn -p 1-10000 --open 192.168.100.10 192.168.100.20 | grep -E "report|open"
