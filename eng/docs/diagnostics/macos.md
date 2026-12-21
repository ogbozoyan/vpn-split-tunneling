[Русский](../../../ru/docs/diagnostics/macos.md) · **English** · [Back to the guide](../../README.md)

# Check routing on a Mac

For a [quick IP check](../../README.md#ready-to-run-scripts), run two commands. If your browser uses the VPN but
Terminal shows your ISP address, start with [proxy settings](#browser-and-terminal-show-different-ips).

## Compare two runs

[vpn-check.sh](../../../scripts/macos/vpn-check.sh) contacts external sites and prints network settings. It uses tools
included with macOS. The reports contain your IP addresses.

[Download the project archive](https://github.com/ogbozoyan/vpn-split-tunneling/archive/refs/heads/main.zip), extract it
and open the directory containing `README.md` and `scripts` in Terminal. Disconnect the VPN and save the first report.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee baseline.txt
```

Connect the VPN on the same network. Save a second report and compare the files.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

In the `diff` output, `-` marks lines from the first run and `+` marks lines from the second. Unchanged lines may be
omitted.

| Report entry                          | What to look for                                                                                                                                   |
|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| internet-lab.ru, whatismyip.ru        | Your ISP address stayed the same                                                                                                                   |
| api.ipify.org, ifconfig.me, ipinfo.io | The address changed to the VPN exit IP                                                                                                             |
| api6.ipify.org                        | If your ISP’s public IPv6 appears, check IPv6 routing. A failed request is inconclusive                                                            |
| DoH                                   | `OK 200` means the server responded over HTTPS with the `application/dns-message` content type. Check the client log to see which resolver it used |
| HTTP                                  | DNS, TCP and total all measure elapsed time from the start of the request. Don’t add them together                                                 |

## Browser and Terminal show different IPs

`curl` can bypass the system proxy. Check the macOS proxy settings and the names of proxy variables in your shell.

```bash
scutil --proxy
networksetup -getsocksfirewallproxy Wi-Fi
env | grep -iE '^(https?|all|no)_proxy=' | cut -d= -f1
```

If the client already listens on a local SOCKS port, replace `1080` with that port. You can leave LAN proxy sharing off.

```bash
curl -q --proxy socks5h://127.0.0.1:1080 --max-time 10 https://api.ipify.org
```

## Where does 2ip.ru redirect?

This command follows redirects and prints the final URL.

```bash
curl -q -sSL --max-time 15 -o /dev/null -w '%{url_effective}\n' https://2ip.ru/
```

## Which interface did macOS choose?

```bash
networksetup -listallhardwareports
scutil --nwi
ifconfig | grep -A 5 '^utun'
route -n get default
route -n get 77.88.8.8
route -n get 1.1.1.1
netstat -rn -f inet
netstat -rn -f inet6
```

Both addresses can use the same `utun` interface. The VPN client receives packets through this interface before deciding
which connections go direct.

## Where do DNS queries go?

```bash
scutil --dns
networksetup -getdnsservers Wi-Fi
dscacheutil -q host -a name yandex.ru
```

The first two commands show DNS settings for macOS and the Wi-Fi service. Replace Wi-Fi if your service has another
name. The last command prints the addresses for `yandex.ru`.

### Query individual DNS servers

These commands send plain DNS queries to the specified servers. Run them separately from any checks for background
traffic.

```bash
dig @77.88.8.8 yandex.ru +tries=1 +time=3
dig @1.1.1.1 google.com +tries=1 +time=3
```

### Watch connections

Use `nettop` or `lsof -nP -iTCP -sTCP:ESTABLISHED` to inspect connections. Use `tcpdump` to check a specific interface.

Replace `en0` with the device name from `networksetup`. Run one command at a time, open a site in the browser and press
Ctrl+C to stop.

```bash
sudo tcpdump -ni en0 'udp port 53 or tcp port 53'
sudo tcpdump -ni en0 'host 77.88.8.8 and port 443'
sudo tcpdump -ni en0 'host 1.1.1.1 and port 443'
```

The first command shows traffic on the standard DNS port. The other two show connections to Yandex and Cloudflare on
port 443. The port alone cannot confirm DoH. Caching or VPN routing may keep a query off the physical interface.

[curl manual](https://curl.se/docs/manpage.html) · [Apple packet trace guide](https://developer.apple.com/documentation/network/recording-a-packet-trace)
