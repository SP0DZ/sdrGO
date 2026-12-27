#!/bin/sh
# Instalator sdrGO (https://github.com/SP0DZ/sdrGO).
#   sudo sh install.sh            # instalacja albo aktualizacja
#   sudo sh install.sh uninstall  # odinstalowanie
# Zmienne: SDRGO_RADIO (rtl albo pluto; bez niej instalator pyta), SDRGO_PORT (domyslnie 80),
# SDRGO_VERSION (domyslnie latest), SDRGO_URL (inny adres plikow wydania).
set -eu

REPO="SP0DZ/sdrGO"
BIN="/usr/local/bin/sdrgo"
CFGDIR="/etc/sdrgo"
UNITS="/etc/systemd/system"
BLACK="/etc/modprobe.d/sdrgo-rtl.conf"
PORT="${SDRGO_PORT:-80}"
VER="${SDRGO_VERSION:-latest}"
RADIO="${SDRGO_RADIO:-}"
CMD="${1:-install}"

say() { printf '%s\n' "$*"; }
die() { printf 'BLAD: %s\n' "$*" >&2; exit 1; }
ask() { # tak/nie, domyslnie nie; bez terminala zwraca nie
  [ -t 0 ] || return 1
  printf '%s [t/N] ' "$1"; read -r a || return 1
  case "$a" in [tTyY]*) return 0 ;; *) return 1 ;; esac
}

[ "$(id -u)" = 0 ] || die "uruchom jako root: sudo sh install.sh"
case "$PORT" in ''|*[!0-9]*) die "SDRGO_PORT musi byc liczba" ;; esac
case "$RADIO" in ''|rtl|pluto) ;; *) die "SDRGO_RADIO to rtl albo pluto" ;; esac

if [ "$CMD" = uninstall ]; then
  systemctl disable --now sdrgo rtl-tcp 2>/dev/null || true
  rm -f "$BIN" "$UNITS/sdrgo.service" "$UNITS/rtl-tcp.service" "$BLACK"
  systemctl daemon-reload 2>/dev/null || true
  say "Usunieto program i uslugi. Pakiet rtl-sdr zostaje."
  if ask "Usunac takze ustawienia i DZIENNIK LACZNOSCI ($CFGDIR, /var/lib/sdrgo)?"; then
    rm -rf "$CFGDIR" /var/lib/sdrgo; userdel sdrgo 2>/dev/null || true; say "Usunieto."
  else say "Zostawiono $CFGDIR i /var/lib/sdrgo."; fi
  exit 0
fi
[ "$CMD" = install ] || die "nieznane polecenie: $CMD (install albo uninstall)"

for c in curl sha256sum systemctl awk sed; do command -v "$c" >/dev/null || die "potrzebny jest $c"; done

if [ -n "${SDRGO_URL:-}" ]; then U="$SDRGO_URL"
elif [ "$VER" = latest ]; then U="https://github.com/$REPO/releases/latest/download"
else U="https://github.com/$REPO/releases/download/$VER"; fi
fetch() { curl -fsSL "$U/$1" -o "$tmp/$1" || die "nie udalo sie pobrac: $U/$1"; }

case "$(uname -m)" in
  aarch64|arm64) A=linux-arm64 ;;
  armv7l) A=linux-armv7 ;;
  x86_64|amd64) A=linux-amd64 ;;
  armv6l) die "ten procesor (ARMv6, np. Raspberry Pi Zero i 1) jest za slaby dla sdrGO" ;;
  *) die "nieznany procesor: $(uname -m)" ;;
esac
# 64-bitowe jadro z 32-bitowym systemem, czeste na malince
[ "$A" != linux-arm64 ] || [ "$(getconf LONG_BIT 2>/dev/null || echo 64)" = 64 ] || A=linux-armv7

FRESH=0; [ -e "$CFGDIR/config.toml" ] || FRESH=1
if [ "$FRESH" = 0 ]; then
  if grep -Eq '^[[:space:]]*type[[:space:]]*=[[:space:]]*"pluto"' "$CFGDIR/config.toml"; then RADIO=pluto; else RADIO=rtl; fi
elif [ -z "$RADIO" ]; then
  [ -t 0 ] || die "podaj odbiornik: SDRGO_RADIO=rtl albo SDRGO_RADIO=pluto"
  if ask "Odbiornik to ADALM-Pluto? (nie = RTL-SDR)"; then RADIO=pluto; else RADIO=rtl; fi
fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
say "Pobieram wersje $VER dla $A ..."
fetch SHA256SUMS
for f in "sdrgo-$A" sdrgo.service rtl-tcp.service config.example.toml config.qo100.toml; do
  fetch "$f"
  want="$(awk -v f="$f" '$2=="*"f||$2==f{print $1}' "$tmp/SHA256SUMS")"
  [ -n "$want" ] || die "brak sumy dla $f w SHA256SUMS"
  [ "$(sha256sum "$tmp/$f" | awk '{print $1}')" = "$want" ] || die "suma SHA-256 dla $f sie nie zgadza - pobranie odrzucone"
