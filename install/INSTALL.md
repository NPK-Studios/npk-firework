# npk-firework — Instalacja

## 1. Zasoby

Te zasoby muszą startować przed `npk-firework`:

```cfg
ensure ox_lib
ensure twoj-ekwipunek
ensure npk-bridge
ensure npk-firework
```

Wymagany jest OneSync.

## 2. Obsługiwane ekwipunki

Działa z każdym ekwipunkiem obsługiwanym przez npk-bridge. Ekwipunek wykrywa bridge sam przy `Config.Inventory = 'auto'` w `npk-bridge/config.lua`.

| Ekwipunek (`Config.Inventory`) | Itemy |
|---|---|
| `ox_inventory` | [`ox_inventory.md`](ox_inventory.md) |
| `qb-inventory` | [`qb-inventory.md`](qb-inventory.md) |
| `ps-inventory` | [`ps-inventory.md`](ps-inventory.md) |
| `jpr-inventory` | [`jpr-inventory.md`](jpr-inventory.md) |
| `qs-inventory` | [`qs-inventory.md`](qs-inventory.md) |
| `tgiann-inventory` | [`tgiann-inventory.md`](tgiann-inventory.md) |
| `codem-inventory` | [`codem-inventory.md`](codem-inventory.md) |
| `origen_inventory` | [`origen_inventory.md`](origen_inventory.md) |
| `core_inventory` | [`core_inventory.md`](core_inventory.md) |
| `ak47_inventory` | [`ak47_inventory.md`](ak47_inventory.md) |
| `jaksam_inventory` | [`jaksam_inventory.md`](jaksam_inventory.md) |
| `S-inventory` | [`S-inventory.md`](S-inventory.md) |

> **Petarda i Kobra 6 tylko z ox_inventory**
>
> To bronie rzucane (`WEAPON_PETARDA`, `WEAPON_KOBRA`), oparte na racy `WEAPON_FLARE`. Skrypt wykrywa rzut przez ox_inventory, więc z innym ekwipunkiem działa tylko sześć fajerwerków stawianych na ziemi.

## 3. Itemy

1. Otwórz plik swojego ekwipunku z tabeli wyżej, np. [`ox_inventory.md`](ox_inventory.md).
2. Wklej itemy tam, gdzie wskazuje plik (**przed ostatnim zamykającym `}`**), albo wykonaj podany SQL.
3. Skopiuj ikonki z `npk-firework/install/images/` do folderu z grafikami ekwipunku (w ox_inventory: `ox_inventory/web/images/`).
4. Zrestartuj ekwipunek, potem `npk-firework`.

| Ikonka | Item | Nazwa | Do czego |
|---|---|---|---|
| <img src="images/rakieta.png" width="48" alt="rakieta"> | `rakieta` | Rakieta | postaw i podpal, jeden wybuch na niebie |
| <img src="images/fontanna.png" width="48" alt="fontanna"> | `fontanna` | Fontanna | postaw i podpal, iskry przez ok. 20 s |
| <img src="images/bateria_16.png" width="48" alt="bateria_16"> | `bateria_16` | Bateria 16 strzałów | postaw i podpal, 16 strzałów |
| <img src="images/rakieta_xl.png" width="48" alt="rakieta_xl"> | `rakieta_xl` | Rakieta XL | nielegalna, 4 wybuchy |
| <img src="images/rakieta_xl.png" width="48" alt="rakieta_2027"> | `rakieta_2027` | Rakieta 2027 | układa na niebie napis „Szczęśliwego Nowego Roku 2027” |
| <img src="images/bateria_50.png" width="48" alt="bateria_50"> | `bateria_50` | Bateria 50 strzałów | nielegalna, 50 strzałów z finałem 2027 |
| <img src="images/WEAPON_PETARDA.png" width="48" alt="WEAPON_PETARDA"> | `WEAPON_PETARDA` | Petarda | broń rzucana, wybucha po 2,5 s i rani jak granat (tylko ox_inventory) |
| <img src="images/WEAPON_KOBRA.png" width="48" alt="WEAPON_KOBRA"> | `WEAPON_KOBRA` | Kobra 6 | nielegalna broń rzucana, wybucha po 3 s, przewraca i rani jak granat (tylko ox_inventory) |

