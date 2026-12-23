# Prism Works

An offline idle game for iPhone (iOS 17+, portrait), written in Swift and SpriteKit.

A lamp shines into a glass prism. The prism sends the beam to one of three crystal chambers. Crystals grow in the light, ride a glass rail to the hub and become light, which pays for upgrades. **Tap the prism to send the beam to the next route.**

**Current stage: Gate A, the playable core.** There are no sounds, haptics, ads, purchases or missions.

## Open and run it

You need a Mac with Xcode 16 or newer. Nothing has to be generated or downloaded.

1. Open `PrismWorks.xcodeproj`.
2. For the simulator, choose an iPhone and press Run.
3. For a real iPhone, select the **PrismWorks** target and open **Signing & Capabilities**:
   - Choose your own **Team**.
   - Change the **Bundle Identifier** from `com.example.prismworks` to one you own.
4. Connect the iPhone, choose it at the top and press Run. The first time, iOS may ask you to turn on Developer Mode (**Settings > Privacy & Security**) and to trust your certificate (**Settings > General > VPN & Device Management**).
5. Press Command-U to run the rule tests.

The browser version is `Web/index.html`. Open it in any browser. Click or tap, or use Space for the prism and 1, 2 and 3 for the upgrades.

## Files

| Path | What it holds |
| --- | --- |
| `PrismWorks.xcodeproj` | The Xcode project |
| `Sources/Config/GameConfig.swift` | Every number and formula of the economy |
| `Sources/Config/Theme.swift` | Colors, fonts and positions |
| `Sources/Core/` | The rules and saving, with no drawing code |
| `Sources/Rendering/` | Prism, beam, chambers, rails, hub and effects |
| `Sources/UI/` | The numbers at the top, the upgrade panel and the summary after a break |
| `Sources/Localization/` | Every text the player sees, and short numbers |
| `Sources/App/` | App start, touches and the game loop |
| `Resources/` | Translations, icon, launch color and privacy file |
| `Config/Info.plist` | The launch screen setting |
| `Tests/` | Tests of the rules |
| `Web/index.html` | The same game for the browser |
| `.github/workflows/ios.yml` | Optional automatic build on GitHub's Macs |

`GameConfig.swift` and `CONFIG` in `Web/index.html` hold the same numbers. Change both, then update the expected numbers in `Tests/WorksTests.swift`.

## Routes

| Route | Opens at | Harvest | Income at equal boosts | Gets ×1.5 at every |
| --- | --- | --- | --- | --- |
| **Flow** | start | every 2 s | 100% | 10 levels of Output Speed |
| **Growth** | 250 light earned in total | every 10 s | 115% | 10 levels of Crystal Value |
| **Pulse** | 4,000 light earned in total | discharges every 40 s | 140% | 4 levels of Chamber Capacity |

The times are for Output Speed at level 1. The route with the best income changes as upgrades reach those levels, so moving the beam keeps paying off.

Routes without the beam keep working at 20% of their speed. A switch never loses progress.

## Upgrades

| Upgrade | Effect per level | First price | Price growth |
| --- | --- | --- | --- |
| **Output Speed** | +10% of the starting speed | 10 | ×1.24 |
| **Crystal Value** | ×1.08 | 25 | ×1.25 |
| **Chamber Capacity** | +1 crystal per harvest, starting at 3 | 80 | ×1.75 |

Hold a card to keep buying. Every upgrade ends at level 200.

## Time away and saving

- The game is saved on the device every 5 seconds, after every purchase or switch, and when it leaves the screen.
- Time away counts at 50% for every unlocked route, up to 8 hours. Pulse discharges by the same rule as in play.
- A route whose goal is reached while away opens on return and does not work retroactively.
- `lastActiveAt` only moves forward. Turning the clock back earns nothing, and nothing more is earned for time away until the clock passes the old time.
- Turning the clock forward does count as time away, up to the 8 hours. Preventing that needs a server.

## Languages

English, Turkish, German, Spanish, French, Brazilian Portuguese and Japanese. The game follows the device's language and falls back to English. A native speaker has not checked the translations.

## What was checked

On 23 December 2026, without a Mac:

- **Browser version, run in Chrome:** prism taps, purchases, holding a card, the summary after a break, saving and reloading.
- **Its rules, tested:** many small steps equal one large step, Pulse discharges as often away as in play, the 8 hour limit, a clock turned back, a damaged save, and the highest levels.
- **Balance, simulated:** a player who always buys the best value gets the first upgrade at 8 seconds, Growth at about 2 minutes and Pulse at about 5 minutes. No person has tested it yet.
- **Swift files, read by a syntax checker:** no syntax errors. The checker does not compile, so type errors are still possible.
- **Project:** the project file is readable and all its files exist. `GameConfig.swift` holds the same numbers as the browser version, and every text exists in all 7 languages.

**Not checked:** the Swift code has never been compiled, and its tests have never run. The look, touch, speed, saving and time away on a simulator or an iPhone are also untested.

## Playtest checklist

- [ ] The first upgrade comes within about 10 seconds, and Growth opens within about 2 minutes.
- [ ] You notice without help that the prism can be tapped.
- [ ] You can tell at a glance which route has the beam.
- [ ] Growth, harvest and delivery are easy to follow.
- [ ] You find a reason to move the beam again after the first 10 minutes.
- [ ] After a break, the summary shows a believable amount.
- [ ] On an iPhone: taps feel exact, motion is smooth, and nothing hides under the Dynamic Island or the home bar.
