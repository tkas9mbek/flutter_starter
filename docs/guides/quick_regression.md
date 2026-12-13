# Quick Regression

A manual smoke pass over the app, about ten minutes. Run it before a release or after a wide refactor.

Use a debug build in the mock environment, which is the default: `fvm flutter run`. About one mock call in
twenty fails on purpose, so retry once before you report a failure.

## Sign-in

| Case-ID | Do | Expect |
|---|---|---|
| AUTH-1 | Start the app on a clean install | The login screen opens |
| AUTH-2 | Enter a phone of 10 digits or more and any password, then tap `Log In` | The calendar tab opens |
| AUTH-3 | Log out, tap `Sign in with code`, type `0000` | The code is refused with an error under the boxes |
| AUTH-4 | Type any other 4 digits | You are signed in |
| AUTH-5 | On the profile tab, tap `Log Out` | The login screen opens |
| AUTH-6 | Sign in, close the app and start it again | The splash stays until the tabs appear; the login screen never shows |

## Tasks

| Case-ID | Do | Expect |
|---|---|---|
| TASK-1 | On the tasks tab, pull down to refresh | The spinner ends and the list stays |
| TASK-2 | Open search, type `Meeting`, submit | The matching task is listed |
| TASK-3 | Create a task for today | It shows in the task list and in the calendar |
| TASK-4 | Swipe a task in the list and confirm | It is gone from the list and the calendar |

## Notebook

| Case-ID | Do | Expect |
|---|---|---|
| NOTE-1 | On the notebook tab, scroll to the end, then pick a kind chip | More notes load while scrolling; the chip leaves only that kind |
| NOTE-2 | Search `broken page` and scroll to the end | The first page stays, with an error and `Retry` under it |
| NOTE-3 | Create a checklist with no items and save | The issue shows on the items field; adding an item clears it |
| NOTE-4 | Create a link with `https://unreachable.example.com` and leave the field | The preview fails and offers a retry |
| NOTE-5 | Create a memory, add a photo twice and a video twice | The second photo fails, the second video is rejected as too large |
| NOTE-6 | Save a note | It appears at the top of the feed |
| NOTE-7 | Open a task note, mark it done, then delete it and confirm | The status changes; the note leaves the feed |

## App-wide

| Case-ID | Do | Expect |
|---|---|---|
| APP-1 | On the profile tab, switch the theme to dark and the language to Russian | Every tab follows, also after a restart |
| APP-2 | On the login screen, tap an empty area 7 times quickly | The dev menu opens |
| APP-3 | In the dev menu, open `Request log` | The log opens; mock calls are not listed, they never reach Dio |
| APP-4 | On the profile tab, tap `Patterns`, then a `Why` button on any screen | The pattern list opens; the button opens a sheet for that screen |
| APP-5 | Tap the `mock` pill at the top, then tap it again | The log opens, then closes |
| APP-6 | Open the log from the pill and tap the settings action in its top bar | The dev menu opens |
