#!/bin/bash
# Read-only network diagnostics. Bash 3.2+ and the tools shipped with macOS.
set -u
export LC_ALL=C

if [ "$(uname -s)" != Darwin ]; then
  echo 'Для полной диагностики нужен macOS.' >&2
  exit 2
fi

if [ -n "${HTTPS_PROXY:-}${https_proxy:-}${ALL_PROXY:-}${all_proxy:-}" ]; then
  echo 'В окружении задан прокси. curl может использовать его вместо системного маршрута.'
fi

public_ip() {
  local name="$1" family="$2" url="$3" answer
  printf '%-28s ' "$name"
  if ! answer=$(curl -q "$family" -fsS --connect-timeout 5 --max-time 10 "$url"); then
    echo 'нет ответа'
    return
  fi
  if [ "$family" = -4 ] && [[ "$answer" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    printf '%s\n' "$answer"
  elif [ "$family" = -6 ] && [[ "$answer" =~ ^[0-9a-fA-F:]+$ ]] && [[ "$answer" == *:* ]]; then
    printf '%s\n' "$answer"
  else
    echo 'ответ не похож на IP, проверьте редирект'
  fi
}

check_doh() {
  local host="$1" ip="$2" result
  # A query for example.com, encoded as a DNS wire message in base64url.
  local query=AAABAAABAAAAAAAAB2V4YW1wbGUDY29tAAABAAE
  printf '%-28s ' "$host"
  if ! result=$(curl -q -sS --noproxy '*' --connect-timeout 5 --max-time 10 \
    --resolve "$host:443:$ip" -H 'Accept: application/dns-message' \
    "https://$host/dns-query?dns=$query" -o /dev/null \
    -w '%{http_code} %{content_type} %{time_total}s'); then
    echo 'не удалось подключиться или проверить сертификат'
    return
  fi
  case "$result" in
    "200 application/dns-message"*) printf 'OK  %s\n' "$result" ;;
    *) printf 'проверить HTTP %s\n' "${result%% *}" ;;
  esac
}

echo '=== Внешний IP по версии каждого сайта ==='
public_ip internet-lab.ru -4 https://internet-lab.ru/ip
public_ip whatismyip.ru -4 https://whatismyip.ru/api/ip
public_ip api.ipify.org -4 https://api.ipify.org
public_ip ifconfig.me -4 https://ifconfig.me/ip
public_ip ipinfo.io -4 https://ipinfo.io/ip
public_ip 'api6.ipify.org (IPv6)' -6 https://api6.ipify.org

echo '=== Сетевые интерфейсы и маршрут по умолчанию ==='
ifconfig -l
route -n get default | grep -E 'gateway:|interface:'
echo '=== Системные DNS и настройки прокси ==='
scutil --dns | grep nameserver | sort -u
scutil --proxy | grep -E 'Enable|Port'

echo '=== Доступность DoH и проверка TLS ==='
check_doh cloudflare-dns.com 1.1.1.1
check_doh common.dot.dns.yandex.net 77.88.8.8

echo '=== Время от начала запроса до каждой фазы, секунды ==='
for host in yandex.ru vk.com ozon.ru google.com github.com youtube.com; do
  printf '%-22s ' "$host"
  curl -q -4sS --connect-timeout 5 --max-time 10 -o /dev/null \
    -w 'HTTP %{http_code}  DNS %{time_namelookup}  TCP %{time_connect}  total %{time_total}\n' \
    "https://$host/" || echo 'запрос не завершён'
done
