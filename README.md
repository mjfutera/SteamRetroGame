# Stick It To Ya!

Imprezowa gra na Steam (PC i Steam Deck) dla 1–4 graczy: zbiór mini gierek, w których
dzieciaki z podwórka coraz bardziej się złoszczą, aż w końcu robią sobie głupie psikusy.
Styl graficzny: kreskówki *rubber hose* z lat 30., z oryginalnymi postaciami.

> Poprzednia testowa gra w Godocie (labirynt) została usunięta z tej gałęzi.
> Jest dostępna w historii gita (commit `95df543`).

## Co jest w repozytorium

| Folder | Zawartość |
|---|---|
| `prototype/boisko/` | Grywalny prototyp w HTML/JS (canvas): siatkówka i koszykówka, punkty, paski stresu, zaczepki (liść, patyk, pięść, kopniak) z memami komiksowymi. Otwórz `index.html` przez lokalny serwer. |
| `prototype/menu/` | Menu gry: wybór gry, tryb (1v1 / 1vAI), ustawienia, obsługa pada. Lista gier w `games.json` – nową grę dodaje się jednym wpisem i ikoną w `icons/`. |
| `assets/zrodla/` | Oryginalne arkusze grafik z generatora (tła, części postaci, miny, memy, ikony). |
| `tools/` | Skrypty Pythona do cięcia arkuszy na części i usuwania tła oraz testy Playwright. |

Uruchomienie prototypu:

```bash
cd prototype/boisko && python3 -m http.server 8000
# potem http://localhost:8000
```

## Postacie

| Postać | Sylwetka | Kolor gracza | Pliki |
|---|---|---|---|
| Rudy | niski, krępy, rude loki | zielony | `rudy_*` |
| Kuba | wysoki, chudy, czapka z daszkiem | różowo-morski | `kuba_*` |
| Tadek | okrągły, czapka z wiatraczkiem | pomarańczowy | `tadek_*` |
| Zośka | najmniejsza, czarne kucyki | niebieski | `zoska_*` |

Każda postać ma części do animacji (`head`, `torso`, `glove`, `shoe`) oraz miny
(`punch`, `groin`, `daze`, `shock`). Kończyny są rysowane w kodzie jako gumowe krzywe
z IK (kolana do przodu, łokcie do tyłu, bez przeprostów).

Memy zaczepek: na razie tylko Rudy ↔ Kuba (`comic_*` = liść, `poke_*` = patyk,
`punch_*` = pięść, `kick_*` = kopniak). Docelowo każdy z każdym: 12 par × 4 zaczepki.

## Mini gierki

Gotowe w prototypie: koszykówka, siatkówka.
Planowane: pływanie, mini wyścigówka, wspinaczka po boxach, boks, zabawa w chowanego,
szachy, warcaby (i kolejne – menu jest elastyczne).

### Szachy na 4 graczy

- Plansza krzyżowa 14×14 bez narożników 3×3 (160 pól), każdy gracz na swoim boku.
- Kolejność ruchów zgodnie z zegarem: Rudy, Kuba, Tadek, Zośka.
- Tryby: każdy na każdego (punkty za bicia, +20 za mata) oraz 2 na 2 (drużyny po przekątnej).
- Zmatowany gracz odpada, jego bierki szarzeją i zostają jako przeszkody.
- Promocja pionka na 8. linii od siebie (środek planszy).
- Mniej graczy: 2 osoby grają na klasycznej 8×8, przy 3 osobach jeden bok gra AI.
- Wersja imprezowa: utrata bierek podnosi stres, pełny pasek kończy się zaczepką.
- Na Steam Decku plansza z góry, nieruchoma, kursor w kolorze gracza, zegar ruchu.

## Decyzje projektowe

- **Silnik docelowy:** Godot 4 (GDScript), eksport na Windows i Linux / Steam Deck.
  Prototypy w HTML służą do szybkiego testowania pomysłów.
- **Platforma:** najpierw Steam. Android później.
- **Monetyzacja:** jednorazowa opłata (ok. 5–10 €), bez reklam. Później płatne paczki
  z nowymi mini gierkami (DLC) i kosmetyki bez skrzynek z losowaniem.
- **Multiplayer:** lokalnie 1–4 graczy na jednym ekranie oraz Steam Remote Play Together.
  Prawdziwy online później (GodotSteam, `SteamMultiplayerPeer`).
- **Steamworks:** osiągnięcia, statystyki i rankingi przez GodotSteam; Steam Playtest
  i gałęzie beta do testów; raporty awarii przez Sentry dla Godota.
- **Sklep i rankingi** schowane za jednym skryptem `Store.gd`
  (`submit_score()`, `grant_item()`, `buy()`), żeby łatwo dodać inne platformy.
