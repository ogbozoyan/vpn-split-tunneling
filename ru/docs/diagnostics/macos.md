# Проверка маршрутизации на macOS

**Русский** · [English](../../../eng/docs/diagnostics/macos.md)

[К руководству](../../../README.md) · [Исходный код скрипта](../../../scripts/macos/vpn-check.sh)

## Сравнение двух запусков

Скачайте репозиторий и откройте его каталог в Terminal. Скрипт использует штатные утилиты macOS, не меняет настройки и не требует sudo. Он обращается к внешним сайтам, которые увидят IP соответствующего выхода. В отчёте будут публичные IP и сетевые параметры. Храните его локально.

Без параметров скрипт выводит сообщения по-русски. Для английского вывода укажите `--lang en`. Для сравнения двух запусков используйте один язык.

1. Отключите VPN и выполните первую команду.
2. Включите VPN в режиме TUN, сохранив ту же сеть. Выполните две оставшиеся команды.

```bash
bash scripts/macos/vpn-check.sh --lang ru 2>&1 | tee baseline.txt
```

```bash
bash scripts/macos/vpn-check.sh --lang ru 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

| Вывод | Как читать |
|---|---|
| internet-lab.ru и whatismyip.ru | Ожидается исходный адрес провайдера при стабильном IP |
| ipify, ifconfig.me и ipinfo.io | Ожидается адрес VPN. Разные выходные адреса у одного провайдера возможны |
| api6.ipify.org | Публичный IPv6 провайдера при активном VPN требует проверки. Ошибка запроса сама по себе ничего не доказывает |
| DoH | OK означает успешное HTTPS-соединение и HTTP 200 с типом DNS-сообщения. Ответ DNS внутри пакета не проверяется |
| HTTP | Время DNS, TCP и total отсчитывается от старта. Коды 301 или 403 сами по себе не указывают на ошибку маршрутизации |

Скрипт показывает наблюдения. Он не знает, какой IP принадлежит вашему провайдеру. Если работает только системный прокси, curl может пройти мимо него. Для проверки конкретного локального SOCKS-порта замените 1080 на порт клиента.

```bash
curl -q --proxy socks5h://127.0.0.1:1080 --max-time 10 https://api.ipify.org
```

## Ручная проверка

### Внешний IP и перенаправления

```bash
curl -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -4fsS --max-time 10 https://api.ipify.org -w '\n'
curl -6fsS --max-time 10 https://api6.ipify.org -w '\n'
curl -sSL --max-time 15 -o /dev/null -w '%{url_effective}\n' https://2ip.ru/
```

### Интерфейсы и системные маршруты

```bash
networksetup -listallhardwareports
scutil --nwi
ifconfig | grep -A 5 '^utun'
route -n get default
route -n get 77.88.8.8
route -n get 1.1.1.1
netstat -rn -f inet
netstat -rn -f inet6
```

Один и тот же utun для двух адресов допустим. Клиент может решить, куда отправить соединение, уже после получения пакета от системы. Итоговый выход проверяйте по внешнему IP и журналу клиента.

### DNS и прокси

```bash
scutil --dns
scutil --proxy
networksetup -getdnsservers Wi-Fi
networksetup -getsocksfirewallproxy Wi-Fi
dscacheutil -q host -a name yandex.ru
dig @77.88.8.8 yandex.ru +tries=1 +time=3
dig @1.1.1.1 google.com +tries=1 +time=3
```

При другом имени сетевой службы замените Wi-Fi. Команды dig специально отправляют обычные DNS-запросы указанным серверам. Не запускайте их во время поиска фоновых запросов на порту 53. Для проверки выбора резолвера внутри VPN-клиента смотрите его журнал. Скрипт проверяет доступность двух DoH-серверов отдельными запросами.

### Наблюдение за соединениями

```bash
nettop
lsof -nP -iTCP -sTCP:ESTABLISHED
```

Для своей сети можно проверить трафик на физическом интерфейсе. Подставьте имя устройства из networksetup вместо en0. Запускайте по одной команде, остановка через Ctrl+C. В другой вкладке откройте проверяемый сайт.

```bash
sudo tcpdump -ni en0 'udp port 53 or tcp port 53'
sudo tcpdump -ni en0 'host 77.88.8.8 and port 443'
sudo tcpdump -ni en0 'host 1.1.1.1 and port 443'
```

В профиле Happ ожидается прямое соединение с Яндекс DNS для Direct. При проксировании Cloudflare физический интерфейс обычно показывает соединение с VPN-сервером. Кэш, другие приложения и фоновые запросы влияют на результат. Пустой вывод не подтверждает отсутствие утечек.

[Справка curl](https://curl.se/docs/manpage.html) · [Руководство Apple по tcpdump](https://developer.apple.com/documentation/network/recording-a-packet-trace)
