# Подключение правил к существующему профилю

[К чек-листу](../README.md) · [Happ](happ/ru-direct.json) · [Xray](xray/routing.json) · [sing-box](sing-box/routing.json) · [Mihomo](mihomo/routing.yaml)

Сохраните копию исходного профиля. Серверы, учётные данные и параметры входящих соединений остаются у вас. Только профиль Happ включает настройки DNS. Остальные файлы содержат фрагменты маршрутизации. Настройте DNS в своём клиенте отдельно и сохраните его служебные правила.

## Happ

1. Скопируйте **содержимое** [deeplink.txt](happ/deeplink.txt) или отсканируйте [QR-код](happ/qr-code.png) в Happ.
2. Выберите профиль **RU Direct (Cloudflare + Yandex)**. Ссылка использует `happ://routing/add/`, поэтому профиль нужно включить вручную.
3. Проверьте загрузку геобаз, переподключитесь к своему серверу и сравните IP. Если профиль с таким именем уже есть, импорт может обновить его.
4. Для изменения правил импортируйте [JSON](happ/ru-direct.json) в [конструктор Happ](https://routing.happ.su/ru). В этом файле нет данных подписки.

[Документация Happ](https://www.happ.su/main/ru/dev-docs/routing). Для полных JSON-конфигураций Xray поставщик может задавать собственные правила, которые имеют приоритет над настройками интерфейса.

## Xray

В [routing.json](xray/routing.json) указаны два правила Direct. Вставьте их после обязательных правил клиента и явных исключений, до общего правила выхода. Проверьте тег `direct` для выхода freedom. Выход через VPN должен идти **первым в outbounds**, чтобы Xray выбирал его по умолчанию. Если есть общее правило для всего TCP/UDP, оно может помешать второму проходу IPIfNonMatch. Уберите его только после проверки порядка выходов.

Поместите [geosite.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat) и [geoip.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat) в каталог ресурсов Xray. Если клиент получает только IP, для доменных правил нужен механизм определения домена, например sniffing.

Проверка итогового файла по [документации Xray](https://xtls.github.io/ru/config/routing.html)

```bash
xray run -test -config config.json
```

## sing-box

Фрагмент [routing.json](sing-box/routing.json) использует действия route и локальные двоичные наборы правил. Объедините массивы rules и rule_set с вашим разделом route. Проверьте теги `direct` и `proxy`. Укажите абсолютные пути в path или положите наборы в рабочий каталог ядра.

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

В [routing.yaml](mihomo/routing.yaml) замените `PROXY` на точное имя своей группы или прокси. Используйте режим rule и совместимые базы с категориями private, category-ru и RU. Для geoip.dat включите geodata-mode и настройте источник в своём клиенте. Проверьте поддержку private для выбранной базы. Совместите правила с существующими, сохранив один MATCH в самом конце.

```bash
mihomo -t -f config.yaml
```

[Справочник правил Mihomo](https://wiki.metacubex.one/config/rules/). Успешная проверка синтаксиса не подтверждает, через какой сервер пройдёт конкретное соединение. После импорта проверьте IP и журнал.
