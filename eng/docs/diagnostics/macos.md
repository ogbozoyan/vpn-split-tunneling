# Check routing on macOS

[Русский](../../../ru/docs/diagnostics/macos.md) · **English**

[Back to the guide](../../README.md) · [View the script](../../../scripts/macos/vpn-check.sh)

## Compare two runs

Download the repository and open its root directory in Terminal. The script uses tools included with macOS, runs without sudo and leaves network settings unchanged. It queries external sites, which see the public IP used for each connection. Keep the reports private because they contain IP addresses and network details.

Use `--lang en` or `--lang eng` for English. The default is Russian. Use the same language for both runs.

1. Disconnect the VPN and record your baseline.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee baseline.txt
```

2. Stay on the same network, connect the VPN in TUN mode and compare the reports.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

| Output | How to read it |
|---|---|
| internet-lab.ru and whatismyip.ru | Expect the original ISP address if it is stable |
| ipify, ifconfig.me and ipinfo.io | Expect the VPN address. One provider may use multiple exit addresses |
| api6.ipify.org | Investigate if your ISP’s public IPv6 is visible with the VPN active. A failed request alone is inconclusive |
| DoH | OK means the HTTPS request succeeded with HTTP 200 and a DNS message content type. The script does not inspect the DNS answer inside the packet |
| HTTP | DNS, TCP and total are elapsed times from the start. A 301 or 403 alone does not establish a routing problem |

Compare the addresses yourself. The script cannot identify which address your ISP assigned to you. If only a system proxy is active, curl may bypass it. To test a local SOCKS proxy explicitly, replace 1080 with the port your client uses.

```bash
curl -q --proxy socks5h://127.0.0.1:1080 --max-time 10 https://api.ipify.org
```

## Manual checks

### Public IP and redirects

```bash
curl -4fsS --max-time 10 https://internet-lab.ru/ip -w '\n'
curl -4fsS --max-time 10 https://api.ipify.org -w '\n'
curl -6fsS --max-time 10 https://api6.ipify.org -w '\n'
curl -sSL --max-time 15 -o /dev/null -w '%{url_effective}\n' https://2ip.ru/
```

### Interfaces and system routes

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

Two destinations can share a utun interface. The client can select an outbound after it receives a packet from macOS. Check the public IP and client logs to verify the final route.

### DNS and proxy settings

```bash
scutil --dns
scutil --proxy
networksetup -getdnsservers Wi-Fi
networksetup -getsocksfirewallproxy Wi-Fi
dscacheutil -q host -a name yandex.ru
dig @77.88.8.8 yandex.ru +tries=1 +time=3
dig @1.1.1.1 google.com +tries=1 +time=3
```

Replace Wi-Fi if your network service has a different name. The dig commands deliberately send ordinary DNS queries to the listed servers. Avoid running them while checking for background traffic on port 53. Use client logs to check which resolver the VPN client selected. The script tests the two DoH endpoints independently.

### Watch connections

```bash
nettop
lsof -nP -iTCP -sTCP:ESTABLISHED
```

To inspect your own network traffic on the physical interface, replace en0 with the device name from networksetup. Run one command at a time and open the test site in another tab. Press Ctrl+C to stop.

```bash
sudo tcpdump -ni en0 'udp port 53 or tcp port 53'
sudo tcpdump -ni en0 'host 77.88.8.8 and port 443'
sudo tcpdump -ni en0 'host 1.1.1.1 and port 443'
```

The Happ profile uses Yandex DNS directly for Direct lookups. When the client sends Cloudflare queries through the VPN, the physical interface usually shows packets to the VPN server. Caching, other apps and background activity can affect the results. An empty capture cannot rule out leaks.

[curl manual](https://curl.se/docs/manpage.html) · [Apple packet trace guide](https://developer.apple.com/documentation/network/recording-a-packet-trace)
