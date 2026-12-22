# V2Box на Mac и iPhone

**Русский** · [English](../../eng/docs/v2box.md) ·
[Все клиенты](../../README.md)

Сохраните копию правил. Для первого запуска достаточно настроить маршруты.

## Настройка

1. В **Settings → Routing → Geo Assets** обновите **GeoSite** и **GeoIP**.
2. Вернитесь в **Routing**. Выберите **Domain Strategy → IPIfNonMatch**.
3. Включите два встроенных правила **Local Network** из таблицы ниже.
4. Скопируйте [строку импорта][import] целиком, начиная с `v2box://`. Вставьте
   в адресную строку Safari и подтвердите открытие V2Box. На телефоне можно
   отсканировать [QR-код](../../configs/v2box/qr-code.png) с другого экрана.
5. В **Settings → Routing** включите **RU - Sites** и **RU - IP**.
   Через **Edit** расположите все четыре правила выше общих. Для каждого
   выберите `direct`. Дубликаты выключите.

| Remarks                       | Domain                | IP              |
|-------------------------------|-----------------------|-----------------|
| Local Network, Private IP     | —                     | `geoip:private` |
| Local Network, Private DOMAIN | `geosite:private`     | —               |
| RU - Sites                    | `geosite:category-ru` | —               |
| RU - IP                       | —                     | `geoip:ru`      |

**Не хватает правила?** Нажмите **Add Rule → Outbound Tag → direct**.
Скопируйте значения из таблицы. Прочерк — пустое поле. Если V2Box добавляет
`geosite:` или `geoip:`, вводите только часть после двоеточия.

## Проверка

1. Без VPN запишите IPv4 на [Яндексе](https://yandex.ru/internet/) и
   [ipify](https://api.ipify.org/).
2. Подключитесь к зарубежному серверу и обновите обе страницы в той же сети.

**Готово**, если Яндекс показывает прежний IP, а ipify — IP VPN.
[Другой результат?](../../README.md#если-что-то-пошло-не-так)

## DNS

Если нужен DNS через HTTPS (DoH), добавьте [Cloudflare][cloudflare].
Если текущий DNS устраивает, пропустите этот раздел.

1. В **Settings → DNS → Add Dns Server** выберите **Type → DNS-over-HTTPS**.
2. В **Server URL** укажите `https://cloudflare-dns.com/dns-query`.
   В поле IP оставьте `1.1.1.1` и через **+** добавьте `1.0.0.1`.
3. Нажмите **Save**, отметьте новую запись и переподключитесь.
   Если названия совпадают, сверяйте **Server URL**.
4. В **Settings → Diagnostics → Active VPN DNS Configuration** проверьте
   **Type**. Ожидается `DNS-over-HTTPS`. Видите `DNS-over-UDP`?
   В списке DNS выберите **DoH** вместо **DoU** и переподключитесь.

**Remote/Domestic Servers** настраиваются отдельно. Например, Remote —
`1.1.1.1` (Cloudflare), Domestic — `77.88.8.8` (Яндекс). Для проверки конкретного
домена включите **DNS Options → DNS Log**.

## Если что-то пошло не так

### Показывает Verify Certificate

1. При предупреждении для `1.0.0.1:443` или `1.1.1.1:443` нажмите **Cancel**.
   Оставьте **Always Trust** и **AllowInsecure** выключенными.
2. Если в **Server URL** указан IP, попробуйте [DoH с доменным именем](#dns).
   Остальные параметры оставьте прежними.
3. Если предупреждение повторяется, восстановите прежний DNS и переподключитесь.
   На рабочем Mac обратитесь к администратору.

Если вы сами сохранили исключение, откройте [Связку ключей][trust] →
**login → Certificates → cloudflare-dns.com**.
В разделе **Trust** выберите **Use System Defaults**.

### Не загружается category-ru

Обновите [геобазы](../../README.md#геобазы). Если ошибка осталась, выключите
**RU - Sites**. Добавьте **RU - Suffix** через [ссылку][suffix] или
[QR-код](../../configs/v2box/suffix-qr-code.png).
Для ручного ввода выберите `direct` и режим `regexp` в поле домена.

```text
\.(ru|su|xn--p1ai)$
```

Правило охватывает только `.ru`, `.su` и `.рф`. Для `vk.com` оно не сработает.
Если GeoIP загрузился, оставьте **RU - IP** включённым.

### Как посмотреть маршрут сайта

1. В **Settings → Diagnostics** включите **Enable Logging** и выберите
   **Log Level → debug**.
2. Переподключитесь, откройте сайт и найдите его домен в **Show Logs**. Ищите
   `direct` или `proxy`.
3. Выключите подробный журнал. Перед публикацией скройте IP, ключи и ссылки
   подписки.

### Не открывается роутер

Проверьте оба правила `private`. В **Tunnel Settings** проверьте
**Include Local Networks** и **Enforce Routes**.

[import]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt
[suffix]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/suffix-deeplink.txt
[cloudflare]: https://developers.cloudflare.com/1.1.1.1/infrastructure/network-operators/#available-endpoints
[trust]: https://support.apple.com/ru-ru/guide/keychain-access/kyca11871/mac
