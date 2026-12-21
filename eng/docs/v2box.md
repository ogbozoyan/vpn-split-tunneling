[Русский](../../ru/docs/v2box.md) · **English**

# V2Box on Mac and iPhone

[Guide](../README.md) · [Rules](#rules) · [Import](#import) · [DNS](#dns) · [Tunnel](#tunnel) · [Verification](#verification)

Use this guide if **Settings → Routing** shows **Add Rule** and **Edit**. Set up routing and check your IP addresses first. Adjust DNS separately so you can tell which change made a difference. Keep your subscription and servers.

## Rules

1. Back up your settings. Check for downloaded files and updates in **Settings → Routing → Geo Assets**. You need `category-ru` and `private` in GeoSite, plus `ru` and `private` in GeoIP. [Database sources and contents](../README.md#geo-databases).
2. Set **Route Settings** as shown below. Temporarily turn off older **RU Direct - Domains** and **RU Direct - IP** duplicates if present. Keep any required exceptions.
3. Under **Move to order routes**, use the subtitles to identify and enable the built-in **direct** entries for `geosite:private` and `geoip:private`. The built-in China, Chinese DNS, Google and UDP 443 blocking rules are unnecessary for this setup.
4. Use **Add Rule** to create the two RU entries or [import them](#import). Check the order with **Edit** and turn on each required entry. Reconnect the VPN.

| Route Settings | Starting value | Purpose |
|---|---|---|
| Domain Strategy | `IPIfNonMatch` | Resolve unmatched names for IP rules. With `AsIs`, only known IPs are available and routing adds no DNS lookups |
| Route Only | OFF | Keep the initial setting for testing. This controls whether a detected hostname can replace the original destination |
| Apple on direct | OFF | Avoid a separate exception for Apple services |
| Enable Fragmentation | OFF | Country-based routing does not require fragmentation |

### Filling in Add Rule

Enter **Remarks** and **Outbound Tag**, fill in one destination field and save. Leave ports and protocols unrestricted. If the private entries are missing, create them using the first two rows.

| Order | Remarks | Outbound Tag | Domain | IP |
|---|---|---|---|---|
| 1 | Built-in local names | direct | `geosite:private` | blank |
| 2 | Built-in local IPs | direct | blank | `geoip:private` |
| 3 | RU - Sites | direct | `geosite:category-ru` | blank |
| 4 | RU - IP | direct | blank | `geoip:ru` |

Check the subtitles after saving. Each entry needs exactly one prefix, such as `geosite:category-ru`. If the editor adds `geosite:` automatically, enter only `category-ru`. If you see `full:geosite:…`, follow the format of the built-in `geosite:cn` rule.

Other connections should use the server selected in **Configs**. Avoid a catch-all proxy rule based on ports or network type. It can match before the second pass for IP rules. A foreign service with a Russian IP can also go direct. Disable **RU - IP** for domain-only selection.

## Import

[Copy the link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) · [QR code](../../configs/v2box/qr-code.png) · [Inspect JSON](../../configs/v2box/rules.json)

The link contains only **RU - Sites** and **RU - IP**. Configure DNS, the tunnel, Domain Strategy and built-in rule switches separately.

1. Copy the entire `v2box://routes?multi=…` line. If the **⋯** menu offers clipboard import for routes, use it. Alternatively, open the line in Safari and confirm the switch to V2Box.
2. Return to **Settings → Routing**. Check that both entries appeared and match the table. Use **Add Rule** if they are missing. Keep this link out of subscriptions.
3. Enable the required entries, reconnect and [verify routing](#verification).

### If GeoSite lacks category-ru

Update the database first. If the error persists, disable **RU - Sites** and create **RU - Suffix** with the **direct** outbound. For a separate **regexp** mode, paste this expression without a prefix. For a raw Xray rule field, prepend `regexp:` once.

```text
\.(ru|su|xn--p1ai)$
```

[Import one rule](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/suffix-deeplink.txt) · [QR code](../../configs/v2box/suffix-qr-code.png) · [JSON](../../configs/v2box/suffix-rules.json)

This fallback covers only .ru, .su and .рф. It misses names such as vk.com. Keep **RU - IP** if GeoIP works. If any other category fails to load, disable its entry until you restore the database.

## DNS

**Settings → DNS** has two text fields and a separate list of radio buttons. Keep the existing addresses for the first routing test. Then apply the Cloudflare and Yandex settings if needed.

| Field | Suggested value |
|---|---|
| FakeDNS | OFF for testing with real addresses |
| Query Strategy | `UseIP` for IPv4 and IPv6. Try `UseIPv4` separately to troubleshoot IPv6 problems |
| Remote/Domestic Servers → Remote DNS Server | `1.1.1.1` |
| Remote/Domestic Servers → Domestic DNS Server | `77.88.8.8` for Yandex. Google at `8.8.8.8` is also an option |
| List below Add Dns Server | Select **DoH: 1.1.1.1** instead of **DoU: 1.1.1.1** for DNS over HTTPS |
| DNS Options → DNS Log | OFF except during troubleshooting |
| DNS Options → Disable Cache | OFF to keep caching enabled |
| DNS Options → Disable Fallback | OFF to allow fallback queries |
| DNS Options → Disable Fallback If Match | OFF initially. ON restricts fallback when a DNS rule matches |

Reconnect. Check **Settings → Diagnostics → Active VPN DNS Configuration → Type** for a change from DNS-over-UDP to DNS-over-HTTPS. If UDP remains active, check the selected row and active profile. **Device DNS Servers** lists system addresses and cannot establish the path of an individual lookup.

Selecting DoH for the VPN does not establish that Russian sites use Yandex DNS or that Domestic DNS uses HTTPS. Check resolver selection in logs if available. The numeric Remote and Domestic addresses alone do not set the protocol. You do not need the **DoH URL** and **DoH IP** fields from Happ here.

## Tunnel

Keep **Settings → Tunnel Settings** unchanged if your connection works. Use these values as a baseline for comparison.

| Setting | What to keep for testing |
|---|---|
| Use Xray TUN, Persist Tunnel, Prefer IPv6, Mux, Stop on sleep | OFF if already disabled. Use Xray TUN does not enable routing rules |
| AllowInsecure | OFF to keep certificate verification enabled |
| Memory limit and XHTTP Optimization | Keep current values, for example 30 MB and Normal |
| Enforce Routes, Include All Networks, Include Local Networks | Keep the existing OFF values if your LAN is reachable |
| Include APNs, Include Cellular Services | Leave unchanged for RU routing |
| Kill Switch | Keep your preference. When OFF, traffic may go direct if the VPN drops |

In **Advanced Settings**, leave **WiFi + Cellular** off when comparing IPs. Keep **Share SOCKS5 & HTTP Proxy** off in **Proxy Share Settings** for this test. A port number in a disabled section does not imply a running proxy.

## Verification

1. If you can temporarily disconnect the VPN, record your original IP on [Yandex](https://yandex.ru/internet/) and [ipify](https://api.ipify.org/). Stay on the same network.
2. Select a server abroad. Reopen both pages. Expect your ISP address on Yandex and the VPN exit on ipify. Compare addresses of the same IP version.
3. Switch to a second server with a different exit IP. With a stable ISP address, only ipify should change. If 2ip.ru redirects to 2ip.io, use the final hostname to interpret the result.
4. If both sites use the VPN, temporarily turn off **RU - IP** and test **RU - Sites** alone. To test without GeoSite, try **RU - Suffix** in place of **RU - Sites**. If both go direct, check the connection, other active direct rules and selected configuration.
5. For slow page loads, compare `IPIfNonMatch` and `AsIs` on the same server. Change one setting at a time, reconnect and check both IPs. With `AsIs`, some unlisted domains may use the VPN.
6. In **Settings → Diagnostics**, temporarily turn on **Enable Logging** and select **Log Level → debug**. For DNS, turn on **DNS Options → DNS Log**. Reconnect, reproduce the problem and open **Show Logs**. Look for the hostname, direct/proxy outbound and category loading errors. Turn off verbose logging when done. Keep full logs private.

[Terminal checks on Mac](diagnostics/macos.md) · [V2Box on the App Store](https://apps.apple.com/gb/app/v2box-v2ray-client/id6446814690?platform=mac) · [Import format example](https://github.com/NikitaNekhay/vpn-routing-rules) · [Xray routing](https://xtls.github.io/en/config/routing.html) · [Xray DNS](https://xtls.github.io/en/config/dns.html) · [Yandex DNS](https://dns.yandex.ru/)
