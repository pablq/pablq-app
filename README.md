## Pablq App

This app fetches schedule and scores data from the four most popular American professional sports leagues.

It is the app version of [my personal website](http://www.pablq.website/).

You can see the website source code [here](https://github.com/pablq/pablq-website).

I built this app in order to try out SwiftUI.

It includes an iPhone/iPad app, Home Screen and Lock Screen widgets, an Apple Watch
app and watch complications. Favorite teams sync between iPhone and Apple Watch
through iCloud.

Requires Xcode 26 (iOS 26 / watchOS 26).

### Project layout

| Folder | Built into |
|---|---|
| `Shared/` | every target: models, scores client, favorites, shared views, `teams.json` |
| `SharedWidget/` | both widget extensions: team picker intent, timeline, widget views |
| `LatestScores/` | iPhone/iPad app |
| `LatestScoresWidget/` | iPhone widget extension |
| `LatestScoresWatch/` | Apple Watch app |
| `LatestScoresWatchWidget/` | watch complications |
| `LatestScoresTests/` | unit tests (Swift Testing) |
| `Config/` | Info.plist additions and entitlements |

Folders are synchronized with the Xcode project: new files are picked up automatically.
`Shared/teams.json` is copied from the website's `public/data/teams.json`.

