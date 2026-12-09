# SleepWell

A sleep tracker that turns every good night into a new object on your personal night sky.

**Author:** shoqqan — iOS Development, KBTU, final project (Swift + UIKit, Storyboards)

<p>
  <img src="Screenshots/12-tracker-demo.png" width="200">
  <img src="Screenshots/14-sky-week.png" width="200">
  <img src="Screenshots/16-night-detail.png" width="200">
  <img src="Screenshots/17-shop.png" width="200">
</p>

## What it does

- **Tracker.** A 24-hour dial shows tonight's planned sleep. Tap *Go to sleep* at night and *Wake up* in the morning.
- **Rewards.** Reach your goal and wake up on time to get a *Bright* night: 500 coins and +1 to your streak. Shorter nights are *Dim* and earn fewer coins. Nights under 3 hours don't count, and the app warns you before you end one.
- **Night sky.** Each tracked night becomes the sky object that was active that night. Browse them by week or month and open any night for details.
- **Sky shop.** Spend coins on new sky objects and choose which one grows tonight.
- **Profile.** Streaks, total sleep hours, coins, and a daily bedtime reminder.

## API

The app talks to its own backend, [`sleep-well-backend`](https://github.com/shoqqan/sleep-well-backend): NestJS + Fastify, PostgreSQL + Prisma, JWT auth.

- Docs (Swagger/OpenAPI): `http://localhost:3000/docs` when running locally, or `<your server>/docs` after deploying.
- JSON uses snake_case. Every error has the same shape, `{ "status": 400, "message": "..." }`, and the app shows the `message` to the user.

| Endpoint | Used on |
|---|---|
| `POST /auth/register`, `POST /auth/login` | Sign up, Log in |
| `GET /me`, `PATCH /me` | Splash, Onboarding, Tracker, Schedule, Profile |
| `GET /sleep/current`, `POST /sleep/start`, `POST /sleep/:id/finish` | Tracker, Reward |
| `GET /sky?range=week\|month`, `GET /sky/nights/:id` | Sky, Night detail |
| `GET /shop/items`, `POST /shop/items/:id/purchase`, `POST /shop/items/:id/activate` | Sky shop |
| `GET /community/stats` | Tracker banner |

### Running locally

```bash
# backend
cd ../sleep-well-backend
docker compose up -d && pnpm install && pnpm db:seed:demo && pnpm start:dev

# app
open SleepWell.xcodeproj   # run the SleepWell scheme on any iPhone simulator
```

Demo account with 30 nights of history: `demo@sleepwell.app` / `sleepwell123`.

The server address is in `SleepWell/Config/Config.xcconfig` (`API_BASE_URL`). The app has no API keys: the only secret is the user's JWT, which is kept in the Keychain.

## Screenshots

| | | | |
|---|---|---|---|
| ![](Screenshots/01-welcome.png) Welcome | ![](Screenshots/02-register.png) Sign up | ![](Screenshots/11-login.png) Log in | ![](Screenshots/03-onboarding-birth-year.png) Onboarding 1/3 |
| ![](Screenshots/04-onboarding-sleep-goal.png) Onboarding 2/3 | ![](Screenshots/05-onboarding-schedule.png) Onboarding 3/3 | ![](Screenshots/06-tracker-awake.png) Tracker | ![](Screenshots/08-tracker-sleeping.png) Tracker, sleeping |
| ![](Screenshots/09-too-early-alert.png) Too early alert | ![](Screenshots/10-reward.png) Reward (modal) | ![](Screenshots/13-schedule-modal.png) Schedule (modal) | ![](Screenshots/14-sky-week.png) Sky, week |
| ![](Screenshots/15-sky-month.png) Sky, month | ![](Screenshots/16-night-detail.png) Night detail (push) | ![](Screenshots/17-shop.png) Sky shop (push) | ![](Screenshots/18-profile.png) Profile |
| ![](Screenshots/19-terms.png) Terms (modal) | ![](Screenshots/07-sky-empty.png) **Empty** state | ![](Screenshots/20-loading.png) **Loading** state | ![](Screenshots/21-error.png) **Error** state |

All screenshots are taken by the UI test `SleepWellUITests` on an iPhone 17e simulator.

## How it is built

- **Swift + UIKit only.** All layout is in Storyboards (one per feature, connected through Storyboard References), with no constraints created in code. It was checked on the iPhone SE (3rd gen) and iPhone 18 Pro Max with no Auto Layout warnings.
- **Networking** lives in `Networking/`. `Endpoint` (an enum) builds a `URLRequest`. `URLSessionAPIClient` sends it with `URLSession`, decodes `Codable` models with explicit `CodingKeys`, maps failures to `APIError` and calls completions on the main queue. Screens talk to small `struct` services (`SkyService`, `ShopService`, …) through the `APIClient` protocol, which a mock replaces in unit tests.
- **Screen states.** `ViewState<Content>` (`loading / loaded / empty / error`) is rendered by one reusable `StateView` (xib) with a *Try again* button. Sky, Shop, Tracker, Profile and Splash all use it.
- **Passing data**
  - forward: Sky → Night detail (push), Tracker → Reward (modal), Tracker → Schedule (modal), onboarding steps;
  - back with a **delegate**: `SleepScheduleViewControllerDelegate` returns the new schedule to the Tracker; `ShopItemCellDelegate` reports a tap on a cell's button;
  - back with a **closure**: `ShopViewController.onCatalogChanged` makes the Sky reload after a purchase or activation; `RewardViewController.onClose`.
- **Custom views.** `SleepDialView` (a 24-hour dial drawn with `CAShapeLayer`), `GradientBackgroundView`, `PrimaryButton`, `CardView`, `FormTextField`, and the custom cells `SkyNightCell` and `ShopItemCell`.
- **UIKit components:** UILabel, UIButton, UIImageView, UITextField, UISwitch, UISegmentedControl, UIActivityIndicatorView, UIDatePicker, UIPickerView, UICollectionView, UITableView, UIScrollView, UITabBarController, UINavigationController, sheets, UIAlertController.
- **Notifications.** `ReminderScheduler` uses `UNUserNotificationCenter` for a daily reminder 30 minutes before bedtime.

## Swift packages

| Package | Why |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) 8 | Downloads and caches the sky-object images from the backend. In `prepareForReuse` the cells cancel the download, so a reused cell never shows another night's picture. |

`Package.resolved` is committed (`SleepWell.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/`).

## Tests

```bash
xcodebuild test -project SleepWell.xcodeproj -scheme SleepWell \
  -destination 'platform=iOS Simulator,name=iPhone 17e'
```

- `SleepWellTests`: 12 unit tests. They decode real backend JSON (snake_case keys, ISO-8601 dates, enums), test the services with `MockAPIClient`, build `URLRequest`s, and check schedules that cross midnight.
- `SleepWellUITests`: 3 UI tests. They walk sign-up → onboarding → tracking a night → reward, the demo account flow through every tab, and the loading and error states. The backend must be running locally.

## Project setup

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen), and the generated `SleepWell.xcodeproj` is committed, so the repository opens in Xcode as is. After adding files, run `xcodegen generate`.
