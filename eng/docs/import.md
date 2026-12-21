# Import RU Direct rules

[Русский](../../ru/docs/import.md) · **English**

[Contents](../README.md#contents) · [Verify routing](../README.md#verify-routing) · [Set up DNS](../README.md#split-dns)

| Client | Format |
|---|---|
| [Happ](#happ) | Routing and DNS profile via link or QR code |
| [V2Box](#v2box) | v2box:// link for iOS and macOS |
| [v2rayN](#v2rayn) | JSON array from a file, URL or clipboard |
| [v2rayNG](#v2rayng) | JSON array from the clipboard or a QR code |
| [Xray](#xray) · [sing-box](#sing-box) · [Mihomo](#mihomo) | Snippets for an existing configuration |

Back up your current rules and keep your subscription in place. Configure DNS separately for every client except Happ. These files contain no VPN server credentials.

The two Direct rules match domains and IPs independently. Set Proxy as the default outbound for all other connections. Start with `IPIfNonMatch` if your client supports it. Check the [geo databases](../README.md#geo-databases) and update them if any categories are missing.

## Happ

1. Copy the **contents** of [deeplink.txt](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/happ/deeplink.txt) and import from the clipboard in Happ, or scan the [QR code](../../configs/happ/qr-code.png). Import may update an existing profile with the same name.
2. Select **RU Direct (Cloudflare + Yandex)**. The link uses `happ://routing/add/`, so you need to activate the profile manually.
3. Wait for the geo databases to load, reconnect to your server and compare the public IPs.
4. To customize the rules, import the [JSON profile](../../configs/happ/ru-direct.json) into the [Happ Routing Builder](https://routing.happ.su/en). This profile contains no subscription data.

See the [Happ routing documentation](https://www.happ.su/main/dev-docs/routing). If your provider supplies a full Xray JSON configuration, its embedded rules can override settings in the app.

## V2Box

**iOS and macOS** · [Copy the link](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2box/deeplink.txt) · [QR code](../../configs/v2box/qr-code.png) · [View JSON](../../configs/v2box/rules.json)

1. Open the text file and copy the entire line beginning with `v2box://routes?multi=`. Choose Raw if GitHub displays a file preview.
2. Open **Home → Routing** and turn on **Enable Routing**. Use the inward arrow to import from the clipboard. Alternatively, open the copied link in Safari and confirm that you want to open V2Box. The QR code encodes the same link.
3. Check that **RU Direct - Domains** and **RU Direct - IP** are enabled with the direct outbound. Verify that the app kept the `geosite:` and `geoip:` prefixes. If the databases fail to load, check **Geo Assets**.
4. Check for other rules that send all traffic through Direct. Select your server and reconnect.

The format follows a [community V2Box example](https://github.com/NikitaNekhay/vpn-routing-rules). Link support varies by version. For manual setup, see the [routing rules](../README.md#routing-rules).

## v2rayN

**Windows, macOS and Linux** · [Download rules.json](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) · [View on GitHub](../../configs/v2ray/rules.json)

1. Open **Routing settings**. Create a separate rule set named **RU Direct** and open its editor.
2. Import the file, or paste the address below into the URL field and choose the URL import option. For clipboard import, copy the complete JSON array from `[` through `]`.
3. Check that both direct rules are enabled. Select proxy as the final outbound, save and activate the rule set, then reconnect.

```text
https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json
```

[v2rayN rule format](https://github.com/2dust/v2rayN/wiki/Description-of-custom-routing-rules) · [Rule editor source](https://github.com/2dust/v2rayN/blob/master/v2rayN/ServiceLib/ViewModels/RoutingRuleSettingViewModel.cs)

## v2rayNG

**Android** · [Copy JSON](https://raw.githubusercontent.com/ogbozoyan/vpn-split-tunneling/main/configs/v2ray/rules.json) · [JSON QR code](../../configs/v2ray/qr-code.png)

> [!WARNING]
> Import replaces unlocked rules. Save the current set in a file or note before copying the new JSON. Locked rules may stay above imported rules.

1. Open **Routing Settings** and tap **⋮**.
2. Copy the JSON on your phone and choose **Import ruleset from clipboard**. If the QR code is on another screen, choose **Import ruleset from QR code** in the same menu.
3. Check both direct rules, the priority of retained rules and the default outbound. Reconnect.

v2rayNG and v2rayN use the same JSON array. Their rule editors expect a list without the outer Xray `routing` object. The Android QR code contains the JSON itself, so it works without downloading the rules from GitHub.

[v2rayNG example](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/assets/custom_routing_white_russia) · [Import handler](https://github.com/2dust/v2rayNG/blob/master/V2rayNG/app/src/main/java/com/v2ray/ang/handler/SettingsManager.kt)

## Xray

Insert the two Direct rules from [routing.json](../../configs/xray/routing.json) after required client rules and explicit exceptions, before any catch-all rule. Check that the freedom outbound has the tag `direct`. Put your VPN outbound **first in outbounds** so Xray uses it by default. A catch-all TCP/UDP rule can prevent the second IPIfNonMatch pass. Verify the default outbound before removing such a rule.

Place [geosite.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat) and [geoip.dat](https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat) in the Xray resource directory. If the client receives only IPs, domain rules require a way to identify the hostname, such as sniffing.

Check the merged file against the [Xray routing documentation](https://xtls.github.io/en/config/routing.html) and run the configuration test.

```bash
xray run -test -config config.json
```

## sing-box

The [routing.json snippet](../../configs/sing-box/routing.json) uses route actions and local binary rule sets. Merge the `rules` and `rule_set` arrays into your existing `route` section. Check the `direct` and `proxy` outbound tags. Use absolute paths in `path` or put the files in the core’s working directory.

| File | Source |
|---|---|
| geosite-private.srs | [sing-geosite](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-private.srs) |
| geosite-category-ru.srs | [sing-geosite](https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-ru.srs) |
| geoip-ru.srs | [sing-geoip](https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-ru.srs) |

Update local files manually. IP rules require a known destination IP. For domain targets, configure DNS and add a [resolve action](https://sing-box.sagernet.org/configuration/route/rule_action/) after the domain rules if needed. The built-in private address check can differ from Xray’s geoip:private list.

```bash
sing-box check -c config.json
```

## Mihomo

Replace `PROXY` in [routing.yaml](../../configs/mihomo/routing.yaml) with the exact name of your group or proxy. Use rule mode and databases that include private, category-ru and RU. For geoip.dat, enable geodata-mode and configure a source in your client. Verify that the selected database supports private. Merge the rules and keep a single MATCH at the end.

```bash
mihomo -t -f config.yaml
```

[Mihomo rules reference](https://wiki.metacubex.one/config/rules/). A syntax check cannot establish which route a connection takes. Check public IPs and the client log after import.
