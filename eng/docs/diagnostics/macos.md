# macOS diagnostics

[Русский](../../../ru/docs/diagnostics/macos.md) · **English** ·
[Browser check](../../README.md#verification)

[vpn-check.sh](../../../scripts/macos/vpn-check.sh) contacts external sites and
prints network settings.
Redact IP addresses before sharing your reports.

## 1. Record your IP with the VPN off

[Download the archive](https://github.com/ogbozoyan/vpn-split-tunneling/archive/refs/heads/main.zip)
and extract it.
In Terminal, open the folder containing `README.md` and `scripts`. Disconnect
the VPN and run this command.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee baseline.txt
```

## 2. Run the check with the VPN on

Stay on the same network. Connect to a VPN server outside Russia and run both
commands in the same window.

```bash
bash scripts/macos/vpn-check.sh --lang en 2>&1 | tee vpn-report.txt
diff -u baseline.txt vpn-report.txt
```

## 3. Compare the results

In the `diff` output, `-` marks lines from the first run and `+` marks lines
from the second.
If a line is missing, check `vpn-report.txt`. The comparison may omit identical
lines.

| Report entry | Expected result with the VPN on |
| --- | --- |
| internet-lab.ru, whatismyip.ru | Your ISP address stays the same |
| api.ipify.org, ifconfig.me, ipinfo.io | The VPN exit IP appears |
| api6.ipify.org | VPN IPv6. Check the tunnel if you see your ISP’s IPv6 |
| DoH | `OK 200` means the resolver responded to the DNS over HTTPS test |
| HTTP | Compare `total` for the same site. It includes DNS and TCP |

## Troubleshooting

**One site times out.** Compare the other sites in the same row.
A failed request tells you nothing about the route.

**Browser and Terminal show different IPs.** Open
[ipify](https://api.ipify.org/) in your browser and compare it
with the same entry in the report. Your shell and browser may use different
proxies. Check the macOS proxy settings
and the names of proxy variables in your shell.

```bash
scutil --proxy
env | grep -iE '^(https?|all|no)_proxy=' | cut -d= -f1
```

If your client already listens on a local SOCKS port, replace `1080` with that
port and retry through the proxy.

```bash
curl -q --proxy socks5h://127.0.0.1:1080 --max-time 10 https://api.ipify.org
```

**DoH works, but which resolver did my client use?** The script queries
Cloudflare and Yandex itself.
Look up the domain in the client log.
[How to check DNS in V2Box](../v2box.md#dns).

**Both DNS servers use the same interface.** Compare the `interface` field in
the output.

```bash
route -n get 1.1.1.1
route -n get 77.88.8.8
```

Both can use the same `utun` interface. The VPN client then chooses `direct` or
`proxy` for each connection.
