# Импорт правил

**Русский** · [English](../../eng/docs/import.md) ·
[Все клиенты](../../README.md)

[Happ](#happ) · [V2Box](v2box.md) · [v2rayN](#v2rayn) · [v2rayNG](#v2rayng) ·
[Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo)

Сохраните исходные настройки и выберите свой клиент.

## Happ

> [!IMPORTANT]
> Повторный импорт перезапишет одноимённый профиль.
> Если [JSON-подписка ограничивает настройку][happ], импорт недоступен.

1. Выберите нужную подписку и откройте **Routing**.
2. Импортируйте из буфера всю [строку happ://routing/add/…][happ-link]
   или отсканируйте [QR-код](../../configs/happ/qr-code.png).
3. Дождитесь загрузки геобаз. Включите маршрутизацию и выберите
   **RU Direct (Cloudflare + Yandex)**.
4. Проверьте **Edit rules → Global Proxy → ON**. Переподключитесь
   и [сравните IP][check].

Красный восклицательный знак у профиля означает ошибку загрузки геобаз.

**Почему Proxy выше Direct?** В [профиле](../../configs/happ/ru-direct.json)
Block и Proxy пусты. После проверки Direct сработает Global Proxy.

### DNS в Happ

Оба сервера уже настроены. При смене провайдера обновите и URL, и IP.
В JSON также обновите запись в `DnsHosts`.

| Поле | URL для DNS через HTTPS | IP |
| --- | --- | --- |
| Remote DNS | `https://cloudflare-dns.com/dns-query` | `1.1.1.1` |
| Domestic DNS | `https://common.dot.dns.yandex.net/dns-query` | `77.88.8.8` |

## v2rayN

1. Создайте набор **RU Direct** в **Routing settings**. Откройте его редактор.
2. Скачайте [rules.json][rules] и импортируйте файл. Для импорта из буфера
   скопируйте весь массив от `[` до `]`.
3. Включите **RU Direct - Domains** и **RU Direct - IP**. Выберите
   `IPIfNonMatch` в **Domain Strategy**.
4. Оставьте `proxy` по умолчанию. Сохраните и активируйте набор.
   Переподключитесь и [сравните IP][check].

## v2rayNG

> [!WARNING]
> Импорт [заменяет незакреплённые правила][locked]. Закреплённые остаются
> в начале списка и срабатывают первыми.

1. Откройте **Routing Settings → ⋮ → Export ruleset to clipboard**. Сохраните
   копию в файле.
2. Скопируйте содержимое [rules.json][rules] и выберите
   **⋮ → Import ruleset from clipboard**.
   Для [QR-кода](../../configs/v2ray/qr-code.png) выберите
   **Import ruleset from QR code**.
3. Проверьте оба правила `direct` и выход по умолчанию `proxy`.
   Переподключитесь и [сравните IP][check].

## Xray

1. Поместите [обе геобазы](../../README.md#геобазы) в каталог ресурсов Xray.
2. Добавьте правила из [routing.json](../../configs/xray/routing.json) в
   `routing.rules` после своих исключений.
   Установите `routing.domainStrategy` в `IPIfNonMatch`.
3. Поставьте VPN первым в `outbounds`. Выходу `freedom` задайте тег `direct`.
   Проверьте итоговый конфиг.

```bash
xray run -test -config config.json
```

**Не срабатывает GeoIP?** Проверьте, нет ли общего правила для всего TCP/UDP.
Оно может [завершить поиск][xray] до проверки IP по имени.

## sing-box

1. Скачайте [geosite-private.srs][private], [geosite-category-ru.srs][sites] и
   [geoip-ru.srs][ips]
   в рабочий каталог sing-box или укажите абсолютные пути в `path`.
2. Перенесите `rule_set` и `rules` из
   [routing.json](../../configs/sing-box/routing.json) в `route`.
   Для `route.final` задайте `proxy`. Сверьте теги `direct` и `proxy` с
   `outbounds`.
3. Если клиент получает только домен, настройте DNS и добавьте
   [resolve][resolve] между доменными и IP-правилами.
   Проверьте конфиг.

```bash
sing-box check -c config.json
```

Локальные файлы `.srs` обновляйте вручную.

## Mihomo

1. В [routing.yaml](../../configs/mihomo/routing.yaml) замените `PROXY` на
   точное имя своей группы или прокси.
2. Установите `mode: rule` и перенесите правила в `rules` после своих
   исключений. Оставьте один [MATCH][match] в конце.
3. Для `geoip.dat` включите `geodata-mode: true`. Проверьте конфиг.

```bash
mihomo -t -f config.yaml
```

[Проверить маршруты][check] ·
[Решение проблем](../../README.md#если-что-то-пошло-не-так)

[check]: ../../README.md#проверка
[happ]: https://www.happ.su/main/ru/dev-docs/routing
[happ-link]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt
[rules]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
[locked]: https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt
[xray]: https://xtls.github.io/ru/config/routing.html
[private]: https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs
[sites]: https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs
[ips]: https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs
[resolve]: https://sing-box.sagernet.org/configuration/route/rule_action/#resolve
[match]: https://wiki.metacubex.one/en/config/rules/#match