`rakieta_2027` używa modelu i grafiki Rakiety XL (`rakieta_xl.png`), nie potrzebuje osobnych plików.

Do podpalenia potrzebna jest zapalniczka `lighter`, nie zużywa się. Jeśli już ją masz, nie dodawaj drugi raz. Inną nazwę ustawisz w `Config.Lighter.item`.

Itemy rejestruje jako używalne npk-bridge, przez framework (ESX, QBCore albo Qbox). Nie dopisujesz ich nigdzie indziej.

## 4. Język

`Config.Language` w `shared/config.lua`, 20 języków: `ar`, `bg`, `cs`, `de`, `en`, `es`, `fr`, `hu`, `it`, `ja`, `ko`, `nl`, `pl`, `pt`, `ro`, `ru`, `sv`, `tr`, `uk`, `zh`. Pliki są w `locales/`.

## 5. Jak odpalić

**Rakiety, baterie i fontanna:**

1. Wyjdź na zewnątrz i wysiądź z pojazdu.
2. Użyj fajerwerku z ekwipunku, postać postawi go przed sobą.
3. Mając zapalniczkę, wyceluj w niego targetem i wybierz **Podpal lont**. **Zabierz** chowa go z powrotem do ekwipunku.
4. Odsuń się. Nieodpalony fajerwerk znika po 15 minutach (`Config.PlacedTimeout`).

**Petarda i Kobra 6:** weź do ręki i rzuć. Zapalniczka nie jest potrzebna.

## 6. Obrażenia

| Sytuacja | Co się dzieje |
|---|---|
| Petarda lub Kobra wybucha w pobliżu | obrażenia jak od granatu: gracze, NPC i pojazdy, także rzucający |
| Ktoś stoi na petardzie | gracz od razu ginie (BW) |
| Ktoś stoi na rakiecie przy starcie | rakieta wybucha na ziemi zamiast lecieć, gracz ginie (BW) |
| Ktoś stoi na baterii | jeden strzał wybucha na nim (BW), pozostałe lecą w niebo |
| Ktoś stoi tuż obok rakiety, baterii lub fontanny | lekkie obrażenia i podpalenie |

Natychmiastowe BW pomija graczy w pojazdach i z godmode. Wybuchy na niebie nie zadają obrażeń.

Ustawienia każdego fajerwerku w `shared/config.lua`:

| Pole | Znaczenie |
|---|---|
| `killRadius` | odległość w metrach, przy której liczy się „stanie na”. Usuń linię, żeby wyłączyć |
| `explosion.damage` | siła wybuchu petardy i Kobry, `1.0` to pełny granat |
| `directExplosion.damage` | siła wybuchu rakiety lub baterii, na której ktoś stoi |
| `hurt` | zasięg, obrażenia i czas podpalenia tuż obok |

## 7. Napis na niebie

Napis ustawisz w `shared/config.lua`, w `rakieta_2027`, w polu `text`:

```lua
text = {
    lines = { 'Szczęśliwego', 'Nowego Roku', '2027' },
    colors = {
        { '#d8fbff', '#35c8ff', '#2f5bff' },
        { '#ffe0f4', '#ff4fb4', '#a032ff' },
        { '#fff8d0', '#ffc62e', '#ff5a1f' },
    },
    width = 110.0,
    minDistance = 90.0,
    duration = 12000,
},
```

| Pole | Znaczenie |
|---|---|
| `lines` | linijki napisu, ostatnia jest największa, a za długie same się zmniejszają |
| `colors` | trzy kolory na linijkę: góra liter, środek, dół z poświatą. Tylko format `#rrggbb` |
| `width` | szerokość napisu w metrach |
| `minDistance` | najmniejsza odległość napisu od gracza w metrach |
| `duration` | czas napisu w milisekundach |

Wysokość napisu to `height` tej rakiety. Napis widzą gracze do `Config.SyncRange` metrów od niej (domyślnie 350). To samo pole `text` możesz dodać do każdej innej rakiety.

Czcionka Lobster jest w `web/public/fonts/`, na licencji SIL Open Font License (`web/public/fonts/OFL.txt`).
