# 🎆 NPK Firework

Fajerwerki na serwery **FiveM** od **NPK Studios**. Gracze stawiają rakiety i baterie, podpalają lont i razem oglądają pokaz, a na niebie pojawia się świecący napis noworoczny.

📖 **Dokumentacja:** [docs.npkstudios.pl](https://docs.npkstudios.pl/fivem/npk-firework)
💬 **Discord / Support:** [Dołącz do nas](https://discord.gg/7kmYqtYHsn)

---

## ✨ Funkcje

- 6 fajerwerków stawianych na ziemi: rakiety, baterie i fontanna, z własnymi modelami
- Petarda i Kobra 6 do rzucania, z obrażeniami jak od granatu (tylko `ox_inventory`)
- Rakieta 2027, która układa na niebie napis „Szczęśliwego Nowego Roku 2027”, z własnym tekstem i kolorami w configu
- Kto stanie na odpalanej rakiecie, baterii albo petardzie, ginie od wybuchu
- Podpalanie zapalniczką, z animacją i paskiem postępu
- Pokaz widoczny dla wszystkich graczy w pobliżu
- Obsługa 12 ekwipunków przez `npk-bridge`
- 20 języków

## 📋 Wymagania

- OneSync
- [ox_lib](https://github.com/overextended/ox_lib)
- [npk-bridge](https://docs.npkstudios.pl/fivem/npk-bridge)
- Ekwipunek i target obsługiwane przez `npk-bridge`

## 📦 Instalacja

1. Pobierz najnowszą wersję.
2. Wrzuć folder `npk-firework` do katalogu `resources/` na serwerze.
3. Dodaj przedmioty do ekwipunku. Gotowy kod dla każdego z nich jest w folderze [`install/`](install/INSTALL.md).
4. Skopiuj grafiki z `images/` do folderu grafik ekwipunku.
5. Dodaj do `server.cfg`, po ekwipunku i targecie:
   ```cfg
   ensure ox_lib
   ensure npk-bridge
   ensure npk-firework
   ```
6. Skonfiguruj skrypt w pliku `shared/config.lua` według [dokumentacji](https://docs.npkstudios.pl/fivem/npk-firework/konfiguracja).
7. Zrestartuj serwer.

## 🎇 Jak odpalić

1. Użyj fajerwerku z ekwipunku na zewnątrz, a postać postawi go przed sobą.
2. Mając zapalniczkę, wyceluj w niego targetem i wybierz **Podpal lont**.
3. Odsuń się, zanim lont się dopali!

Petardę i Kobrę weź do ręki i rzuć, zapalniczka nie jest potrzebna.

## 📚 Dokumentacja

Pełna instrukcja konfiguracji, wymagania i przykłady, po polsku, angielsku i niemiecku:
👉 **https://docs.npkstudios.pl/fivem/npk-firework**

## 🆘 Wsparcie

Masz problem lub pytanie? Wbij na nasz Discord:
👉 **https://discord.gg/7kmYqtYHsn**

Błędy możesz też zgłaszać w zakładce [Issues](../../issues).

---

Made with ❤️ by **NPK Studios**
