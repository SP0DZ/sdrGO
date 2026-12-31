# sdrGO

**Zdalne radio SDR w przeglądarce: QO-100 z ADALM-Pluto albo nasłuch z RTL-SDR. Jeden program w Go, bez GNU Radio, serwera WWW, PHP i npm.**
_A remote SDR radio in your browser: QO-100 with an ADALM-Pluto, or listening with an RTL-SDR. A single Go program, no GNU Radio, web server, PHP or npm._

> **Wersja w rozwoju** - zobacz, [czego jeszcze brakuje](#do-zrobienia--to-do). / **Work in progress** - see [what is still missing](#do-zrobienia--to-do).

![sdrGO](docs/radio.png)

## Co to jest / What it is

**PL:**

- **Widmo i wodospad na żywo**, pasek całego pasma, strojenie i powiększanie kółkiem myszy.
- **USB, LSB, CW, AM, FM** wąski i szeroki, blokada szumów w każdej emisji, CTCSS, odszumianie, korekcja barwy głosu.
- **Samo wstraja się w stację** i może iść za tym, kto właśnie mówi.
- **Wielu słuchaczy naraz:** każdy gość stroi się osobno, stacją steruje operator.
- **Nadawanie przez QO-100** z Pluto: mikrofon z przeglądarki, CW z klawiatury, split, simpleks i dupleks. Program pilnuje, żeby sygnał nie był mocniejszy od beacona, i sam poprawia skalę według niego.
- **FT8 i FT4 na stronie**, bez WSJT-X: własny dekoder, wodospad, mapa i lista stacji ze znaczkami „nowy kraj”, „nowy lokator” i „nowa stacja”.
- **Automat FT8 i FT4** dla operatora: woła CQ, odpowiada i zapisuje łączności do dziennika.
- **Napis na wodospadzie**, dla zabawy.
- **Dziennik łączności:** ADIF, mapy lokatorów, wysyłka do QRZ.com i LoTW, pobieranie potwierdzeń.
- **Pomoc** na stronie, do wydrukowania. Działa też na telefonie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:**

- **Live spectrum and waterfall**, a strip of the whole band, tuning and zooming with the mouse wheel.
- **USB, LSB, CW, AM, FM** narrow and wide, squelch in every mode, CTCSS, noise reduction, voice tone correction.
- **Tunes itself to a station** and can follow whoever is talking.
- **Many listeners at once:** every guest tunes separately, the operator controls the station.
- **Transmitting through QO-100** with a Pluto: microphone from the browser, CW from the keyboard, split, simplex and duplex. The program keeps your signal from being stronger than the beacon and corrects the scale by it.
- **FT8 and FT4 in the page**, no WSJT-X needed: its own decoder, waterfall, map and station list with "new country", "new locator" and "new station" tags.
- **Automatic FT8 and FT4** for the operator: calls CQ, answers and logs the contacts.
- **Text on the waterfall**, just for fun.
- **Logbook:** ADIF, locator maps, upload to QRZ.com and LoTW, downloading confirmations.
- **Help** built in and printable. Works on a phone too. Four languages: Polish, English, German, Swedish.

![FT8](docs/digital.png)

| Dziennik / Logbook | Pomoc / Help |
|---|---|
| ![Dziennik](docs/log.png) | ![Pomoc](docs/help.png) |

<img src="docs/phone.png" width="260" alt="Telefon / Phone">

_Zrzuty pochodzą z trybu demo, stacje i łączności są zmyślone. / Screenshots come from the demo mode, the stations and contacts are made up._

**[Wiki](https://github.com/SP0DZ/sdrGO/wiki)**: instalacja, ekrany, poradnik i konfiguracja w czterech językach. / installation, screens, guide and configuration in four languages.

## Do zrobienia / To do

**PL:** To wczesna wersja, a nie skończony program. Podstawy działają, a na liście do zrobienia są:

- [ ] **FT8 i FT4:** własny tekst do 13 znaków.
- [ ] **Inne emisje cyfrowe** przez zewnętrzne programy, np. WSJT-X: dźwięk i sterowanie.
- [ ] **Praca przez przemienniki FM:** odstęp i ton CTCSS przy nadawaniu. Dziś w FM można tylko słuchać.
- [ ] **Inne satelity i pasma:** nadawanie i wpisy satelitarne w dzienniku są na razie tylko dla QO-100.
- [ ] **Dodatki dla CW.**

**EN:** This is an early version, not a finished program. The basics work; still to do:

- [ ] **FT8 and FT4:** free text of up to 13 characters.
- [ ] **Other digital modes** through external programs such as WSJT-X: audio and control.
- [ ] **FM repeaters:** offset and CTCSS tone when transmitting. For now FM is receive only.
- [ ] **Other satellites and bands:** transmitting and satellite log entries are for QO-100 only for now.
- [ ] **Extras for CW.**

## Wymagania / Requirements

- Linux (arm64, armv7, amd64), `systemd`, `curl`. Raspberry Pi Zero i 1 (ARMv6) są za słabe. / Raspberry Pi Zero and 1 (ARMv6) are too slow.
- RTL-SDR albo ADALM-Pluto przez USB; do QO-100 także konwerter LNB. / RTL-SDR or ADALM-Pluto over USB; for QO-100 also an LNB.
- Piny GPIO (wzmacniacz, wentylator) są opcjonalne. Sprawdzone na Raspberry Pi 4 z jądrem 6.1; pozostałe płytki opisuje [tabela zgodności](https://github.com/SP0DZ/sdrGO/wiki/Konfiguracja#zgodność-pinów-gpio). / GPIO pins (amplifier, fan) are optional. Tested on a Raspberry Pi 4 with kernel 6.1; for other boards see the [compatibility table](https://github.com/SP0DZ/sdrGO/wiki/Configuration-EN#gpio-pin-compatibility).
- Do nadawania: licencja krótkofalarska. / For transmitting: an amateur radio licence.

## Instalacja / Install

```sh
curl -fsSLO https://github.com/SP0DZ/sdrGO/releases/latest/download/install.sh
less install.sh          # przejrzyj zanim uruchomisz / review before running
sudo sh install.sh
```

Inny port / a different port: `sudo SDRGO_PORT=8080 sh install.sh`

**PL:** Instalator pyta o odbiornik, rozpoznaje procesor, sprawdza sumy SHA-256 i nie nadpisuje istniejącego `config.toml`. Na końcu wypisuje adres strony i wylosowane hasło operatora. Nadajnik jest po instalacji wyłączony.

**EN:** The installer asks about the receiver, detects the CPU, verifies the SHA-256 sums and never overwrites an existing `config.toml`. At the end it prints the page address and a random operator password. The transmitter is off after installation.

**PL:** Widmo widzi każdy, kto otworzy stronę (`/public`); dźwięk dla gości trzeba osobno włączyć. Sterowanie i nadawanie wymagają hasła i domyślnie działają tylko z sieci lokalnej (oraz przez Tailscale). Aby się zalogować, dopisz do adresu `/login`. Mikrofon działa tylko przez `https` (domyślnie port 8443, własny certyfikat).

**EN:** Anyone who opens the page (`/public`) can see the spectrum; sound for guests has to be switched on separately. Control and transmitting need a password and by default work only from the local network (and over Tailscale). To sign in, add `/login` to the address. The microphone works only over `https` (port 8443 by default, self-signed certificate).

## Klawisze / Keys

`R` fonia / voice · `D` cyfrowe / digital · `L` dziennik / logbook · `U` ustawienia / settings · `H` pomoc / help · `O` credits · `spacja` / `space` odsłuch / listen · `T` wstrój / tune in · `G` ciągłe strojenie / follow · `S` split · `Q` łączność / contact

## Aktualizacja i odinstalowanie / Update and uninstall

Pobierz `install.sh` jeszcze raz, jak wyżej. / Download `install.sh` again, as above.

```sh
sudo sh install.sh            # aktualizuje, zachowuje ustawienia i dziennik / updates, keeps settings and logbook
sudo sh install.sh uninstall  # usuwa program; pyta o ustawienia i dziennik / removes the program; asks about settings and logbook
```

## Demo

- **Windows:** pobierz `sdrgo-windows-amd64.exe` z [wydań](https://github.com/SP0DZ/sdrGO/releases/latest) i uruchom w terminalu / download it from the releases and run in a terminal: `.\sdrgo-windows-amd64.exe -demo`
- **Linux:** `./sdrgo-linux-amd64 -demo`

Otwórz / open `http://localhost:8080`, hasło / password: `demodemo`. Dane są zmyślone / the data is made up.

## Podziękowania / Credits

Pomysł i pierwowzór: **RemoteSDR**, André **F1ATB**. sdrGO jest napisany od nowa. / Idea and original: **RemoteSDR** by André **F1ATB**. sdrGO is written from scratch.

## Licencja / License

Program darmowy do użytku na własnej stacji; bez rozpowszechniania i przeróbek. Zobacz [LICENSE](LICENSE).
Free to use on your own station; no redistribution or modification. See [LICENSE](LICENSE).

---

Autor / author: SP0DZ, **[FM Poland](https://fm-poland.pl)**
