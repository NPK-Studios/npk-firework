Wklej do `ox_inventory/data/items.lua`, przed ostatnim `}`.

```lua
['rakieta'] = {
    label = 'Rakieta',
    weight = 300,
    stack = true,
    close = true,
    description = 'Pojedyncza rakieta z kolorowym wybuchem.',
    client = { image = 'rakieta.png' },
},

['fontanna'] = {
    label = 'Fontanna',
    weight = 400,
    stack = true,
    close = true,
    description = 'Fontanna iskier na kilkanaście sekund.',
    client = { image = 'fontanna.png' },
},

['bateria_16'] = {
    label = 'Bateria 16 strzałów',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Mała bateria fajerwerków.',
    client = { image = 'bateria_16.png' },
},

['rakieta_xl'] = {
    label = 'Rakieta XL',
    weight = 800,
    stack = true,
    close = true,
    description = 'Nielegalna rakieta z podwójnym ładunkiem.',
    client = { image = 'rakieta_xl.png' },
},

['rakieta_2027'] = {
    label = 'Rakieta 2027',
    weight = 800,
    stack = true,
    close = true,
    description = 'Układa na niebie napis Szczęśliwego Nowego Roku 2027.',
    client = { image = 'rakieta_xl.png' },
},

['bateria_50'] = {
    label = 'Bateria 50 strzałów',
    weight = 6000,
    stack = true,
    close = true,
    description = 'Nielegalna bateria na cały pokaz.',
    client = { image = 'bateria_50.png' },
},
```

Wklej do `ox_inventory/data/weapons.lua`, do tabeli `Weapons`, przed jej zamykającym `}`.

```lua
['WEAPON_PETARDA'] = {
    label = 'Petarda',
    weight = 20,
    throwable = true,
    model = 'WEAPON_FLARE',
    description = 'Mała petarda. Odpala się sama przy rzucie.',
},

['WEAPON_KOBRA'] = {
    label = 'Kobra 6',
    weight = 80,
    throwable = true,
    model = 'WEAPON_FLARE',
    description = 'Nielegalna petarda hukowa. Odpala się sama przy rzucie.',
},
```
