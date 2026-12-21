**Русский** · [English](../../eng/docs/v2box.md) · [К руководству](../../README.md)

# V2Box на Mac и iPhone

В **Settings → Routing** нужны четыре включённых правила. Два уже есть в V2Box, ещё два
добавляет [ссылка импорта](#импорт). Подписка остаётся прежней.

## Правила

1. Сохраните текущие настройки. Если в списке остались старые **RU Direct - Domains** и **RU Direct - IP**, выключите их
   на время проверки.
2. Откройте **Settings → Routing → Geo Assets** и обновите [GeoSite и GeoIP](../../README.md#геобазы).
3. В **Route Settings → Domain Strategy** выберите `IPIfNonMatch`. Тогда V2Box сможет проверить IP, если имя сайта не
   подошло ни под одно правило.
4. В списке **Move to order routes** найдите `geosite:private` и `geoip:private` по мелкой подписи под названием.
   Включите обе строки с выходом `direct`. Правила для Китая, Google и блокировки UDP 443 оставьте выключенными, если
   они вам не нужны.

Если встроенных строк нет, добавьте их через **Add Rule**. Укажите `geosite:private` в **Domain** одной записи и
`geoip:private` в **IP** другой. Для обеих выберите **direct**.

## Импорт

[Строка для копирования](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) · [QR-код](../../configs/v2box/qr-code.png) · [JSON](../../configs/v2box/rules.json)

Скопируйте всю строку `v2box://routes?multi=…` и откройте её в Браузере. Подтвердите переход в V2Box. В **Settings →
Routing** должны появиться **RU - Sites** и **RU - IP**.

Если обе записи появились, сверьте их с таблицей и пропустите ручной ввод.
Поддержка [этого формата ссылки](https://github.com/NikitaNekhay/vpn-routing-rules) зависит от версии клиента.

### Как заполнить Add Rule

Нажмите **Add Rule** для каждой недостающей записи. Выберите **Outbound Tag → direct**. Прочерк означает пустое поле.
Порт и протокол оставьте без ограничений.

| Remarks    | Domain                | IP         |
|------------|-----------------------|------------|
| RU - Sites | `geosite:category-ru` | —          |
| RU - IP    | —                     | `geoip:ru` |

Включите обе записи. Через **Edit** переместите их ниже правил `private` и выше общих правил, которые могут сработать
раньше. Переподключитесь к VPN и [сравните IP](../../README.md#проверка).

## Если правила не сработали

**Яндекс показывает IP сервера.** Проверьте подпись под **RU - Sites**. Она должна выглядеть как `geosite:category-ru`.
Если редактор сам добавляет `geosite:`, введите только `category-ru`. Образец есть в строке `geosite:cn`.

**В журнале ошибка загрузки category-ru.** Если обновление GeoSite не помогло, выключите **RU - Sites**. Вместо него
добавьте **RU - Suffix** с выходом `direct`
через [ссылку](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/suffix-deeplink.txt)
или [QR-код](../../configs/v2box/suffix-qr-code.png).

Для ручного ввода выберите режим `regexp` и вставьте [выражение из правила](../../configs/v2box/suffix-rules.json) без
префикса. В поле для полных правил Xray добавьте `regexp:` перед выражением.

```text
\.(ru|su|xn--p1ai)$
```

Такое правило охватывает только .ru, .su и .рф. Для `vk.com` оно не сработает. Оставьте **RU - IP** включённым, если
GeoIP загрузился.

**Зарубежный сайт открывается напрямую.** Отключите **RU - IP** и повторите тест. Если маршрут изменился, адрес сайта
попал в российский диапазон. Для одного сайта можно добавить правило `proxy` выше **RU - IP**.

## DNS

| Поле                      | Значение                                         |
|---------------------------|--------------------------------------------------|
| Remote DNS Server         | `1.1.1.1`                                        |
| Domestic DNS Server       | `77.88.8.8` для Яндекса или `8.8.8.8` для Google |
| Список под Add Dns Server | `DoH: 1.1.1.1` для DNS через HTTPS               |
| Query Strategy            | `UseIP` для IPv4 и IPv6                          |
| FakeDNS                   | OFF для проверки с реальными IP                  |

После переподключения откройте **Settings → Diagnostics → Active VPN DNS Configuration**. Если в **Type** осталось
`DNS-over-UDP`, проверьте, какую строку вы отметили — DoU или DoH.

**Type** показывает протокол DNS активного VPN. Чтобы узнать, обрабатывает ли Яндекс запросы к российским сайтам, нужны
записи о выборе DNS в журнале. Список **Device DNS Servers** показывает системные адреса.

В **DNS Options** оставьте **Disable Cache** выключенным, чтобы работал кэш. Выключенные **Disable Fallback** и
**Disable Fallback If Match** разрешают резервные запросы.

## Туннель

Менять **Use Xray TUN**, лимит памяти, **Mux** и **XHTTP Optimization** для этих правил не требуется. **AllowInsecure**
оставьте выключенным, чтобы клиент проверял сертификаты.

Если недоступен домашний роутер, проверьте **Include Local Networks** и **Enforce Routes** в **Tunnel Settings**. Для
сравнения IP используйте одну сеть. Включать **WiFi + Cellular** или раздачу прокси через **Share SOCKS5 & HTTP Proxy**
не нужно.

## Проверка

Если [результаты в браузере](../../README.md#пошаговая-проверка-в-браузере) не совпали с ожидаемыми, проверьте
конкретный запрос.

1. В **Settings → Diagnostics** включите **Enable Logging** и выберите **Log Level → debug**. Для проверки DNS
   дополнительно включите **DNS Options → DNS Log**.
2. Переподключитесь, откройте проблемный сайт и найдите его домен в **Show Logs**. Ищите выход `direct` или `proxy` и
   ошибки загрузки геобаз.
3. Отключите подробное логирование. Если передаёте фрагмент журнала, скройте адреса, ключи и ссылки подписки.

[Проверка в Терминале macOS](diagnostics/macos.md) · [История версий V2Box](https://apps.apple.com/gb/app/v2box-v2ray-client/id6446814690?platform=mac)
