[Русский](../README.md) · **English**

# RU Direct

RU Direct is a set of split tunneling rules. It sends traffic to listed Russian services and local devices directly
through your network. Everything else goes through the VPN by default.

You need your own VPN server or subscription. You can keep the same rules when switching servers.

## Contents

1. [Overview](#ru-direct)
2. [Quick start](#quick-start)
    - [General setup](#general-setup)
    - [Client presets](#client-presets)
3. [How routing works](#how-routing-works)
4. [Verify routing](#verify-routing)
    - [Step-by-step browser checks](#step-by-step-browser-checks)
    - [Ready-to-run scripts](#ready-to-run-scripts)
5. [Reference](#reference)

## Quick start

Back up your current rules. If your app appears in the [presets table](#client-presets), follow the link for your app
and skip manual setup.

### General setup

1. Enable rule-based routing. Choose `proxy` for connections that match no rules.
2. Update the [geo databases](#geo-databases). In Xray clients, add two separate rules with the `direct` outbound.

   | Field        | Values                                   |
   |--------------|------------------------------------------|
   | Domains      | `geosite:category-ru`, `geosite:private` |
   | IP addresses | `geoip:ru`, `geoip:private`              |

3. Set **Domain Strategy** to `IPIfNonMatch` if your client supports it.
4. Save and select the rules, then reconnect to the VPN.

### Client presets

| Instructions                      | What you get                                                   | QR code                                |
|-----------------------------------|----------------------------------------------------------------|----------------------------------------|
| [Happ](docs/import.md#happ)       | Routing and DNS settings                                       | [Profile](../configs/happ/qr-code.png) |
| [V2Box](docs/v2box.md)            | Two rules for Russia. Enable the built-in LAN rules separately | [Rules](../configs/v2box/qr-code.png)  |
| [v2rayN](docs/import.md#v2rayn)   | JSON for the desktop rule editor                               | —                                      |
| [v2rayNG](docs/import.md#v2rayng) | The same JSON for Android. Import replaces unlocked rules      | [Rules](../configs/v2ray/qr-code.png)  |

If you edit configuration files directly, choose [Xray](docs/import.md#xray), [sing-box](docs/import.md#sing-box)
or [Mihomo](docs/import.md#mihomo). Each snippet covers routing only.

## How routing works

The client picks a route for each connection. For example, GeoSite[^site] lists `yandex.ru` as a Russian domain. If an
app connects to an IP address without a hostname, the client can check GeoIP[^ip] instead. Either match is enough to go
direct. This is why the profile keeps domains and IPs in separate rules.

**Why does Happ check Proxy before Direct?** The order `Block → Proxy → Direct` determines which rule wins when several
match. The client checks rules locally. Only connections assigned to `proxy` reach the VPN server. RU Direct leaves the
Block and Proxy lists empty and uses Global Proxy for unmatched connections.

**What counts towards the VPN data allowance?** The page and the video player may use different domains. A stream routed
through `direct` uses none of your VPN data allowance. Compare your subscription’s usage counter before and after
playback and look up the stream hostname in the client log.

## Verify routing

### Step-by-step browser checks

1. Disconnect the VPN. Open [Yandex Internetometer](https://yandex.ru/internet/) and [ipify](https://api.ipify.org/).
   Record the IPv4 address each site shows.
2. Connect to a VPN server abroad. Stay on the same network and refresh both pages.
3. Switch to a server with a different exit IP. Refresh both pages again.

| Site   | First server      | Second server                           |
|--------|-------------------|-----------------------------------------|
| Yandex | ISP address       | Same address unless your ISP changed it |
| ipify  | First server’s IP | Second server’s IP                      |

If `2ip.ru` redirects to `2ip.io`, check the address bar. The client picks a new route for the second hostname.

### Ready-to-run scripts

On macOS or Linux, run these commands with the VPN off and again with it on. The first line should keep showing your ISP
address. The second should change to the VPN exit IP.

```bash
curl -q -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -q -4fsS --max-time 10 https://api.ipify.org -w '\n'
```

On Mac, [vpn-check.sh](../scripts/macos/vpn-check.sh) also checks IPv6, DNS availability and response
times. [Run the script and compare reports](docs/diagnostics/macos.md).

## Reference

### Geo databases

Xray and Happ can
use [geosite.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat)
and [geoip.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat)
from [Loyalsoldier](https://github.com/Loyalsoldier/v2ray-rules-dat). See
the [category-ru source list](https://github.com/v2fly/domain-list-community/blob/master/data/category-ru) for coverage.

### Troubleshooting

| Symptom                             | What to check                                                                                                                                     |
|-------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------|
| Both sites see the VPN IP           | Check the active profile, loaded databases and the hostname in the client log                                                                     |
| Both see the ISP address            | Check the VPN connection, browser proxy settings and the default `proxy` outbound                                                                 |
| A foreign site sees the ISP address | The site may use a Russian IP. Add its domain to `proxy` ahead of `direct`. Remove `geoip:ru` if you want to select Russian services by name only |
| Pages load slowly                   | Compare `IPIfNonMatch` and `AsIs` on the same server. With `AsIs`, Xray skips DNS lookups for routing, so some destinations may change routes     |
| Editing rules has no effect         | If the subscription supplies a full Xray configuration, check its `routing` section for embedded rules                                            |
| LAN devices are unreachable         | Check both `private` rules and the app’s local network permission                                                                                 |

### Split DNS

DNS looks up IP addresses for hostnames. A site reports the IP you connected from. To find out which resolver handled a
DNS query, check the client log. [Happ](docs/import.md#dns-in-happ) and [V2Box](docs/v2box.md#dns) use different DNS
controls.

[DNS Leak Test](https://www.dnsleaktest.com/) identifies resolvers for its own queries. Run
the [WebRTC](https://browserleaks.com/webrtc) and [IPv6](https://test-ipv6.com/) tests through the VPN. If your ISP’s
public address appears, check which traffic the tunnel covers. A lack of IPv6 connectivity alone does not indicate a
leak.

[^site]: GeoSite groups hostnames by service, region or purpose. `category-ru`
includes [top-level domains](https://github.com/v2fly/domain-list-community/blob/master/data/tld-ru) and Russian
services hosted under other suffixes.
[^ip]: GeoIP groups IP address ranges. `geoip:ru` covers addresses the database assigns to Russia.

[MIT license](../LICENSE)
