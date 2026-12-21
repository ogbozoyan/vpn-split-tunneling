# Импорт правил RU Direct

**Русский** · [English](../../eng/docs/import.md)

[К оглавлению](../../README.md#оглавление) · [Проверить подключение](../../README.md#проверка) · [Настроить DNS](../../README.md#раздельный-dns)

| Клиент | Формат |
|---|---|
| [Happ](#happ) | Профиль с DNS, ссылка или QR |
| [V2Box](#v2box) | Ссылка v2box:// для iOS и macOS |
| [v2rayN](#v2rayn) | Массив правил из файла, по URL или из буфера |
| [v2rayNG](#v2rayng) | Массив правил из буфера или QR |
| [Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo) | Фрагменты для существующей конфигурации |

Сохраните текущие правила. Для всех клиентов, кроме Happ, настройте DNS отдельно. Свою подписку оставьте на месте. В файлах нет серверов и ключей.

В правилах две независимые группы Direct. Одна проверяет домены, другая — IP. Для остальных соединений выберите Proxy по умолчанию. Если доступны настройки стратегии, начните с `IPIfNonMatch`. Проверьте [геобазы](../../README.md#геобазы) и обновите их, если клиент сообщает об отсутствующих категориях.

## Happ

1. Скопируйте **содержимое** [deeplink.txt](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt) или отсканируйте [QR-код](../../configs/happ/qr-code.png) в Happ.
2. Выберите профиль **RU Direct (Cloudflare + Yandex)**. Ссылка использует `happ://routing/add/`, поэтому профиль нужно включить вручную.
3. Проверьте загрузку геобаз, переподключитесь к своему серверу и сравните IP. Если профиль с таким именем уже есть, импорт может обновить его.
4. Для изменения правил импортируйте [JSON](../../configs/happ/ru-direct.json) в [конструктор Happ](https://routing.happ.su/ru). В этом файле нет данных подписки.

[Документация Happ](https://www.happ.su/main/ru/dev-docs/routing). Для полных JSON-конфигураций Xray поставщик может задавать собственные правила, которые имеют приоритет над настройками интерфейса.

## V2Box

**iOS и macOS** · [Скопировать строку](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) · [QR-код](../../configs/v2box/qr-code.png) · [Посмотреть JSON](../../configs/v2box/rules.json)

1. Откройте текст по первой ссылке и скопируйте всю строку, начиная с `v2box://routes?multi=`. Если сайт показывает карточку файла, выберите Raw.
2. Откройте **Home → Routing** и включите **Enable Routing**. Импортируйте правила из буфера кнопкой со стрелкой внутрь. Альтернативный вариант — открыть скопированную ссылку в Safari и подтвердить переход в V2Box. QR содержит ту же строку.
3. Проверьте, что включились **RU Direct - Domains** и **RU Direct - IP** с выходом direct. Убедитесь, что приложение сохранило префиксы `geosite:` и `geoip:`. При ошибке загрузки проверьте раздел **Geo Assets**.
4. Убедитесь, что другие правила не отправляют весь трафик в Direct. Выберите сервер и переподключитесь.

Формат основан на [примере импорта V2Box](https://github.com/NikitaNekhay/vpn-routing-rules). Поддержка ссылки зависит от версии. Для проверки вручную откройте [список правил](../../README.md#правила-маршрутизации).

## v2rayN

**Windows, macOS и Linux** · [Скачать rules.json](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) · [Посмотреть на GitHub](../../configs/v2ray/rules.json)

1. Откройте настройки маршрутизации **Routing settings**. Добавьте отдельный набор **RU Direct** и откройте его редактор.
2. Импортируйте правила из файла либо вставьте в поле URL адрес ниже и выберите импорт из URL. Для импорта из буфера копируйте весь JSON от `[` до `]`.
3. Убедитесь, что появились два включённых правила direct. Выберите proxy как конечный выход, сохраните набор, сделайте его активным и переподключитесь.

```text
https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
```

[Формат v2rayN](https://github.com/2dust/v2rayN/wiki/Description-of-custom-routing-rules) · [Редактор наборов](https://github.com/2dust/v2rayN/blob/master/v2rayN/ServiceLib/ViewModels/RoutingRuleSettingViewModel.cs)

## v2rayNG

**Android** · [Скопировать JSON](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) · [QR-код с JSON](../../configs/v2ray/qr-code.png)

> [!WARNING]
> Импорт в v2rayNG заменяет незакреплённые правила. Экспортируйте настройки в отдельную заметку или файл, прежде чем копировать новый JSON. Закреплённые правила могут остаться выше новых.

1. В приложении откройте **Routing Settings** и меню **⋮**.
2. На телефоне скопируйте содержимое JSON и выберите **Import ruleset from clipboard**. Если QR открыт на другом экране, используйте **Import ruleset from QR code** в том же меню.
3. Проверьте обе группы direct, приоритет сохранённых правил и выход по умолчанию. Перезапустите подключение.

Для v2rayNG и v2rayN подходит один массив. Файл Xray с внешним объектом `routing` в эти редакторы не загружайте. QR для Android содержит сам JSON, поэтому его можно сканировать без загрузки правил с GitHub.

[Пример от v2rayNG](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/assets/custom_routing_white_russia) · [Обработка импорта](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt)

## Xray

В [routing.json](../../configs/xray/routing.json) указаны два правила Direct. Вставьте их после обязательных правил клиента и явных исключений, до общего правила выхода. Проверьте тег `direct` для выхода freedom. Выход через VPN должен идти **первым в outbounds**, чтобы Xray выбирал его по умолчанию. Если есть общее правило для всего TCP/UDP, оно может помешать второму проходу IPIfNonMatch. Уберите его только после проверки порядка выходов.

Поместите [geosite.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat) и [geoip.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat) в каталог ресурсов Xray. Если клиент получает только IP, для доменных правил нужен механизм определения домена, например sniffing.

Проверка итогового файла по [документации Xray](https://xtls.github.io/ru/config/routing.html)

```bash
xray run -test -config config.json
```

## sing-box

Фрагмент [routing.json](../../configs/sing-box/routing.json) использует действия route и локальные двоичные наборы правил. Объедините массивы rules и rule_set с вашим разделом route. Проверьте теги `direct` и `proxy`. Укажите абсолютные пути в path или положите наборы в рабочий каталог ядра.

| Файл | Источник |
|---|---|
| geosite-private.srs | [sing-geosite](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs) |
| geosite-category-ru.srs | [sing-geosite](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs) |
| geoip-ru.srs | [sing-geoip](https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs) |

Обновляйте локальные файлы самостоятельно. IP-правила сработают, когда ядру известен IP. Для адресов, заданных доменом, при необходимости добавьте [действие resolve](https://sing-box.sagernet.org/configuration/route/rule_action/) после правил доменов с настроенным DNS. Встроенная проверка частных адресов может отличаться от списка geoip:private в Xray.

```bash
sing-box check -c config.json
```

## Mihomo

В [routing.yaml](../../configs/mihomo/routing.yaml) замените `PROXY` на точное имя своей группы или прокси. Используйте режим rule и совместимые базы с категориями private, category-ru и RU. Для geoip.dat включите geodata-mode и настройте источник в своём клиенте. Проверьте поддержку private для выбранной базы. Совместите правила с существующими, сохранив один MATCH в самом конце.

```bash
mihomo -t -f config.yaml
```

[Справочник правил Mihomo](https://wiki.metacubex.one/config/rules/). Успешная проверка синтаксиса не подтверждает, через какой сервер пройдёт конкретное соединение. После импорта проверьте IP и журнал.
