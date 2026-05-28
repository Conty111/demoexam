# Подготовка к запуску

Все команды выполняются на **ISP**.

## 1. Установить Ansible

```bash
dnf install -y ansible-core python3-pip sshpass git
pip3 install paramiko netaddr jmespath
```

## 2. Установить Ansible-коллекции

```bash
cd /root/demoexam
ansible-galaxy collection install -r requirements.yml --force

# Eltex ESR (https://docs.eltex-co.ru/pages/viewpage.action?pageId=584030895)
ansible-galaxy collection install eltex.esr --force

# Если eltex.esr нет в Galaxy — скачать и установить вручную:
# wget -O /tmp/ansible-eltex.zip "https://docs.eltex-co.ru/download/attachments/584030895/ansible.zip?version=1&api=v2"
# unzip /tmp/ansible-eltex.zip -d /tmp/eltex-collection
# ansible-galaxy collection install /tmp/eltex-collection/eltex-esr-*.tar.gz --force
```

## 3. Настроить SSH-доступ

```bash
[ -f ~/.ssh/id_rsa ] || ssh-keygen -t rsa -b 2048 -N "" -f ~/.ssh/id_rsa
ssh-copy-id root@192.168.100.2    # HQ-SRV
ssh-copy-id root@192.168.30.2     # BR-SRV
# ssh-copy-id root@192.168.200.2  # HQ-CLI (после настройки DHCP на HQ-RTR)
```

## 4. Предустановить пакеты

```bash
ansible-playbook preinstall.yml
```

## 5. Подготовить файлы из Additional.iso

```bash
# Docker-образы → BR-SRV
scp /mnt/docker/site_latest.tar root@192.168.30.2:/home/user/docker/
scp /mnt/docker/mariadb_latest.tar root@192.168.30.2:/home/user/docker/

# Web-файлы → HQ-SRV
scp -r /mnt/web root@192.168.100.2:/home/user/web/
```

## 6. Запуск

```bash
ansible-playbook site.yml
```
