[Русский](../README.md) · **English**

# VPN Split Tunneling — RU Direct

## Contents

1. [Overview](#overview)
2. [Quick start](#quick-start)
   - [General setup](#general-setup)
   - [Client presets](#client-presets)
3. [How and why split tunneling works](#how-and-why-split-tunneling-works)
4. [Verify routing](#verify-routing)
   - [Step-by-step browser checks](#step-by-step-browser-checks)
   - [Ready-to-run scripts](#ready-to-run-scripts)
5. [Reference](#reference)

## Overview

**RU Direct** connects to listed Russian services and local devices directly through your network. Other connections use your selected VPN server by default. For example, a video stream that goes direct uses none of your VPN data allowance.

## Quick start

Back up your current rules. You need a server or an active subscription. If your app has a [preset](#client-presets), skip to the import instructions.

### General setup

**V2Box on Mac or iPhone** — start with [Settings → Routing](docs/v2box.md).

1. Open routing settings and enable rule-based routing. Set **Proxy** as the default for unmatched connections. In Happ, turn on **Global Proxy**.
2. Update the [geo databases](#geo-databases). For clients that support Xray syntax, create two independent **Direct** rules. Use `geosite:category-ru` and `geosite:private` for domains, and `geoip:ru` and `geoip:private` for IPs. Either rule can match.
3. Leave the **Block** and **Proxy** exception lists empty. If available, set **Domain Strategy** to `IPIfNonMatch`.
4. If the client supports [split DNS](#split-dns), choose Yandex for Direct and Cloudflare for Proxy. Check the URL and IP pairs in the table.
5. Save and select the profile, reconnect to your server and [verify both routes](#verify-routing).

### Client presets

Select the app name for instructions. For clipboard import, copy the entire contents of the linked file.

| App and instructions | What to import | QR code |
|---|---|---|
| [Happ](docs/import.md#happ) | Copy the [profile link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt) for routing and DNS | [Happ](../configs/happ/qr-code.png) |
| [V2Box for iOS and macOS](docs/v2box.md) | Copy the [import link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) for two RU rules. [Enable private entries and check DNS](docs/v2box.md#rules) | [V2Box](../configs/v2box/qr-code.png) |
| [v2rayN for desktop](docs/import.md#v2rayn) | Import the [JSON file](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) or paste its contents | — |
| [v2rayNG for Android](docs/import.md#v2rayng) | Paste the [JSON array](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) in Routing Settings | [v2rayNG](../configs/v2ray/qr-code.png) |

> [!WARNING]
> Importing rules in v2rayNG can replace unlocked rules. Export your current set first. Configure DNS separately in V2Box, v2rayN and v2rayNG.

**Editing a core configuration directly?** See the snippets for [Xray](docs/import.md#xray), [sing-box](docs/import.md#sing-box) and [Mihomo](docs/import.md#mihomo).

After import, check that Proxy is the default outbound and reconnect. [Yandex](https://yandex.ru/internet/) should show your ISP address and [ipify](https://api.ipify.org/) should show your VPN address.

<details>
<summary>Show QR codes to scan from a second screen</summary>

**Happ** · Routing and DNS profile

<img src="../configs/happ/qr-code.png" width="360" alt="Happ profile">

**V2Box** · Two RU rules only. [V2Box setup](docs/v2box.md)

<img src="../configs/v2box/qr-code.png" width="360" alt="V2Box rules">

**v2rayNG** · Scan from Routing Settings

<img src="../configs/v2ray/qr-code.png" width="320" alt="v2rayNG rules">

</details>

## How and why split tunneling works

Split tunneling[^split] lets the client choose a route for each connection. For example, Yandex matches a Direct rule and sees your ISP address. If ipify matches no rules, it uses the default Proxy route and sees the VPN server’s IP address.

```mermaid
flowchart TD
    A["New connection"] --> B{"Explicit rule?"}
    B -->|Block| C["Block"]
    B -->|Proxy| P["Via VPN"]
    B -->|No| D{"Local name or listed RU domain?"}
    D -->|Yes| F["Direct"]
    D -->|No| G{"Local or Russian IP?"}
    G -->|Yes| F
    G -->|No| P
```

**Block → Proxy → Direct** sets the order in which the client checks rules locally. The first matching group determines the route. Checking a Proxy rule sends no traffic to the VPN server. When Block and Proxy are empty, their order has no effect.

| Destination | Expected route |
|---|---|
| Sber, T-Bank, Gosuslugi, Yandex, Ozon, VK | Direct for domains or IPs on the Russian lists |
| Home router, NAS | Direct for local addresses |
| GitHub, ChatGPT, YouTube and other sites | Proxy unless a Direct rule matches |

An app can use several servers. Check sign-in, API calls and video streams separately.

## Verify routing

### Step-by-step browser checks

1. **Disconnect the VPN.** Open [Yandex Internetometer](https://yandex.ru/internet/) and [ipify](https://api.ipify.org/). Note the address each site shows. Compare IPv4 with IPv4 and IPv6 with IPv6.
2. **Connect the VPN.** Choose a server abroad and stay on the same network. Reopen [Yandex](https://yandex.ru/internet/). If your ISP address is stable, it should stay the same.
3. **Check the VPN exit.** Reload [ipify](https://api.ipify.org/). Expect the VPN exit IP. Cross-check with [IPinfo](https://ipinfo.io/) or [2ip.io](https://2ip.io/). Compare addresses because city estimates can be inaccurate.
4. **Switch to a server with a different exit IP.** Repeat steps 2 and 3. The address on Yandex should stay the same while the address on ipify changes.
5. **Test the services you use.** Open a banking app, a government service and your home router. If a route is unclear, look up the hostname and outbound in your client logs. See the [profile checklist](#profile-checklist) and [troubleshooting table](#troubleshooting) if needed.

**Example of a successful test.** Yandex shows your regular ISP address and 2ip.io shows the VPN exit in Berlin. If 2ip.ru redirects to 2ip.io, the client makes a new routing decision for the new hostname.

<details>
<summary>Additional checks for DNS, WebRTC, IPv6 and data usage</summary>

| Test | Expected result |
|---|---|
| [DNS Leak Test](https://www.dnsleaktest.com/) → Extended test, [BrowserLeaks DNS](https://browserleaks.com/dns) | Cloudflare for these lookups. Multiple addresses from one operator are normal |
| [Cloudflare Help](https://1.1.1.1/help) | DoH should show Yes when using Cloudflare for Remote DNS |
| [IPLeak](https://ipleak.net/), [WebRTC](https://browserleaks.com/webrtc) | WebRTC on a proxied site should not show your ISP’s public address |
| [IPv6](https://test-ipv6.com/) | A VPN IPv6 address or no IPv6 connectivity. A score of 0/10 alone does not establish a leak |

- [ ] Switch between Wi-Fi and mobile data. Compare each network against its own baseline.
- [ ] Record VPN usage on the server before and after ten minutes of Russian video. Repeat with a proxied stream of the same quality. Allow time for the counter to update.
- [ ] If the client logs routing and DNS decisions, check the relevant domains and resolvers. Restore the normal log level afterwards.

A successful Cloudflare test only covers the tested queries. Look for Yandex in the client’s DNS logs for direct destinations. A website sees the connection’s public IP, which does not identify the DNS resolver.

</details>

### Ready-to-run scripts

**Quick IPv4 check for macOS and Linux.** Run this in a terminal with the VPN off, then again with the VPN in TUN mode. The first line should keep your ISP address and the second should show the VPN exit.

```bash
curl -q -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -q -4fsS --max-time 10 https://api.ipify.org -w '\n'
```

**Full macOS report.** Review [vpn-check.sh](../scripts/macos/vpn-check.sh), download the project and run the first command from its root with the VPN off.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee baseline.txt
```

Connect in TUN mode and compare the reports.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

In the `diff` output, lines with `-` show the baseline and lines with `+` show the VPN run. If you only use a system proxy, `curl` may bypass it. These scripts contact external sites. Redact IP addresses before sharing reports. [Read the results and check DNS on macOS](docs/diagnostics/macos.md).

## Reference

[Routing rules](#routing-rules) · [Profile settings](#profile-settings) · [Geo databases](#geo-databases) · [Split DNS](#split-dns) · [Performance](#performance) · [Profile checklist](#profile-checklist) · [Troubleshooting](#troubleshooting) · [Limitations](#limitations) · [Glossary](#glossary) · [Documentation](#documentation)

### Routing rules

In Happ, open **Edit rules → Direct**. In [V2Box](docs/v2box.md), enable both built-in private rules and add two RU entries. For v2rayN and v2rayNG, use [import](docs/import.md). When entering rules manually, keep domains and IPs in separate groups.

```text
geosite:category-ru
geoip:ru
geosite:private
geoip:private
```

| Rule | What it matches |
|---|---|
| `geosite:category-ru` | Russian service domains and listed suffixes including .ru, .рф and .su |
| `geoip:ru` | Addresses the database assigns to Russia |
| `geosite:private` | Local hostnames |
| `geoip:private` | Private and special-purpose address ranges |

**GeoSite**[^site] checks a name. **GeoIP**[^ip] checks an address, so it can also match connections where the client only knows the destination IP.

Start with **Proxy** and **Block** empty. If a foreign service uses a Russian CDN address, put its domain, such as `domain:example.org`, in Proxy ahead of Direct. For optional ad blocking, add `geosite:category-ads-all` to Block. If sign-in stops working, try disabling that rule.

### Profile settings

These settings apply to Happ. [V2Box](docs/v2box.md) has individual rule switches.

| Setting | Recommended value | Effect |
|---|---|---|
| Default outbound | Proxy | Handles connections that match no rules |
| Global Proxy in Happ | ON | Sets Proxy as the default outbound |
| Domain Strategy | IPIfNonMatch | Resolves the domain for IP matching if the first pass finds no match |
| Fake DNS | OFF | Keeps real addresses in DNS responses |
| Truncate geofiles | ON | Loads only the database sections used by the profile |
| Rules Evaluation Order | Block → Proxy → Direct | Gives priority to blocks and explicit proxy exceptions |
| Geo database updates | Automatic where supported | Keeps the lists current |

In some clients, Global mode sends every connection through a single outbound. Choose rule-based routing with Proxy as the default.

### Geo databases

[GeoSite.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat) · [GeoIP.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat) · [Loyalsoldier source](https://github.com/Loyalsoldier/v2ray-rules-dat)

Inspect the lists for [Russian services](https://github.com/v2fly/domain-list-community/blob/master/data/category-ru), [top-level domains](https://github.com/v2fly/domain-list-community/blob/master/data/tld-ru), [banks](https://github.com/v2fly/domain-list-community/blob/master/data/category-bank-ru), [government services](https://github.com/v2fly/domain-list-community/blob/master/data/category-gov-ru) and [marketplaces](https://github.com/v2fly/domain-list-community/blob/master/data/category-ecommerce-ru).

### Split DNS

The table applies to Happ. [V2Box → DNS](docs/v2box.md#dns) has two addresses and a separate protocol selector.

DNS[^dns] looks up an IP address for a hostname. DoH[^doh] encrypts queries on their way to the resolver. The resolver operator can see the names you request.

| Purpose | Provider | DoH URL | DoH IP |
|---|---|---|---|
| Remote DNS via Proxy | Cloudflare | `https://cloudflare-dns.com/dns-query` | `1.1.1.1` |
| Domestic DNS via Direct | Yandex | `https://common.dot.dns.yandex.net/dns-query` | `77.88.8.8` |
| Alternative DNS | Google | `https://dns.google/dns-query` | `8.8.8.8` |

> [!IMPORTANT]
> Change the DoH URL and IP together. Pairing dns.google with the Yandex address 77.88.8.8 can cause a TLS certificate error. The Yandex DoH hostname includes the word dot.

### Performance

| Xray strategy | When the router looks up an IP |
|---|---|
| AsIs | No extra lookup. An unlisted domain with a Russian IP may go through Proxy |
| IPIfNonMatch | After a first pass with no matches. Start here |
| IPOnDemand | When the router reaches a rule that requires an IP |

Direct traffic reduces the load on your VPN server. In TUN mode the client may still process those packets locally. If sites open slowly, compare AsIs and IPIfNonMatch on the same connection. Keep geofile trimming enabled where available and turn off verbose logs after testing.

### Profile checklist

- [ ] Select rule-based routing with Proxy as the default.
- [ ] Check that both geo databases loaded and contain the required categories.
- [ ] Route Russian domains, Russian IPs and local networks through Direct.
- [ ] Check the priority of explicit exceptions.
- [ ] Verify that each DoH hostname and IP belong to the same service.
- [ ] Select the profile and reconnect after changing the rules.

### Troubleshooting

| Symptom | What to check |
|---|---|
| Every site shows the VPN IP | Check the active profile, installed categories and whether your subscription allows client rules |
| Every site shows the ISP IP | Check the default outbound, TUN mode and app proxy settings |
| A Russian service uses the VPN | Find its hostname in the logs and add it to Direct if needed |
| A foreign site goes direct | Look for a Russian CDN address. Add a specific Proxy exception |
| 2ip.ru shows the VPN IP | Check the final hostname. A redirect to 2ip.io starts a new request |
| Pages open slowly | Check both DoH pairs and compare domain strategies |
| DNS requests fail TLS verification | Check the DoH URL and IP. Keep certificate verification enabled |
| VPN closes on iOS | Check logs and geofile trimming |
| Safari shows an unexpected IP | Check whether iCloud Private Relay affects the test |
| A proxied site sees your ISP’s public IPv6 | Check that the tunnel covers IPv6 |
| Home network is unavailable | Check private rules and local network permissions |
| Profile changes have no effect | Look for embedded routing rules in the provider’s full JSON configuration |

### Limitations

Geo databases can fall behind. Russian companies may host services abroad, and foreign domains may use Russian IPs. The `geoip:ru` rule sends those addresses through Direct too. To avoid that, remove the rule and keep the domain categories and local exceptions you need. The `category-ru` list still includes all .ru domains.

Direct destinations see your ISP’s public IP. Some apps use their own DNS resolver. Tests on a few sites only establish how those connections behaved.

### Glossary

| Term | Meaning |
|---|---|
| Direct / Proxy / Block | Connect directly, use the VPN server or deny the connection |
| TUN | Virtual network interface that delivers IP packets to the client |
| Xray | Networking core that selects routes and handles connections |
| CDN | Content delivery network for video, images and other data |
| CIDR | Notation for address ranges, such as 192.168.0.0/16 |
| IPv4 and IPv6 | IP versions that may use different routes |
| WebRTC | Browser technology for exchanging audio, video and data |
| DoT / DoU | DNS over TLS or conventional DNS over UDP without built-in encryption |
| DNS leak | A DNS query takes an unintended route or reaches an unexpected resolver |

### Documentation

[Import instructions](docs/import.md) · [Happ](https://www.happ.su/main/dev-docs/routing) · [Happ Routing Builder](https://routing.happ.su/en) · [Xray Routing](https://xtls.github.io/en/config/routing.html) · [Xray DNS](https://xtls.github.io/en/config/dns.html) · [sing-box](https://sing-box.sagernet.org/configuration/route/) · [Mihomo](https://wiki.metacubex.one/config/rules/) · [Cloudflare](https://developers.cloudflare.com/1.1.1.1/) · [Yandex DNS](https://dns.yandex.ru/) · [Google DNS](https://developers.google.com/speed/public-dns/)

[MIT License](../LICENSE)

[^split]: Split tunneling selects a direct or VPN route for each connection.
[^site]: GeoSite groups domain names by service, region or purpose.
[^ip]: GeoIP groups IP address ranges by country or organization.
[^dns]: The Domain Name System looks up network addresses by name.
[^doh]: DNS over HTTPS carries DNS queries over an encrypted HTTPS connection.
