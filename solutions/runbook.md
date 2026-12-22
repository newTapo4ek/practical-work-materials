# Runbook практических работ (кроме ЛК-7)

> Выполнять только в учебных ВМ. Сначала snapshot. Подставлять реальные IP/фамилию/интерфейсы. Примеры не являются фактическим выводом выполнения.

## ЛК-4 — файлы
```bash
ls -la /
find /etc -type d -size +1k -print
mkdir -p projects/web/{css,js}
mkdir -p /tmp/lk4-src /tmp/lk4-copy
touch /tmp/lk4-src/{file1,file2,file3,file4,file5}.txt
cp /tmp/lk4-src/file*.txt /tmp/lk4-copy/
for f in /tmp/lk4-copy/file*.txt; do mv -- "$f" "/tmp/lk4-copy/bak_${f##*/}"; done
install -m 600 /dev/null private.txt
chmod 700 private.txt
printf '#!/bin/bash\necho Hello, world!\n' > hello.sh
chmod u+x hello.sh
./hello.sh
find /var -type f -name '*.log' -print > report.txt
tar -czf home.tar.gz "$HOME"
tar -tzf home.tar.gz
```
Удаление выполнять только для собственных тестовых файлов. Владельца файла меняйте через chown только в учебной ВМ.

## ЛК-4-Д — скрипт проектов
Создать `projects.txt` (по одному имени проекта в строке), затем:
```bash
bash solutions/scripts/project_setup.sh projects.txt tokens.txt
```
Скрипт пропускает существующие каталоги и не создаёт для них новые токены.

## ЛК-5 — процессы и /proc
```bash
ps aux
echo $$
cat /proc/$$/status
ls -l /proc/$$/fd
ps axjf
sleep 300 &
jobs -l
renice 5 -p PID
```
Для `top` используйте сортировку по памяти (M). Бесконечный цикл остановить Ctrl-C; не оставлять тестовые процессы работающими.

## ЛК-8 — права, аудит, AppArmor
Создать структуру /srv/web, затем назначить владельца www-data:www-data (сначала проверить наличие учётной записи). Создать группы только если их нет:
```bash
getent group devs >/dev/null || sudo groupadd devs
getent group adm >/dev/null || sudo groupadd adm
sudo chmod 755 /srv/web/public
sudo chgrp devs /srv/web/private
sudo chmod 2770 /srv/web/private
sudo chgrp adm /srv/web/logs
sudo chmod 775 /srv/web/logs
find / -xdev -type f -perm -4000 -ls 2>/dev/null
ls -l /usr/bin/passwd
```
Задание отдельно требует sticky bit на public после установки 777: `chmod 1777 /srv/web/public`. Audit rules используют /etc/passwd, /etc/shadow, /etc/sudoers и /etc/openssh/sshd_config (проверьте фактический путь sshd_config в дистрибутиве). Применять auditd и AppArmor только при наличии пакетов/поддержки. Изменение GRUB и перезагрузка — только с консолью гипервизора.

## ЛК-9 — перенаправления, конвейеры, FD
Сохранить команды и результаты в otchet.txt. Основные формы:
```bash
mkdir -p project/src/{a,b,c,d}/{2025,2026}
rmdir project/src/{a,b,c,d}/2025
touch project/src/2026/file_{01..10}.log
rm project/src/2026/file_{02,04,06,08,10}.log
ls project/src/2026 > list.txt
echo '--- END ---' >> list.txt
echo 'Привет!' > hello.txt
cat < hello.txt
ls /НЕСУЩЕСТВУЮЩИЙ 2> errors.log
ls /etc /НЕСУЩЕСТВУЮЩИЙ &> both.log
printf '%s\n' project/src/2026/file_*.log | sort -r | head -3 > top3.txt
grep '/bin/bash$' /etc/passwd | wc -l > bash_users.txt
```
Сложные конвейеры должны соответствовать числу сегментов из исходного задания; нумерация в PDF содержит повторный пункт 11. Для задания «первые 50 файлов» используйте:
```bash
find /etc -type f -print 2>/dev/null | sort | head -50 | xargs -r grep -Ilw root 2>/dev/null | sort -u | wc -l
```
FD-скрипт: `bash solutions/scripts/fd_counter.sh 1`; для stdin: `bash solutions/scripts/fd_counter.sh < input.txt`; для stdout: `bash solutions/scripts/fd_counter.sh < input.txt > output.txt`; для pipe: `bash solutions/scripts/fd_counter.sh < input.txt | grep --line-buffered 1 > output.txt &`. PID и FD смотрите в `/proc/PID/fd`.

