# Prism Works

An offline idle game for iPhone (iOS 17+, portrait), written in Swift and SpriteKit.

**The islands around the works have gone dark. Make light and bring them back, one by one.**

A lamp shines into a glass prism. The prism sends the beam to one of three crystal chambers. Crystals grow in the light, ride a glass rail to the hub and become light, which pays for upgrades. Tap the prism to send the beam to the next route.

**Current stage: the complete game without ads or purchases.**

## Open and run it

You need a Mac with Xcode 16 or newer. Nothing has to be generated or downloaded.

1. Open `PrismWorks.xcodeproj`.
2. For the simulator, choose an iPhone and press Run.
3. For a real iPhone, select the **PrismWorks** target and open **Signing & Capabilities**:
   - Choose your own **Team**.
   - Change the **Bundle Identifier** from `com.example.prismworks` to one you own.
4. Connect the iPhone, choose it at the top and press Run. The first time, iOS may ask you to turn on Developer Mode (**Settings > Privacy & Security**) and to trust your certificate (**Settings > General > VPN & Device Management**).
5. Press Command-U to run the rule tests.

The browser version is `Web/index.html`. Open it in any browser. Click or tap, or use Space for the prism, 1, 2 and 3 for the upgrades and L to light an island.

## Files

| Path | What it holds |
| --- | --- |
| `PrismWorks.xcodeproj` | The Xcode project |
| `Sources/Config/GameConfig.swift` | Every number and formula of the economy |
| `Sources/Config/Theme.swift` | Colors, fonts and positions |
| `Sources/Core/` | The rules and saving, with no drawing code |
| `Sources/Rendering/` | Prism, beam, chambers, rails, hub, islands and effects |
| `Sources/UI/` | The numbers at the top, the goal bar, the upgrade panel, the cards and hints |
| `Sources/Audio/` | Computed sounds, with no audio files |
| `Sources/Localization/` | Every text the player sees, and short numbers |
| `Sources/App/` | App start, touches, vibration and the game loop |
| `Resources/` | Translations, icon, launch color and privacy file |
| `Config/Info.plist` | The launch screen setting |
| `Tests/` | Tests of the rules |
| `Web/index.html` | The same game for the browser |
| `.github/workflows/ios.yml` | Optional automatic build on GitHub's Macs |

`GameConfig.swift` and `CONFIG` in `Web/index.html` hold the same numbers. Change both, then update the expected numbers in `Tests/WorksTests.swift`.

## The goal: islands and skies

- Eight dark islands float around the works. The bar at the top shows how much light the next one needs. It counts all light earned under this sky, so buying upgrades never sets it back.
- When the bar is full, a tap on it or on the island lights the island. Every lit island gives 15% more light.
- When all eight shine, the player can fly to the next dark sky. Light and upgrades start over, the routes stay open, and all income is doubled for good. Each sky asks for 20 times more than the one before.

| Island | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Light needed under the first sky | 60 | 400 | 4K | 40K | 500K | 5M | 40M | 300M |
| Simulated player, in minutes | 0.6 | 2 | 4 | 5 | 7 | 10 | 15 | 22 |

## Why move the beam

- **×2:** a route that rested for 30 seconds shows a golden ×2. Send the beam there and it works twice as fast for 12 seconds. Passing over a route on the way to another does not use its ×2 up.
- **The best route changes:** the number under each chamber shows what it earns with the beam on it. The best one is gold.

## Routes

| Route | Opens at | Harvest | Income at equal boosts | Gets ×1.5 at every |
| --- | --- | --- | --- | --- |
| **Flow** | start | every 2 s | 100% | 10 levels of Output Speed |
| **Growth** | 250 light earned in total | every 10 s | 115% | 10 levels of Crystal Value |
| **Pulse** | 4,000 light earned in total | discharges every 40 s | 140% | 4 levels of Chamber Capacity |

The times are for Output Speed at level 1. The route with the best income changes as upgrades reach those levels.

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

## Sound, vibration and motion

- Sound follows the ring/silent switch and leaves the player's own music running.
- Vibration can only be felt on a real iPhone.
- With Reduce Motion on, nothing floats or bobs.

## Languages

English, Turkish, German, Spanish, French, Brazilian Portuguese and Japanese. The game follows the device's language and falls back to English. A native speaker has not checked the translations.

## What was checked

On 23 December 2026, on one of GitHub's Macs (macOS 15 on Intel, Xcode 26):

- The app builds for the simulator, and the release version builds for iPhone without signing.
- All 10 rule tests pass. One of them plays an hour of upgrades and gets the same amounts as the browser version.
- The app starts and runs in the iPhone simulator. Screenshots of the islands, the second and third sky, the time away card, Turkish and German look right.

In the browser version, automatic clicks bought upgrades, lit an island, got the double pay of a rested route and travelled to the second sky.

Not checked yet:

- A real iPhone: touch, smoothness, vibration and how the sounds feel.
- Signing and the App Store. Your bundle ID and team go in first.
- The pace with a real person. It was tuned with simulated players only, who finish the first sky in about 22 to 29 minutes.
- The translations, by native speakers.

## Playtest checklist

- [ ] The first upgrade comes within about 10 seconds, and Growth opens within about 2 minutes.
- [ ] You can say after a minute what the goal of the game is.
- [ ] You notice without help that the prism can be tapped, and why.
- [ ] You can tell at a glance which route has the beam.
- [ ] Growth, harvest and delivery are easy to follow.
- [ ] You find a reason to move the beam again after the first 10 minutes.
- [ ] After a break, the summary shows a believable amount.
- [ ] On an iPhone: taps feel exact, motion is smooth, and nothing hides under the Dynamic Island or the home bar.
