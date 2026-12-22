# V2Box on Mac and iPhone

[Русский](../../ru/docs/v2box.md) · **English** · [All clients](../README.md)

Back up your current rules. Start with routing and keep your DNS settings.

## Setup

1. Open **Settings → Routing → Geo Assets**. Update **GeoSite** and **GeoIP**.
2. Go back to **Routing**. Set **Domain Strategy → IPIfNonMatch**.
3. Enable the two built-in **Local Network** rules in the table below.
4. Copy the full [import link][import] starting with `v2box://`. Paste it into
   Safari’s address bar and confirm opening V2Box. On a phone, you can scan
   the [QR code](../../configs/v2box/qr-code.png) from another screen.
5. In **Settings → Routing**, enable **RU - Sites** and **RU - IP**. Use
   **Edit** to move all four rules above broader rules. Set each to `direct`
   and disable duplicates.

| Remarks                       | Domain                | IP              |
|-------------------------------|-----------------------|-----------------|
| Local Network, Private IP     | —                     | `geoip:private` |
| Local Network, Private DOMAIN | `geosite:private`     | —               |
| RU - Sites                    | `geosite:category-ru` | —               |
| RU - IP                       | —                     | `geoip:ru`      |

**Missing a rule?** Select **Add Rule → Outbound Tag → direct**.
Use the table above and leave fields marked with a dash blank. If V2Box adds
`geosite:` or `geoip:` automatically, enter only the part after the colon.

## Verification

1. With the VPN off, record the IPv4 addresses on
   [Yandex](https://yandex.ru/internet/) and [ipify](https://api.ipify.org/).
2. Connect to a VPN server outside Russia. Stay on the same network and refresh
   both pages.

**You’re done** if Yandex shows the original IP and ipify shows the VPN exit IP.
[Different results?](../README.md#troubleshooting)

## DNS

Follow these steps for [Cloudflare][cloudflare] DNS over HTTPS (DoH).
Skip this section to keep your current resolver.

1. Open **Settings → DNS → Add Dns Server**. Select **Type → DNS-over-HTTPS**.
2. Set **Server URL** to `https://cloudflare-dns.com/dns-query`.
   Keep `1.1.1.1` in the IP field and use **+** to add `1.0.0.1`.
3. Tap **Save**, select the new entry and reconnect.
   If two entries have the same label, check **Server URL**.
4. Open **Settings → Diagnostics → Active VPN DNS Configuration**.
   **Type** should read `DNS-over-HTTPS`. If you see `DNS-over-UDP`, select
   **DoH** instead of **DoU** in the DNS list and reconnect.

Configure **Remote/Domestic Servers** separately. For example, use `1.1.1.1`
(Cloudflare) for Remote and `77.88.8.8` (Yandex) for Domestic.
Enable **DNS Options → DNS Log** to check a specific domain.

## Troubleshooting

### Kaspersky shows Verify Certificate

1. If the warning names `1.0.0.1:443` or `1.1.1.1:443`, choose **Cancel**. Leave
   **Always Trust** and **AllowInsecure** off.
2. If **Server URL** uses an IP address, try [DoH with a hostname](#dns). Keep
   other settings unchanged.
3. If the warning returns, restore your previous DNS and reconnect. On a managed
   Mac, contact your administrator.

If you saved an exception yourself, open [Keychain Access][trust] →
**login → Certificates → cloudflare-dns.com**.
Under **Trust**, choose **Use System Defaults**.

### Failed to load category-ru

Update the [geo databases](../README.md#geo-databases). If the error persists,
disable **RU - Sites**. Add **RU - Suffix** via the [import link][suffix] or
[QR code](../../configs/v2box/suffix-qr-code.png).
For manual entry, select `direct` and use `regexp` mode in the domain field.

```text
\.(ru|su|xn--p1ai)$
```

This matches only `.ru`, `.su` and `.рф`. It misses domains such as `vk.com`.
Keep **RU - IP** on if GeoIP loaded.

### Trace a site’s route

1. Open **Settings → Diagnostics**, turn on **Enable Logging** and select
   **Log Level → debug**.
2. Reconnect, visit the site and find its hostname in **Show Logs**. Look for
   `direct` or `proxy`.
3. Turn off verbose logging. Redact IPs, keys and subscription links before
   sharing logs.

### Router unreachable

Check both `private` rules. In **Tunnel Settings**, check
**Include Local Networks** and **Enforce Routes**.

[import]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt
[suffix]: https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/suffix-deeplink.txt
[cloudflare]: https://developers.cloudflare.com/1.1.1.1/infrastructure/network-operators/#available-endpoints
[trust]: https://support.apple.com/guide/keychain-access/kyca11871/mac