## ЛК-10 — systemd
Пользователь monitor должен быть обычным, не системным:
```bash
getent group monitor >/dev/null || sudo groupadd monitor
id monitor >/dev/null 2>&1 || sudo useradd -m -g monitor monitor
sudo install -d -o monitor -g monitor -m 0755 /opt/monitor/bin /opt/monitor/logs
sudo install -o monitor -g monitor -m 0755 solutions/scripts/check_disk.sh /opt/monitor/bin/check_disk.sh
sudo install -o monitor -g monitor -m 0755 solutions/scripts/monitor_loop.sh /opt/monitor/bin/monitor_loop.sh
```
Скопировать unit-файлы из `solutions/configs/` в /etc/systemd/system/, затем:
```bash
sudo -u monitor /opt/monitor/bin/check_disk.sh
sudo systemctl daemon-reload
sudo systemctl start check-disk.service
systemctl status check-disk.service
sudo systemctl enable --now monitor.service
sudo systemctl enable --now check-disk.timer
systemctl list-timers --all
journalctl -u check-disk.service -u monitor.service
```
oneshot после выполнения ожидаемо имеет состояние inactive (dead). Перезапуск monitor.service проверять только на учебной ВМ.

## ЛК-12 и ЛК-17 — Ansible/Chrony
Установить Ansible, заполнить inventory реальным IP напарника и настроить ключевой SSH-доступ. Установить `community.general`, выполнить ping, `ansible-playbook --check --diff`, затем playbook только на согласованной машине. На NTP-сервере настроить два upstream pool, `allow` для реальной лабораторной подсети и `local stratum 5`; клиент должен обращаться к IP сервера. Стратум при доступном upstream зависит от фактического upstream и не гарантируется одним шаблоном.

## ЛК-16 — ALT Linux / Alterator
Нужна ALT Linux VM и физический браузер в той же сети. Пакеты, порт ahttpd, пользователи, timezone и NTP настраивать по PDF. Статический IP 192.168.1.50/24, gateway 192.168.1.1 и DNS 8.8.8.8/8.8.4.4 применять только после проверки, что адресация свободна и согласована. Firewall/FTP проверять из веб-интерфейса.

## ЛК-18/19 — RAID
Нужно ровно семь дополнительных пустых учебных дисков. Сначала сверить `lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,MODEL`. План в `solutions/configs/raid-plan.txt` использует примерные имена устройств и НЕ должен выполняться до точной идентификации дисков. mdadm create и mkfs уничтожают данные. После создания проверить /proc/mdstat, mdadm --detail, blkid, UUID в fstab и mount после перезагрузки.

## ПР-1 — управление файлами
Операции идут внутри /etc/test, поэтому используйте sudo и точную вложенную структуру из задания. После каждого mv/cp проверяйте ls. Удалять только созданный учебный каталог student.

## ПР-2 — группы и пользователи
Проверить свободны ли GID 1111/2222/3333 через getent group; создавать группы только при свободных ID. Создать 20 пользователей std1…std20 с домашними каталогами и заданными группами; prepod — UID 2000, teacher primary group. Пароль задать интерактивно через passwd. Не выдавать sudo всей группе без требования задания и проверки политики.

## ПР-3 — SSH
Установить openssh-server, создать пользователей, сгенерировать Ed25519 key pair и передавать только публичный ключ. Перед изменением порта на 871 или AllowUsers проверить конфиг через `sshd -t`, оставить открытой консоль гипервизора и проверить доступ новым соединением до закрытия старого. PasswordAuthentication no включать только после проверки ключевого входа. SFTP: `sftp -P 871 guest@HOST`.

## ПР-4 — DNS/BIND
Заменить SURNAME, VM_IPV4, FRIEND_IP и reverse last octet в шаблонах. Создать зоны и проверить `named-checkconf`, `named-checkzone`, `dig @127.0.0.1 SURNAME.com`. AXFR разрешать только точному IP напарника. DNSSEC private keys не публиковать. Конфигурационные пути BIND различаются между Debian/ALT Linux — сверить пакет и layout до установки.
