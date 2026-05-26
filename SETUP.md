# Подготовка ISP к запуску Ansible

Этот файл описывает, что нужно сделать на ISP **до** запуска playbook.

## 1. Установить зависимости

```bash
# Включить EPEL (если не включён)
dnf install -y git epel-release ansible-core python3-pip

# Установить необходимые Python-библиотеки
pip3 install paramiko netaddr
```

## 2. Установить Ansible Galaxy collections

```bash
cd ./demoexam
ansible-galaxy collection install -r requirements.yml
```

## 3. Настроить SSH-доступ к хостам

Ansible подключается к удалённым хостам по SSH. Нужно обеспечить доступ **от root@ISP** ко всем Linux-хостам.

```bash
# Сгенерировать SSH-ключ (если нет)
ssh-keygen -t rsa -b 2048 -N "" -f ~/.ssh/id_rsa

# Скопировать ключ на все Linux-хосты
ssh-copy-id root@192.168.100.2    # HQ-SRV
ssh-copy-id root@192.168.200.3    # HQ-CLI (если уже получил IP по DHCP)
ssh-copy-id root@192.168.30.2     # BR-SRV
```

> **Примечание:** HQ-CLI получает IP по DHCP от HQ-RTR. Если DHCP ещё не настроен,
> сначала запустите playbook для HQ-RTR (`ansible-playbook site.yml --limit hq-rtr`),
> затем настройте SSH-доступ к HQ-CLI.

## 4. Подготовить Docker-образы (для HQ-SRV и BR-SRV)

На HQ-SRV должны быть загружены Docker-образы:
```bash
# На HQ-SRV:
docker load < /path/to/site_latest.tar
docker load < /path/to/mariadb_latest.tar
```

На BR-SRV должны быть загружены Docker-образы:
```bash
# На BR-SRV:
docker load < /path/to/nextcloud.tar
docker load < /path/to/mysql.tar
```

## 5. Подготовить web-файлы (для BR-SRV)

На BR-SRV в `/home/user/web/` должны лежать:
- `dump.sql` — дамп базы данных
- `index.php` — главная страница
- `logo.png` — логотип

## 6. Запуск

```bash
cd /root/demoexam

# Проверить подключение ко всем хостам
ansible all -m ping

# Запустить всё
ansible-playbook site.yml

# Или по отдельности (рекомендуемый порядок):
ansible-playbook site.yml --limit isp       # 1. Сначала ISP (NTP сервер, NAT)
ansible-playbook site.yml --limit hq-rtr    # 2. HQ-RTR (маршрутизация, DHCP)
ansible-playbook site.yml --limit br-rtr    # 3. BR-RTR (маршрутизация)
ansible-playbook site.yml --limit hq-srv    # 4. HQ-SRV (DNS, RAID, NFS, Docker)
ansible-playbook site.yml --limit hq-cli    # 5. HQ-CLI (NFS client)
ansible-playbook site.yml --limit br-srv    # 6. BR-SRV (Apache, Nextcloud)
```
