#!/bin/bash

[ -f ~/.ssh/id_rsa ] || ssh-keygen -t rsa -b 2048 -N "" -f ~/.ssh/id_rsa
ssh-copy-id root@192.168.100.2
ssh-copy-id root@192.168.30.2
ssh-copy-id root@192.168.200.2
