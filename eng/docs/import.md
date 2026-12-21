[Русский](../../ru/docs/import.md) · **English** · [Back to the guide](../README.md)

# Import routing rules

[Happ](#happ) · [V2Box](v2box.md) · [v2rayN](#v2rayn) · [v2rayNG](#v2rayng) · [Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo)

Back up your rules. Use the routing section of your client to import the new set. Reconnect to the VPN
and [check both routes](../README.md#verify-routing).

## Happ

1. Open
   the [import link file](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt).
   Copy the entire line starting with `happ://routing/add/` and open it in Happ. You can also scan
   the [QR code](../../configs/happ/qr-code.png) from another screen.
2. Wait for the geo databases to download. Select **RU Direct (Cloudflare + Yandex)** in the routing profile list.
3. Open **Edit rules**. Check that **Global Proxy** is on and **Direct** contains
   both [domains and IPs](../README.md#general-setup).

Importing a profile again overwrites the one with the same name. To keep a custom copy, open
the [profile JSON](../../configs/happ/ru-direct.json) in the [Happ builder](https://routing.happ.su/en) and give it a
different name.

### DNS in Happ

The profile includes both pairs of addresses. Both use DNS over HTTPS (DoH).

| Field                   | DoH URL                                       | DoH IP      |
|-------------------------|-----------------------------------------------|-------------|
| Remote DNS for Proxy    | `https://cloudflare-dns.com/dns-query`        | `1.1.1.1`   |
| Domestic DNS for Direct | `https://common.dot.dns.yandex.net/dns-query` | `77.88.8.8` |

If you prefer Google, change both fields together to `https://dns.google/dns-query` and `8.8.8.8`. Pairing Google’s URL
with a Yandex IP can cause certificate verification to fail.

The profile leaves **Fake DNS** off. **Truncate geofiles** loads only the database sections the rules use. See
the [Happ settings reference](https://www.happ.su/main/dev-docs/routing).

## V2Box

The [Settings → Routing guide](v2box.md) covers import, manual setup and DNS checks.

## v2rayN

1. In **Routing settings**, create a rule set named **RU Direct** and open its editor.
2. Download [rules.json](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json)
   and import the file, or copy its link address to import by URL.
3. Enable **RU Direct - Domains** and **RU Direct - IP**. Choose `proxy` for unmatched connections. Save and activate
   the rule set.

For clipboard import, copy the [entire array](../../configs/v2ray/rules.json) from `[` to `]`. See
the [v2rayN rule format](https://github.com/2dust/v2rayN/wiki/Description-of-custom-routing-rules).

## v2rayNG

**Export your current rules first.**
v2rayNG [replaces unlocked entries](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt)
when you import. Locked entries stay at the top.

1. On Android, open **Routing Settings → ⋮**.
2. Copy
   the [JSON contents](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json)
   and choose **Import ruleset from clipboard**. To scan the [QR code](../../configs/v2ray/qr-code.png), choose **Import
   ruleset from QR code**.
3. Check that both `direct` rules are on and no locked entry takes precedence for those domains. Keep `proxy` as the
   default.

## Xray

Insert the rules from [routing.json](../../configs/xray/routing.json) into `routing.rules` after service rules and your
exceptions. Set `routing.domainStrategy` to `IPIfNonMatch` and put [both databases](../README.md#geo-databases) in the
Xray assets directory.

Place the VPN first in `outbounds` and give the `freedom` outbound the tag `direct`. A catch-all rule for TCP and UDP
can match on the first pass, which makes
Xray [skip the second pass for IP rules](https://xtls.github.io/en/config/routing.html).

```bash
xray run -test -config config.json
```

## sing-box

Merge `rules` and `rule_set` from [routing.json](../../configs/sing-box/routing.json) into `route`. Set `final` to
`proxy`. Check that `direct` and `proxy` match your outbound tags.

Download these files to the sing-box working directory or set each `path` to an absolute path. Update the files
manually.

- [geosite-private.srs](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs)
- [geosite-category-ru.srs](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs)
- [geoip-ru.srs](https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs)

If the client only receives a hostname, configure DNS and add
a [resolve action](https://sing-box.sagernet.org/configuration/route/rule_action/) between domain and IP rules to enable
IP matching.

```bash
sing-box check -c config.json
```

## Mihomo

Replace `PROXY` in [routing.yaml](../../configs/mihomo/routing.yaml) with the exact name of your group or proxy. Set
`mode: rule` and merge the entries into `rules`. Keep a single [MATCH rule](https://wiki.metacubex.one/config/rules/) at
the end.

Enable `geodata-mode` for `geoip.dat`. Check that your databases include `private`, `category-ru` and `RU`.

```bash
mihomo -t -f config.yaml
```
