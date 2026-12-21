**Русский** · [English](../../../eng/docs/diagnostics/macos.md) · [К руководству](../../../README.md)

# Проверка маршрутизации на Mac

Для [быстрой проверки IP](../../../README.md#готовые-скрипты) достаточно двух команд. Если в браузере всё работает, а в
Терминале виден IP провайдера, начните с [настроек прокси](#браузер-и-терминал-показывают-разные-ip).

## Сравнение двух запусков

[Скрипт vpn-check.sh](../../../scripts/macos/vpn-check.sh) обращается к внешним сайтам и выводит сетевые настройки. Для
запуска хватит штатных утилит macOS. Отчёты содержат ваши IP-адреса.

[Скачайте архив проекта](https://github.com/ogbozoyan/vpn-split-tunneling/archive/refs/heads/main.zip), распакуйте его и
откройте папку с файлом `README.md` и каталогом `scripts` в Терминале. Отключите VPN и сохраните первый отчёт.

```bash
bash scripts/macos/vpn-check.sh --lang ru 2>&1 | tee baseline.txt
```

Подключитесь к VPN в той же сети. Сохраните второй отчёт и сравните файлы.

```bash
bash scripts/macos/vpn-check.sh --lang ru 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

В выводе `diff` строки с `-` относятся к первому запуску, с `+` — ко второму. Совпадающие строки могут не попасть в
вывод.

| Строки отчёта                         | Что искать                                                                                                                      |
|---------------------------------------|---------------------------------------------------------------------------------------------------------------------------------|
| internet-lab.ru, whatismyip.ru        | IP провайдера сохранился                                                                                                        |
| api.ipify.org, ifconfig.me, ipinfo.io | Адрес сменился на IP VPN                                                                                                        |
| api6.ipify.org                        | Если виден публичный IPv6 провайдера, проверьте маршрутизацию IPv6. Ошибка запроса не даёт ответа                               |
| DoH                                   | `OK 200` означает, что сервер ответил по HTTPS с типом `application/dns-message`. Выбор DNS в клиенте проверяйте по его журналу |
| HTTP                                  | DNS, TCP и total отсчитываются от начала запроса. Складывать их не нужно                                                        |

## Браузер и Терминал показывают разные IP

`curl` может обходить системный прокси. Посмотрите настройки macOS и переменные окружения Терминала.

```bash
scutil --proxy
networksetup -getsocksfirewallproxy Wi-Fi
env | grep -iE '^(https?|all|no)_proxy=' | cut -d= -f1
```

Если клиент уже слушает локальный SOCKS-порт, подставьте его вместо `1080`. Включать общий доступ к прокси по сети не
требуется.

```bash
curl -q --proxy socks5h://127.0.0.1:1080 --max-time 10 https://api.ipify.org
```

## Куда ведёт 2ip.ru

Команда следует за перенаправлениями и печатает конечный URL.

```bash
curl -q -sSL --max-time 15 -o /dev/null -w '%{url_effective}\n' https://2ip.ru/
```

## Какой интерфейс выбрала macOS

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

Оба адреса могут попасть в один `utun`. VPN-клиент получает пакеты через этот интерфейс и уже затем решает, какие из них
отправить напрямую.

## Куда уходят DNS-запросы

```bash
scutil --dns
networksetup -getdnsservers Wi-Fi
dscacheutil -q host -a name yandex.ru
```

Первые две команды показывают настройки DNS в системе и для сети Wi-Fi. Подставьте имя своей сетевой службы, если оно
отличается. Последняя команда выдаст адреса для `yandex.ru`.

### Как отвечает каждый DNS-сервер

Эти команды сами отправляют обычные DNS-запросы указанным серверам. Запускайте их отдельно от проверки фонового трафика.

```bash
dig @77.88.8.8 yandex.ru +tries=1 +time=3
dig @1.1.1.1 google.com +tries=1 +time=3
```

### Наблюдение за соединениями

Для просмотра соединений откройте `nettop` или выполните `lsof -nP -iTCP -sTCP:ESTABLISHED`. Для проверки конкретного
интерфейса используйте `tcpdump`.

Подставьте имя своего устройства из `networksetup` вместо `en0`. Запускайте по одной команде, откройте сайт в браузере и
остановите запись сочетанием Ctrl+C.

```bash
sudo tcpdump -ni en0 'udp port 53 or tcp port 53'
sudo tcpdump -ni en0 'host 77.88.8.8 and port 443'
sudo tcpdump -ni en0 'host 1.1.1.1 and port 443'
```

Первая команда покажет обычный DNS, две другие — соединения с адресами Яндекса и Cloudflare по порту 443. По одному
номеру порта нельзя подтвердить DoH. Кэш или VPN могут скрыть запрос от наблюдения на физическом интерфейсе.

[Справка curl](https://curl.se/docs/manpage.html) · [Справка Apple по tcpdump](https://developer.apple.com/documentation/network/recording-a-packet-trace)
