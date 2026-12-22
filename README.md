# RU Direct

**Русский** · [English](eng/README.md)

Правила раздельной маршрутизации для VPN. Домены и IP из российских списков
и устройства локальной сети доступны напрямую (`direct`). Остальной трафик
идёт через VPN (`proxy`).

Нужен рабочий VPN-сервер или подписка.

## Быстрый старт

1. Сохраните текущие правила. Без VPN запишите IPv4 на [Яндексе][yandex] и
   [ipify][ipify].
2. Откройте инструкцию для своего клиента в таблице и настройте правила.
3. Подключитесь к зарубежному серверу и [проверьте оба маршрута](#проверка).

| Инструкция | Что входит | Импорт |
| --- | --- | --- |
| [V2Box](ru/docs/v2box.md) | Два правила для России. Локальные включите отдельно | [QR-код](configs/v2box/qr-code.png) |
| [Happ](ru/docs/import.md#happ) | Профиль маршрутизации с DNS | [QR-код](configs/happ/qr-code.png) |
| [v2rayN](ru/docs/import.md#v2rayn) | Набор правил для компьютера | [JSON][rules] |
| [v2rayNG](ru/docs/import.md#v2rayng) | Правила для Android. Импорт заменяет незакреплённые записи | [QR-код](configs/v2ray/qr-code.png) |

Фрагменты конфигурации для [Xray](ru/docs/import.md#xray),
[sing-box](ru/docs/import.md#sing-box) или [Mihomo](ru/docs/import.md#mihomo).

## Проверка

В одной и той же сети откройте оба сайта без VPN и с VPN. Сравните **IPv4**.

| Сайт | Без VPN | С VPN |
| --- | --- | --- |
| [Яндекс Интернетометр][yandex] | IP провайдера | Остался IP провайдера |
| [ipify][ipify] | IP провайдера | Появился IP VPN |

При смене выходного IP VPN должен измениться только адрес на ipify.

### В терминале macOS и Linux

Запустите команды без VPN и с VPN. Измениться должен только второй IP.

```bash
curl -q -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -q -4fsS --max-time 10 https://api.ipify.org -w '\n'
```

[На Mac браузер и терминал показывают разные IP](ru/docs/diagnostics/macos.md)

## Если что-то пошло не так

| Симптом | Что проверить |
| --- | --- |
| Оба сайта видят IP VPN | Выберите импортированный профиль, обновите [геобазы](#геобазы) и проверьте, есть ли домен в журнале. |
| Оба видят IP провайдера | Проверьте VPN и маршрут по умолчанию `proxy`. |
| Зарубежный сайт идёт напрямую | [Проверьте совпадение по IP](#исключения). |
| Правки ничего не меняют | Переподключитесь и проверьте `routing` подписки. |
| Сайт долго открывается | Сравните `IPIfNonMatch` и `AsIs` на одном сервере. |
| Роутер недоступен | Проверьте правила `private` и доступ к локальной сети. |
| Kaspersky предупреждает о сертификате Cloudflare | [Проверьте URL сервера DoH в V2Box](ru/docs/v2box.md#kaspersky-показывает-verify-certificate). |

**Откат.** Верните прежний профиль или восстановите правила из копии.
Если меняли DNS, верните его отдельно. Переподключитесь.

### Исключения

Зарубежный сайт может использовать российский IP. Временно уберите только
`geoip:ru`, сохранив `geoip:private`. В V2Box достаточно выключить **RU - IP**.
Переподключитесь, проверьте сайт и верните `geoip:ru`. Если маршрут изменился,
добавьте отдельное правило `proxy` для домена сайта выше правил для России.

Проверяйте в журнале конечный домен. Например, `2ip.ru` может перенаправить
на `2ip.io`, а видео может загружаться с другого домена.

## Геобазы

- [geosite.dat][geosite] — списки доменов. В [category-ru][category] есть
  и российские сервисы вне зоны `.ru`.
- [geoip.dat][geoip] — списки IP. Диапазоны для России — `geoip:ru`.

В Xray держите домены и IP в разных правилах. Для `direct` хватит одного
совпадения. С `IPIfNonMatch` Xray может запросить IP, если по имени совпадений
нет. С `AsIs` он пропускает этот запрос.

По внешнему IP нельзя определить DNS-сервер. Проверьте журнал
[V2Box](ru/docs/v2box.md#dns)
или настройки [Happ](ru/docs/import.md#dns-в-happ).

[Диагностика на Mac](ru/docs/diagnostics/macos.md) ·
[DNS Leak Test](https://www.dnsleaktest.com/) ·
[IPv6](https://test-ipv6.com/) · [WebRTC](https://browserleaks.com/webrtc) ·
[Лицензия MIT](LICENSE)

[yandex]: https://yandex.ru/internet/
[ipify]: https://api.ipify.org/
[rules]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
[geosite]: https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat
[geoip]: https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat
[category]: https://github.com/v2fly/domain-list-community/blob/master/data/category-ru
