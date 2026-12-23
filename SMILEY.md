# Testing Smiley's apps with the agent testers

This repo is a copy of [pierridotite/mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) (MIT) set up for Smiley's Android APKs. One repo tests any of his apps: a run takes a prebuilt APK from Google Drive, installs it on an emulator, lets one AI tester use it like a new person, and writes a bug report with screenshots. The reports are encrypted and only the private key on this machine opens them.

## One run, one app

```bash
smiley/run.sh <drive_file_id> <package_id> [persona] [extra -f flags]
```

Example (Smiley Gallery 2.14):

```bash
smiley/run.sh 1Hsb2yE_jjZSFKB-bVw9nwaXh7MQIFpVv com.smiley.gallery malik
```

That dispatches `agent-testers.yml` with:

| input | value |
|---|---|
| `android_personas` | one persona, default `malik` (Pixel 7, Android 14, dark). Others: `anna` small phone 1.3x text, `grace` Pixel 7 at 200% font, `lucia` Pixel Tablet, `layla` Arabic, `ravi` Hindi |
| `ios_personas` | `none` |
| `web_personas` | `none` |
| `app_dir` | `.` (nothing is built; the APK is downloaded here) |
| `app_id` | the app's Android package |
| `android_build` | `curl` of the Drive file into `app.apk` |
| `apk_path` | `app.apk` |
| `model` | `gemini:gemini-3.8-flash` (free tier, reads screenshots) |

Then collect the report:

```bash
bash scripts/collect.sh <run_id> /workspace/mat-keys/keys/mobile-agent-testers.pem
```

## Two rules that make a run work

1. **The Drive file must be shared "anyone with the link".** The runner downloads it with no Google account. A private file comes back as an HTML sign-in page and the run fails at the build step.
2. **Use the newest public APK link.** Each new build is a new Drive file id, so the id changes every version.

## Package ids

Read from the APK's own manifest (verified 2026-12-23), or from the build spec where noted:

| app | package |
|---|---|
| Smiley Gallery | `com.smiley.gallery` |
| Smilo | `com.smiley.voicecontrol` |
| SnapClean | `com.smiley.screenshotcleaner` |
| Smiley Music | `com.smiley.music` |
| Image to Text | `com.smiley.imagetotext` |
| Dialer | `com.smiley.dialer` (from the build spec; its Drive APK was not public when checked) |

Still to read from their APKs: Browser, Feather, One TWS, MindMap Explorer, Tamil Movie Timeline, Universal Downloader. Open the APK and look at `AndroidManifest.xml`, or ask the app for its package with `adb shell pm list packages`.

## Ready-to-run links (checked public 2026-12-23)

A Drive file id works only while the file stays shared "anyone with the link". These four downloaded anonymously today:

| app | version | drive file id |
|---|---|---|
| Smiley Gallery | 2.14 | `1Hsb2yE_jjZSFKB-bVw9nwaXh7MQIFpVv` |
| Smilo | 4.8 | `1lU6wd-oMsu3g4Z6F-NNqRCuP0viTz9rc` |
| SnapClean | 3.9 | `1iKnm7qwK9i3KBkVV2nRSBUvLToQ_nqgC` |
| Smiley Music | 1.12 | `11J3G8payPKd_FcgsuvzgkWeFTQ9BaSi_` |
| Image to Text | 1.3 | `1jv0_dhras0VQ286Fcu92CeYPMMd2c5DB` |

The other apps' newest builds came back as a Google sign-in page, so their files are not link-shared. Open the newest build in Drive, Share, "Anyone with the link", then use its id.

## The free model

`model=gemini:<name>` runs Gemini CLI with the key in the `GEMINI_API_KEY` secret. Google's free tier today covers `gemini-3.8-flash`, `gemini-3.6-flash`, `gemini-3.1-flash-lite` and `gemini-3-flash-preview` at no charge, input and output, and they read images. Limits are per Google project and per day, so a run is one phone and a handful of runs a day. If a run stops on a quota error, wait for the daily reset (midnight Pacific) or use another key.

## Where things live

- Private key (decrypts every report): `/workspace/mat-keys/keys/mobile-agent-testers.pem`. Never commit it.
- `results_public.pem` in this repo is its public half. The workflow refuses to run with the template's own key, so this file must stay Smiley's.
- Secrets: `ARTIFACT_PASSPHRASE`, `GEMINI_API_KEY`.
