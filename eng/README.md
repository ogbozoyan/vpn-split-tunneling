# RU Direct

[Русский](../README.md) · **English**

Split tunneling rules for VPN clients. Traffic to listed Russian domains,
Russian IP ranges and local devices goes directly through your network
(`direct`). Everything else uses the VPN (`proxy`).

You need a working VPN server or subscription.

## Quick start

1. Back up your rules. With the VPN off, record the IPv4 addresses shown by
   [Yandex][yandex] and [ipify][ipify].
2. Follow the instructions for **one** client below.
3. Connect to a VPN server outside Russia and
   [check both routes](#verification).

| Client | What to install | Quick import |
| --- | --- | --- |
| [V2Box](docs/v2box.md) | Two rules for Russia. Enable both LAN rules separately | [QR code](../configs/v2box/qr-code.png) |
| [Happ](docs/import.md#happ) | Routing profile with DNS settings | [QR code](../configs/happ/qr-code.png) |
| [v2rayN](docs/import.md#v2rayn) | Desktop rule set | [JSON][rules] |
| [v2rayNG](docs/import.md#v2rayng) | Android rule set. Import replaces unlocked rules | [QR code](../configs/v2ray/qr-code.png) |

Editing configuration files? Use the snippet for [Xray](docs/import.md#xray),
[sing-box](docs/import.md#sing-box)
or [Mihomo](docs/import.md#mihomo).

## Verification

Open both sites with the VPN off and on. Stay on the same network and compare
**IPv4** addresses.

| Site | VPN off | VPN on |
| --- | --- | --- |
| [Yandex Internetometer][yandex] | ISP address | Same ISP address |
| [ipify][ipify] | ISP address | VPN exit address |

Switching to a different VPN exit IP should only change the address on ipify.

### Terminal check on macOS and Linux

Run these commands with the VPN off and on. Only the second IP should change.

```bash
curl -q -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -q -4fsS --max-time 10 https://api.ipify.org -w '\n'
```

[Browser and Terminal show different IPs on Mac](docs/diagnostics/macos.md)

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Both sites see the VPN IP | Select the imported profile, update the [geo databases](#geo-databases) and look for the domain in the log. |
| Both see the ISP address | Check the VPN and default route (`proxy`). |
| A foreign site goes direct | [Check for an IP match](#exceptions). |
| Edits have no effect | Reconnect and check the subscription’s `routing`. |
| Pages load slowly | Compare `IPIfNonMatch` and `AsIs` on the same server. |
| Your router is unreachable | Check both `private` rules and LAN access. |
| Kaspersky warns about a Cloudflare certificate | [Check the DoH server URL in V2Box](docs/v2box.md#kaspersky-shows-verify-certificate). |

**Rollback.** Select your previous profile or restore the saved rules.
If you changed DNS, restore it separately. Reconnect.

### Exceptions

A foreign site may use a Russian IP. Temporarily remove only `geoip:ru`,
keeping `geoip:private`. In V2Box, just disable **RU - IP**. Reconnect.
Test the site and restore `geoip:ru`. If the route changed, add a `proxy` rule
for the domain above the rules for Russia.

Check the final hostname in the log. For example, `2ip.ru` may redirect to
`2ip.io`, and an embedded video may load from a different domain.

## Geo databases

- [geosite.dat][geosite] groups domains. The [category-ru][category] list
  includes Russian services outside `.ru`.
- [geoip.dat][geoip] lists Russian IP ranges under `geoip:ru`.

Keep domain and IP rules separate in Xray. Either match is enough for `direct`.
With `IPIfNonMatch`, Xray can look up the IP if no rule matches the hostname.
With `AsIs`, it skips this lookup.

A public IP check cannot identify your DNS resolver. See the
[V2Box log](docs/v2box.md#dns)
or [Happ settings](docs/import.md#dns-in-happ).

[macOS diagnostics](docs/diagnostics/macos.md) ·
[DNS Leak Test](https://www.dnsleaktest.com/) ·
[IPv6](https://test-ipv6.com/) · [WebRTC](https://browserleaks.com/webrtc) ·
[MIT license](../LICENSE)

[yandex]: https://yandex.ru/internet/
[ipify]: https://api.ipify.org/
[rules]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
[geosite]: https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat
[geoip]: https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat
[category]: https://github.com/v2fly/domain-list-community/blob/master/data/category-ru
