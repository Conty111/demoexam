#!/bin/bash
# ══════════════════════════════════════════════
#  Bootstrap-скрипт для ISP
#  Устанавливает всё необходимое для запуска Ansible
#  Запуск: bash isp.sh
# ══════════════════════════════════════════════

set -e

dnf install -y wget git tar curl sshpass python3 python3-pip

dnf install -y ansible-core || pip3 install ansible-core

pip3 install paramiko netaddr jmespath

cd "$(dirname "$0")"
ansible-galaxy collection install -r requirements.yml --force

wget -O /tmp/ansible-eltex.zip 'https://docs.eltex-co.ru/download/attachments/584030895/ansible.zip?version=1&modificationDate=1741060301000&api=v2'
unzip /tmp/ansible-eltex.zip -d ./eltex-collection
cd ./eltex-collection 
ansible-galaxy collection build --force .
ansible-galaxy collection install --force eltex-esr-2.1.0.tar.gz
rm eltex-esr-2.1.0.tar.gz--force
