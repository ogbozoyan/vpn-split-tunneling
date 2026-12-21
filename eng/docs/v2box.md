[Русский](../../ru/docs/v2box.md) · **English** · [Back to the guide](../README.md)

# V2Box on Mac and iPhone

You need four enabled rules in **Settings → Routing**. V2Box includes two of them. The [import link](#import) adds the
other two. Keep your existing subscription.

## Rules

1. Back up your settings. If you have the older **RU Direct - Domains** and **RU Direct - IP** entries, disable them
   while testing.
2. Open **Settings → Routing → Geo Assets** and update [GeoSite and GeoIP](../README.md#geo-databases).
3. Under **Route Settings → Domain Strategy**, choose `IPIfNonMatch`. This lets V2Box check the IP if no rule matches
   the hostname.
4. Under **Move to order routes**, look for `geosite:private` and `geoip:private` in the small print below the rule
   names. Enable both `direct` entries. Leave the China, Google and UDP 443 blocking rules off unless you need them.

If the built-in entries are missing, use **Add Rule**. Enter `geosite:private` in **Domain** for one entry and
`geoip:private` in **IP** for the other. Choose **direct** for both.

## Import

[Copy the link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) · [QR code](../../configs/v2box/qr-code.png) · [JSON](../../configs/v2box/rules.json)

Copy the entire `v2box://routes?multi=…` line and open it in Safari. Confirm that you want to open V2Box. Look for
**RU - Sites** and **RU - IP** in **Settings → Routing**.

If both entries appear, check them against the table and skip manual entry. Support
for [this link format](https://github.com/NikitaNekhay/vpn-routing-rules) varies by client version.

### Filling in Add Rule

Select **Add Rule** for each missing entry. Choose **Outbound Tag → direct**. Leave fields marked with a dash blank.
Leave ports and protocols unrestricted.

| Remarks    | Domain                | IP         |
|------------|-----------------------|------------|
| RU - Sites | `geosite:category-ru` | —          |
| RU - IP    | —                     | `geoip:ru` |

Enable both entries. Use **Edit** to place them below the `private` rules and above any broader rule that might match
first. Reconnect and [compare IP addresses](../README.md#verify-routing).

## Troubleshooting

**Yandex shows the VPN address.** Check the text below **RU - Sites**. It should read `geosite:category-ru`. If the
editor adds `geosite:` automatically, enter only `category-ru`. Use the built-in `geosite:cn` entry as a model.

**The log says category-ru failed to load.** If updating GeoSite did not help, disable **RU - Sites**. Replace it with
**RU - Suffix** using the `direct` outbound. Use
the [link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/suffix-deeplink.txt)
or [QR code](../../configs/v2box/suffix-qr-code.png).

For manual entry, select `regexp` mode and paste the [rule expression](../../configs/v2box/suffix-rules.json) without a
prefix. In a raw Xray rule field, prepend `regexp:` instead.

```text
\.(ru|su|xn--p1ai)$
```

This covers only .ru, .su and .рф. It misses names such as `vk.com`. Keep **RU - IP** enabled if GeoIP loaded
successfully.

**A foreign site goes direct.** Disable **RU - IP** and try again. If the route changes, the site’s IP matched a Russian
range. To make an exception for one site, add a `proxy` rule for its domain above **RU - IP**.

## DNS

Test routing with your current DNS settings first. To use Cloudflare and Yandex, open **Settings → DNS**. Set the two
addresses separately from the protocol selector below **Add Dns Server**.

| Field                     | Value                                          |
|---------------------------|------------------------------------------------|
| Remote DNS Server         | `1.1.1.1`                                      |
| Domestic DNS Server       | `77.88.8.8` for Yandex or `8.8.8.8` for Google |
| List below Add Dns Server | `DoH: 1.1.1.1` for DNS over HTTPS              |
| Query Strategy            | `UseIP` for IPv4 and IPv6                      |
| FakeDNS                   | OFF for testing with real addresses            |

Reconnect and open **Settings → Diagnostics → Active VPN DNS Configuration**. If **Type** still reads `DNS-over-UDP`,
check whether you selected DoU or DoH.

**Type** shows the active VPN’s DNS protocol. To find out whether Yandex handles queries for Russian sites, look for
resolver selection in the log. **Device DNS Servers** lists the system’s DNS addresses.

In **DNS Options**, leave **Disable Cache** off to keep caching enabled. Leaving **Disable Fallback** and **Disable
Fallback If Match** off allows fallback queries.

## Tunnel

These rules require no changes to **Use Xray TUN**, the memory limit, **Mux** or **XHTTP Optimization**. Keep
**AllowInsecure** off so the client verifies certificates.

If you cannot reach your router, check **Include Local Networks** and **Enforce Routes** in **Tunnel Settings**. Use one
network when comparing addresses. You can leave **WiFi + Cellular** and **Share SOCKS5 & HTTP Proxy** off.

## Verification

If the [browser checks](../README.md#step-by-step-browser-checks) give unexpected results, trace one request.

1. In **Settings → Diagnostics**, turn on **Enable Logging** and select **Log Level → debug**. For DNS queries, also
   enable **DNS Options → DNS Log**.
2. Reconnect, visit the site and look up its hostname under **Show Logs**. Check for a `direct` or `proxy` outbound and
   any database errors.
3. Turn off verbose logging. Redact addresses, keys and subscription links before sharing any log excerpts.

[Terminal checks on macOS](diagnostics/macos.md) · [V2Box release notes](https://apps.apple.com/gb/app/v2box-v2ray-client/id6446814690?platform=mac)
