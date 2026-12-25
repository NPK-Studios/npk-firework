# 🎆 NPK Firework

Fireworks for **FiveM** servers by **NPK Studios**. Players set up rockets and batteries, light the fuse and watch the show together, while a glowing New Year's message lights up the sky.

📖 **Documentation:** [docs.npkstudios.pl](https://docs.npkstudios.pl/fivem/npk-firework)
💬 **Discord / Support:** [Join us](https://discord.gg/7kmYqtYHsn)

---

## ✨ Features

- 6 ground-placed fireworks: rockets, batteries and a fountain, all with custom models
- Throwable Firecracker and Kobra 6 that deal grenade-like damage (`ox_inventory` only)
- 2027 rocket that spells out "Szczęśliwego Nowego Roku 2027" (Polish for "Happy New Year 2027") in the sky, with text and colors you can change in the config
- Anyone standing on a rocket, battery or firecracker when it goes off is killed by the explosion
- Lighting with a lighter, complete with an animation and progress bar
- Show visible to all nearby players
- Support for 12 inventories through `npk-bridge`
- 20 languages

## 📋 Requirements

- OneSync
- [ox_lib](https://github.com/overextended/ox_lib)
- [npk-bridge](https://docs.npkstudios.pl/fivem/npk-bridge)
- An inventory and target supported by `npk-bridge`

## 📦 Installation

1. Download the latest release.
2. Place the `npk-firework` folder in your server's `resources/` directory.
3. Add the items to your inventory. Ready-made code for each supported inventory is in the [`install/`](install/INSTALL.md) folder.
4. Copy the images from `images/` to your inventory's image folder.
5. Add the following to your `server.cfg`, after your inventory and target:
   ```cfg
   ensure ox_lib
   ensure npk-bridge
   ensure npk-firework
   ```
6. Configure the script in `shared/config.lua` by following the [documentation](https://docs.npkstudios.pl/fivem/npk-firework/konfiguracja).
7. Restart your server.

## 🎇 How to use

1. Use a firework from your inventory while outdoors, and your character will place it in front of them.
2. With a lighter on you, target the firework and select **Light the fuse**.
3. Step back before the fuse burns out!

To use the Firecracker or Kobra 6, just equip it and throw it. No lighter needed.

## 📚 Documentation

Full configuration guide, requirements and examples in Polish, English and German:
👉 **https://docs.npkstudios.pl/fivem/npk-firework**

## 🆘 Support

Got a problem or a question? Join our Discord:
👉 **https://discord.gg/7kmYqtYHsn**

You can also report bugs in the [Issues](../../issues) tab.

---

Made with ❤️ by **NPK Studios**
