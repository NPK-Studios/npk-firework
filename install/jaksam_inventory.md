Dodaj itemy w panelu jaksam_inventory albo wykonaj w bazie:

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
