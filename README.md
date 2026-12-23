# Prism Works

An offline idle game for iPhone (iOS 17+, portrait), written in Swift and SpriteKit.

**The islands around the works have gone dark. Make light and bring them back, one by one.**

A lamp shines into a glass prism. The prism sends the beam to one of three crystal chambers. Crystals grow in the light, ride a glass rail to the hub and become light, which pays for upgrades. Tap the prism to send the beam to the next route.

**Current stage: the complete game with test ads and a test purchase.** Real IDs, signing and the App Store page are still to do.

## Open and run it

You need a Mac with Xcode 16 or newer. Nothing has to be generated.

1. Open `PrismWorks.xcodeproj`. The first time, wait until Xcode has downloaded Google's ads package. This needs a connection.
2. For the simulator, choose an iPhone and press Run.
3. For a real iPhone, select the **PrismWorks** target and open **Signing & Capabilities**:
   - Choose your own **Team**.
   - Change the **Bundle Identifier** from `com.example.prismworks` to one you own.
4. Connect the iPhone, choose it at the top and press Run. The first time, iOS may ask you to turn on Developer Mode (**Settings > Privacy & Security**) and to trust your certificate (**Settings > General > VPN & Device Management**).
5. Press Command-U to run the tests.

Started from Xcode, purchases are fake and free, and ads are Google's test ads.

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
| `Sources/Services/` | Consent, ads and the Remove Ads purchase |
| `Resources/` | Translations, icon, launch color and privacy file |
| `Config/` | `Info.plist` with all ad and purchase IDs, and the fake store for Xcode |
| `Tests/` | Tests of the rules and of the purchase |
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

## Ads and Remove Ads

| Moment | What happens |
| --- | --- |
| After a break | The summary offers a video that doubles what the works earned. **Collect** takes the plain amount. |
| On the card of a lit island | A video doubles all light for 10 minutes. **Continue** goes on. |
| Any time from the first island on | The **×2 10 min** button above the upgrades starts the same video. |
| After **Continue** on an island card | A short ad, from the third island on and never within 4 minutes of another ad or video. This is the only ad the player does not choose. |

- **Remove ads** is a one-time purchase. It removes that short ad. The videos stay, because the player chooses them.
- The gear has Remove ads, Restore purchases and, where the law requires it, Privacy choices. The island card also offers the purchase when an ad would follow.
- A video that is closed too early gives nothing, and the player can still choose the plain way on.
- The 10 minutes run only while playing. They wait during a break and do not change what is earned while away.
- Without a connection there are no offers and no ads, and the game works as usual.
- The browser version shows pretend ads and a pretend purchase. Its gear can bring the ads back.
- `videoBoost`, `videoBoostSeconds`, `firstVideoIsland`, `firstAdIsland` and `secondsBetweenAds` in `GameConfig.swift` set all of this.

## Go live

The project ships with Google's public test ad IDs and a placeholder product ID. Nobody earns money until you swap them. All IDs are in **`Config/Info.plist`**. The ad income and App Store sales go to whoever owns the AdMob and App Store Connect accounts.

### 1. Bundle ID and signing

Choose your **Team** in **Signing & Capabilities** and replace `com.example.prismworks` with your own bundle ID. Register the same ID when you create the app in [App Store Connect](https://appstoreconnect.apple.com).

### 2. AdMob

1. In [AdMob](https://admob.google.com), add an iOS app and create two ad units: one **Interstitial** and one **Rewarded**.
2. Replace these values in `Config/Info.plist`:

| Key | Test value to replace | Looks like |
| --- | --- | --- |
| `GADApplicationIdentifier` | `ca-app-pub-3940256099942544~1458002511` | App ID, with a `~` |
| `PrismWorksMonetization > InterstitialAdUnitID` | `ca-app-pub-3940256099942544/4411468910` | Ad unit ID, with a `/` |
| `PrismWorksMonetization > RewardedAdUnitID` | `ca-app-pub-3940256099942544/1712485313` | Ad unit ID, with a `/` |

3. In AdMob under **Privacy & messaging**, publish a European regulations message. The game asks for consent where it is required. Until the message exists, players there may see no ads.
4. Never tap your own live ads. Register your iPhone as a [test device](https://developers.google.com/admob/ios/test-ads) first.

The app must always contain a valid `GADApplicationIdentifier`, or the ads SDK stops it at launch. To turn ads off, leave the two ad unit IDs empty.

### 3. Remove Ads

1. In App Store Connect, sign the **Paid Apps** agreement and add your bank and tax details.
2. Create one **Non-Consumable** in-app purchase and set its price. The placeholder price is $2.99.
3. Put its product ID in `Config/Info.plist` under `PrismWorksMonetization > RemoveAdsProductID`, in `Config/PrismWorks.storekit`, and in `Tests/RemoveAdsStoreTests.swift`.
4. Test with a **Sandbox** Apple Account on a real iPhone. For that, set **Product > Scheme > Edit Scheme > Run > Options > StoreKit Configuration** to **None**.

### 4. Before you submit

- Check that the name "Prism Works" is free on the App Store and as a trademark. It has not been checked. The name is in the target's **Display Name**.
- Fill in **App Privacy** in App Store Connect. AdMob collects data, so follow [Google's list](https://developers.google.com/admob/ios/privacy/data-disclosure).
- Add a privacy policy link. Apple requires one.
- Submit the in-app purchase together with the first version.

## Sound, vibration and motion

- Sound follows the ring/silent switch and leaves the player's own music running.
- Vibration can only be felt on a real iPhone.
- With Reduce Motion on, nothing floats or bobs.

## Languages

English, Turkish, German, Spanish, French, Brazilian Portuguese and Japanese. The game follows the device's language and falls back to English. A native speaker has not checked the translations.

## What was checked

On 23 December 2026, on GitHub's Macs:

- The app builds for the simulator, and the release version builds for iPhone without signing.
- On the newest Mac (macOS 26), all 16 tests pass. 13 check the rules, and one of them plays an hour of upgrades and gets the same amounts as the browser version. 3 buy, refund and restore Remove Ads in Xcode's fake store.
- On an older Mac (macOS 15), 15 of the 16 pass. There the fake store's message about the refund did not arrive within the test's time limit. If that ever happens to a player, the app notices the refund at the next start. On a slow Intel Mac, earlier runs of the purchase tests also ran out of time.
- In the iPhone simulator, the start card, islands, skies, time away card and island card look right in the languages shown (English, Turkish and German). Google's test video and short test ad opened. A test command opened them, not a finger on the buttons.

In the browser version, automatic clicks took every path: both videos, the short ad, Remove Ads, a lit island and the flight to the second sky.

Not checked yet:

- A real iPhone: touch, smoothness, vibration, sound by ear and ads.
- Real ad IDs, a real purchase, signing and an App Store upload.
- The pace with a real person. It was tuned with simulated players only, who finish the first sky in about 22 to 29 minutes without videos.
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
