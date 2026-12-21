**Русский** · [English](../../eng/docs/import.md) · [К руководству](../../README.md)

# Импорт правил

[Happ](#happ) · [V2Box](v2box.md) · [v2rayN](#v2rayn) · [v2rayNG](#v2rayng) · [Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo)

Сохраните копию своих правил. Импортируйте настройки в разделе маршрутизации. После импорта переподключитесь к VPN
и [проверьте оба маршрута](../../README.md#проверка).

## Happ

1.
Откройте [строку импорта](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt).
Скопируйте её целиком, начиная с `happ://routing/add/`, и откройте в Happ. С другого экрана можно
отсканировать [QR-код](../../configs/happ/qr-code.png).
2. Дождитесь загрузки геобаз. В списке профилей маршрутизации выберите **RU Direct (Cloudflare + Yandex)**.
3. Откройте **Edit rules**. Проверьте, что **Global Proxy** включён, а в **Direct**
   есть [домены и IP](../../README.md#общая-настройка).

Повторный импорт перезаписывает одноимённый профиль. Если хотите изменить правила,
откройте [JSON профиля](../../configs/happ/ru-direct.json) в [конструкторе Happ](https://routing.happ.su/ru) и задайте
другое имя.

### DNS в Happ

Профиль уже содержит обе пары адресов. Протокол для каждой — DoH, то есть DNS через HTTPS.

| Поле                    | DoH URL                                       | DoH IP      |
|-------------------------|-----------------------------------------------|-------------|
| Remote DNS для Proxy    | `https://cloudflare-dns.com/dns-query`        | `1.1.1.1`   |
| Domestic DNS для Direct | `https://common.dot.dns.yandex.net/dns-query` | `77.88.8.8` |

Если предпочитаете Google, меняйте оба поля вместе — `https://dns.google/dns-query` и `8.8.8.8`. Сочетание URL Google с
IP Яндекса может вызвать ошибку проверки сертификата.

В профиле выключен **Fake DNS**. Опция **Truncate geofiles** загружает в память только нужные разделы
геобаз. [Описание настроек Happ](https://www.happ.su/main/ru/dev-docs/routing).

## V2Box

[Настройка через Settings → Routing](v2box.md) включает импорт, ручной ввод и проверку DNS.

## v2rayN

1. В **Routing settings** создайте набор **RU Direct** и откройте его редактор.
2. Скачайте [rules.json](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json)
   и импортируйте файл. Для импорта по URL скопируйте адрес этой ссылки.
3. Включите **RU Direct - Domains** и **RU Direct - IP**. Для остальных соединений выберите `proxy`. Сохраните набор и
   сделайте его активным.

Для импорта из буфера скопируйте [весь массив](../../configs/v2ray/rules.json) от `[` до
`]`. [Формат правил v2rayN](https://github.com/2dust/v2rayN/wiki/Description-of-custom-routing-rules).

## v2rayNG

**Сначала экспортируйте свои правила.** При импорте
v2rayNG [заменяет незакреплённые записи](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt).
Закреплённые остаются в начале списка.

1. На Android откройте **Routing Settings → ⋮**.
2.
Скопируйте [содержимое JSON](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json)
и выберите **Import ruleset from clipboard**. Для [QR-кода](../../configs/v2ray/qr-code.png) выберите **Import ruleset
from QR code**.
3. Проверьте, что оба правила `direct` включены и закреплённые записи не перехватывают нужные домены. Для остальных
   адресов оставьте `proxy`.

## Xray

Добавьте правила из [routing.json](../../configs/xray/routing.json) в `routing.rules` после служебных правил и ваших
исключений. В `routing.domainStrategy` укажите `IPIfNonMatch` и положите [обе базы](../../README.md#геобазы) в каталог
ресурсов Xray.

Проверьте, что первым в `outbounds` идёт VPN, а выход `freedom` имеет тег `direct`. Общее правило для всего TCP и UDP
может сработать на первом проходе. В таком случае
Xray [пропустит повторную проверку по IP](https://xtls.github.io/ru/config/routing.html).

```bash
xray run -test -config config.json
```

## sing-box

Перенесите `rules` и `rule_set` из [routing.json](../../configs/sing-box/routing.json) в `route`. Укажите `final` со
значением `proxy`. Сверьте теги `direct` и `proxy` с вашим списком `outbounds`.

Скачайте файлы в рабочий каталог sing-box или укажите абсолютные пути в `path`. Эти файлы нужно обновлять вручную.

- [geosite-private.srs](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs)
- [geosite-category-ru.srs](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs)
- [geoip-ru.srs](https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs)

Если клиент получает только доменное имя, для проверки по IP настройте DNS и
добавьте [действие resolve](https://sing-box.sagernet.org/configuration/route/rule_action/) между доменными и
IP-правилами.

```bash
sing-box check -c config.json
```

## Mihomo

В [routing.yaml](../../configs/mihomo/routing.yaml) замените `PROXY` на точное имя своей группы или прокси. Включите
`mode: rule` и перенесите строки в `rules`. Оставьте одно [правило MATCH](https://wiki.metacubex.one/config/rules/) в
самом конце.

Для `geoip.dat` включите `geodata-mode`. Проверьте, что выбранные базы содержат `private`, `category-ru` и `RU`.

```bash
mihomo -t -f config.yaml
```
