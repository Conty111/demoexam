# Demo Exam — Ansible Automation

Полная автоматизация демоэкзамена. После применения — никаких следов Ansible, всё выглядит как ручная настройка.

## Топология

```
                    ┌──────────┐
                    │   ISP    │  RedOS Server
                    │ enp0s3=WAN (NAT masquerade)
                    │ ens19→HQ │  172.16.1.1/28
                    │ ens20→BR │  172.16.2.1/28
                    └──┬───┬───┘
           172.16.1.0/28│   │172.16.2.0/28
                    ┌───┘   └───┐
                ┌───┴────┐  ┌───┴────┐
                │ HQ-RTR │  │ BR-RTR │  Eltex ESR
                │.1.2    │  │.2.2    │
                │gi1/0/1 │  │gi1/0/3 │
                └┬──┬──┬─┘  └──┬─────┘
                 │  │  │       │
    ┌────────────┘  │  └──┐    │
    │192.168.100/27 │     │    │192.168.30/28
┌───┴────┐  ┌──────┴┐ ┌──┴───┐ ┌───┴────┐
│ HQ-SRV │  │HQ-CLI │ │MGMT  │ │ BR-SRV │
│ .100.2 │  │DHCP   │ │.99/29│ │ .30.2  │
└────────┘  └───────┘ └──────┘ └────────┘

GRE Tunnel: 10.10.10.1/30 ←→ 10.10.10.2/30
OSPF: area 0.0.0.0, router-id 1.1.1.1 / 2.2.2.2
```

## Что настраивается

### Модуль 1 — Сетевка

| Хост | Задачи |
|------|--------|
| **ISP** | nftables NAT (masquerade enp0s3), IP forwarding, chrony NTP server (stratum 5) |
| **HQ-RTR** | 4 интерфейса, OSPF, GRE tunnel, NAT (SNAT), DHCP для CLI сети, маршруты |
| **BR-RTR** | 2 интерфейса, OSPF, GRE tunnel, NAT (SNAT), маршруты |

### Модуль 2 — Администрирование

| Хост | Задачи |
|------|--------|
| **Все Linux** | hostname, timezone, SELinux disabled, sshuser (uid 1010), SSH hardening (port 2024, banner) |
| **Все Linux** | chrony NTP client → ISP |
| **HQ-SRV** | DNS (BIND) с зоной au-team.irpo, RAID 0 (loop devices), NFS server (/raid/nfs) |
| **HQ-SRV** | Docker: site + mariadb (docker-compose), порт 8080 |
| **HQ-CLI** | NFS client mount |
| **BR-SRV** | Apache + PHP + MariaDB (web app), порт 80 |
| **ISP** | Nginx reverse proxy: docker.au-team.irpo → HQ-SRV:8080, web.au-team.irpo → BR-SRV:80 (htpasswd) |

### Модуль 3 — Nextcloud

| Хост | Задачи |
|------|--------|
| **BR-SRV** | Docker: Nextcloud + MySQL, порт 8081 |
| **ISP** | Nginx SSL proxy: nextcloud.au-team.irpo:443 → BR-SRV:8081 |
| **HQ-SRV** | DNS CNAME записи: docker, web, nextcloud → isp |

## Структура

```
├── ansible.cfg
├── site.yml                         # Главный playbook
├── requirements.yml                 # Galaxy collections
├── inventory/
│   ├── hosts.yml                    # IP-адреса (⚠️ заменить CHANGE_ME)
│   └── group_vars/all.yml           # Все переменные
└── roles/
    ├── common/tasks/main.yml        # Все Linux: hostname, tz, SELinux, ssh, chrony
    ├── isp/tasks/main.yml           # ISP: nftables, chrony server, nginx proxy
    ├── hq_srv/tasks/main.yml        # HQ-SRV: DNS, RAID, NFS, Docker
    ├── hq_cli/tasks/main.yml        # HQ-CLI: NFS client
    ├── br_srv/tasks/main.yml        # BR-SRV: Apache+PHP+MariaDB, Nextcloud
    ├── eltex_common/tasks/main.yml  # Eltex: hostname
    ├── hq_rtr/tasks/main.yml        # HQ-RTR: полная конфигурация ESR
    └── br_rtr/tasks/main.yml        # BR-RTR: полная конфигурация ESR
```

## Быстрый старт

```bash
# 1. Установить зависимости
ansible-galaxy collection install -r requirements.yml

# 2. Отредактировать inventory/hosts.yml — заменить CHANGE_ME

# 3. Запустить
ansible-playbook site.yml

# Или по отдельности:
ansible-playbook site.yml --limit isp
ansible-playbook site.yml --limit hq-srv
ansible-playbook site.yml --limit hq-cli
ansible-playbook site.yml --limit br-srv
ansible-playbook site.yml --limit hq-rtr
ansible-playbook site.yml --limit br-rtr
```

## Важно

- **Docker-образы** (`site:latest`, `mariadb:10.11`, `nextcloud`, `mysql`) должны быть предварительно загружены на серверы или доступны через registry
- На HQ-SRV файлы web-приложения (`dump.sql`, `index.php`, `logo.png`) должны лежать в `/home/user/web/`
- Пароли по умолчанию: `P@ssw0rd` — можно изменить в `inventory/group_vars/all.yml`
