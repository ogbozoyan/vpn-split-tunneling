# Import routing rules

[Русский](../../ru/docs/import.md) · **English** · [All clients](../README.md)

[Happ](#happ) · [V2Box](v2box.md) · [v2rayN](#v2rayn) · [v2rayNG](#v2rayng) ·
[Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo)

Back up your settings and follow the section for your client.

## Happ

> [!IMPORTANT]
> Importing again overwrites a profile with the same name. Manual import
> is unavailable for [restricted JSON subscriptions][happ].

1. Select the subscription you use and open **Routing**.
2. Import the full [happ://routing/add/… line][happ-link] from the clipboard
   or scan the [QR code](../../configs/happ/qr-code.png).
3. Wait for the geo databases to download. Enable routing and select
   **RU Direct (Cloudflare + Yandex)**.
4. Check **Edit rules → Global Proxy → ON**. Reconnect and [check IPs][check].

A red exclamation mark next to the profile means the database download failed.

**Why does Proxy come before Direct?** The
[profile](../../configs/happ/ru-direct.json) leaves Block and Proxy empty.
Happ checks Direct and sends remaining connections through Global Proxy.

### DNS in Happ

Both resolvers are preconfigured. When changing one, update the URL and IP
together. In the JSON file, also update the matching `DnsHosts` entry.

| Field | DNS over HTTPS URL | IP |
| --- | --- | --- |
| Remote DNS | `https://cloudflare-dns.com/dns-query` | `1.1.1.1` |
| Domestic DNS | `https://common.dot.dns.yandex.net/dns-query` | `77.88.8.8` |

## v2rayN

1. In **Routing settings**, create a rule set named **RU Direct** and open its
   editor.
2. Download [rules.json][rules] and import the file. For clipboard import, copy
   the entire array from `[` to `]`.
3. Enable **RU Direct - Domains** and **RU Direct - IP**. Set
   **Domain Strategy** to `IPIfNonMatch`.
4. Keep `proxy` as the default. Save and activate the rule set. Reconnect
   and [check IPs][check].

## v2rayNG

> [!WARNING]
> Importing [replaces unlocked rules][locked]. Locked rules stay at the top
> and take precedence.

1. Choose **Routing Settings → ⋮ → Export ruleset to clipboard**. Save the
   contents to a file.
2. Copy the contents of [rules.json][rules] and select
   **⋮ → Import ruleset from clipboard**.
   For the [QR code](../../configs/v2ray/qr-code.png), choose
   **Import ruleset from QR code**.
3. Check both `direct` rules and the default `proxy` route. Reconnect
   and [check IPs][check].

## Xray

1. Place [both geo databases](../README.md#geo-databases) in the Xray assets
   directory.
2. Insert the rules from [routing.json](../../configs/xray/routing.json) into
   `routing.rules` after your exceptions.
   Set `routing.domainStrategy` to `IPIfNonMatch`.
3. Put your VPN first in `outbounds`. Give the `freedom` outbound the tag
   `direct`. Check the merged config.

```bash
xray run -test -config config.json
```

**GeoIP never matches?** A catch-all TCP/UDP rule can [end the first pass][xray]
before Xray resolves the hostname.

## sing-box

1. Download [geosite-private.srs][private], [geosite-category-ru.srs][sites] and
   [geoip-ru.srs][ips]
   to the sing-box working directory or use absolute paths in `path`.
2. Merge `rule_set` and `rules` from
   [routing.json](../../configs/sing-box/routing.json) into `route`.
   Set `route.final` to `proxy`. Check that the `direct` and `proxy` tags match
   your `outbounds`.
3. If the client only receives a hostname, configure DNS and add
   [resolve][resolve] between the domain and IP rules.
   Check the config.

```bash
sing-box check -c config.json
```

Update local `.srs` files manually.

## Mihomo

1. Replace `PROXY` in [routing.yaml](../../configs/mihomo/routing.yaml) with the
   exact name of your group or proxy.
2. Set `mode: rule` and insert the entries into `rules` after your exceptions.
   Keep one [MATCH][match] at the end.
3. If you use `geoip.dat`, set `geodata-mode: true`. Check the config.

```bash
mihomo -t -f config.yaml
```

[Check both routes][check] ·
[Troubleshooting](../README.md#troubleshooting)

[check]: ../README.md#verification
[happ]: https://www.happ.su/main/dev-docs/routing
[happ-link]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt
[rules]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
[locked]: https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt
[xray]: https://xtls.github.io/en/config/routing.html
[private]: https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs
[sites]: https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs
[ips]: https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs
[resolve]: https://sing-box.sagernet.org/configuration/route/rule_action/#resolve
[match]: https://wiki.metacubex.one/en/config/rules/#match
