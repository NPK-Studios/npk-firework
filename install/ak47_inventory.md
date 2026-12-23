QBCore: wklej do `qb-core/shared/items.lua`, przed ostatnim `}`.

```lua
['rakieta'] = {
    ['name'] = 'rakieta',
    ['label'] = 'Rakieta',
    ['weight'] = 300,
    ['type'] = 'item',
    ['image'] = 'rakieta.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Pojedyncza rakieta z kolorowym wybuchem.'
},

['fontanna'] = {
    ['name'] = 'fontanna',
    ['label'] = 'Fontanna',
    ['weight'] = 400,
    ['type'] = 'item',
    ['image'] = 'fontanna.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Fontanna iskier na kilkanaście sekund.'
},

['bateria_16'] = {
    ['name'] = 'bateria_16',
    ['label'] = 'Bateria 16 strzałów',
    ['weight'] = 1500,
    ['type'] = 'item',
    ['image'] = 'bateria_16.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Mała bateria fajerwerków.'
},

['rakieta_xl'] = {
    ['name'] = 'rakieta_xl',
    ['label'] = 'Rakieta XL',
    ['weight'] = 800,
    ['type'] = 'item',
    ['image'] = 'rakieta_xl.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Nielegalna rakieta z podwójnym ładunkiem.'
},

['rakieta_2027'] = {
    ['name'] = 'rakieta_2027',
    ['label'] = 'Rakieta 2027',
    ['weight'] = 800,
    ['type'] = 'item',
    ['image'] = 'rakieta_xl.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Układa na niebie napis Szczęśliwego Nowego Roku 2027.'
},

['bateria_50'] = {
    ['name'] = 'bateria_50',
    ['label'] = 'Bateria 50 strzałów',
    ['weight'] = 6000,
    ['type'] = 'item',
    ['image'] = 'bateria_50.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Nielegalna bateria na cały pokaz.'
},
```

ESX: wykonaj w bazie:

```sql
INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
    ('rakieta', 'Rakieta', 1, 0, 1),
    ('fontanna', 'Fontanna', 1, 0, 1),
    ('bateria_16', 'Bateria 16 strzałów', 1, 0, 1),
    ('rakieta_xl', 'Rakieta XL', 1, 0, 1),
    ('rakieta_2027', 'Rakieta 2027', 1, 0, 1),
    ('bateria_50', 'Bateria 50 strzałów', 1, 0, 1);
```

Petarda (`WEAPON_PETARDA`) i Kobra 6 (`WEAPON_KOBRA`) działają tylko z ox_inventory, w tym ekwipunku ich nie dodajesz.