done

if [ "$FRESH" = 0 ]; then say "Aktualizacja, ustawienia z $CFGDIR/config.toml zostaja."
elif command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ":$PORT "; then
  say "Uwaga: cos juz nasluchuje na porcie $PORT."
  ask "Instalowac mimo to na porcie $PORT?" || die "przerwano. Wybierz inny port: sudo SDRGO_PORT=8080 sh install.sh"
fi

if [ "$RADIO" = rtl ] && ! command -v rtl_tcp >/dev/null; then
  command -v apt-get >/dev/null || die "zainstaluj najpierw rtl_tcp (pakiet rtl-sdr)"
  say "Instaluje pakiet rtl-sdr ..."
  apt-get install -y -q rtl-sdr >/dev/null || die "nie udalo sie zainstalowac rtl-sdr. Sprobuj: apt-get update"
fi

# Wlasny uzytkownik bez logowania. Moze zapisac tylko config.toml (ekran Ustawienia) i swoje dane.
grep -q '^sdrgo:' /etc/passwd || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin sdrgo
install -d "$CFGDIR"
PASS=""
if [ "$FRESH" = 1 ]; then
  if [ "$RADIO" = pluto ]; then src=config.qo100.toml; else src=config.example.toml; fi
  # Haslo operatora losujemy i pokazujemy na koncu.
  PASS="$(tr -dc 'a-hjkmnp-z2-9' < /dev/urandom | head -c 12)"
  (umask 077; sed -e "s/^listen = \":80\"/listen = \":$PORT\"/" -e "/^\[control\]/,/^\[/s/^password = \"\"/password = \"$PASS\"/" "$tmp/$src" > "$CFGDIR/config.toml")
  grep -q "^password = \"$PASS\"" "$CFGDIR/config.toml" || die "nie udalo sie wpisac hasla do config.toml"
  chown sdrgo:sdrgo "$CFGDIR/config.toml"; chmod 640 "$CFGDIR/config.toml"
fi
chown root:sdrgo "$CFGDIR"; chmod 770 "$CFGDIR"

install -m 755 "$tmp/sdrgo-$A" "$BIN.new"; mv "$BIN.new" "$BIN"
install -m 644 "$tmp/sdrgo.service" "$UNITS/sdrgo.service"
if [ "$RADIO" = rtl ]; then
  [ -e "$UNITS/rtl-tcp.service" ] || install -m 644 "$tmp/rtl-tcp.service" "$UNITS/rtl-tcp.service"
  # Bez tego jadro bierze odbiornik jako tuner telewizji.
  printf 'blacklist dvb_usb_rtl28xxu\n' > "$BLACK"
  modprobe -r dvb_usb_rtl28xxu 2>/dev/null || true
fi
systemctl daemon-reload
if [ "$RADIO" = rtl ]; then systemctl enable -q rtl-tcp; systemctl is-active --quiet rtl-tcp || systemctl start rtl-tcp || true; fi
systemctl enable -q sdrgo
systemctl restart sdrgo
sleep 3
systemctl is-active --quiet sdrgo || die "usluga nie wstala. Sprawdz: journalctl -u sdrgo"
if [ "$RADIO" = rtl ] && ! systemctl is-active --quiet rtl-tcp; then
  say "Uwaga: rtl_tcp nie dziala. Podlacz RTL-SDR i sprawdz, czy nie uzywa go inny program (np. readsb): journalctl -u rtl-tcp"
fi

ip="$(hostname -I 2>/dev/null | tr ' ' '\n' | awk '/^[0-9.]+$/ { if ($0 !~ /^(100|192\.168\.2)\./) { print; exit } }')"; [ -n "$ip" ] || ip="ADRES-STACJI" # adres domowy, a nie Tailscale ani USB do Pluto
port="$(sed -n 's/^listen = ".*:\([0-9]*\)".*/\1/p' "$CFGDIR/config.toml")"
host="http://$ip"; [ "${port:-80}" = 80 ] || host="$host:$port"
say "Gotowe, wersja $("$BIN" -version). sdrGO dziala na: $host"
if [ -n "$PASS" ]; then say "Logowanie: $host/login, haslo: $PASS (zmienisz je w Ustawieniach)"; fi
if [ "$FRESH" = 1 ] && [ "$RADIO" = pluto ]; then say "Nadajnik jest wylaczony. Wlaczysz go w Ustawieniach, gdy odbior bedzie dzialal i skala zgodzi sie z beaconem."; fi
