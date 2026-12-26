# Tiviate Remote

Tiviate Remote is an **unofficial modification** of Tiviate, primarily adapted for personal use. It is independent of the original author and has no affiliation with or endorsement from him. Support and future updates for other users are not guaranteed.

The original [Tiviate project](https://github.com/Amitk2108/tiviate) is by **Amit Kumar (Amitk2108)** and the Tiviate contributors. Tiviate Remote is distributed under [GPL-3.0](LICENSE), without warranty. Each [release](https://github.com/aloyzasjedzinskas-source/tiviate-remote/releases) includes an APK for `app.tiviate.remote` and the matching `source.tar.gz`. See [NOTICE](NOTICE) for dated modifications and pinned decoder source links.

The TV D-pad Up returns to the current channel live. Down starts the current programme from the beginning where the playlist supports archive playback. These are individual fullscreen button actions. The creator's version notice is independent of the verified Remote APK offer.

The workflow checks stable upstream releases every six hours and also supports a manual run. Publication requires an unchanged Room schema, successful JVM and Android TV fixture tests, signing with the existing Remote certificate, and APK identity and Baseline Profile checks. A failed gate leaves the last published update in place. GitHub can disable public scheduled workflows after 60 days without repository activity. Check the Actions workflow state if official releases advance without a Remote release.

The release repository contains no viewer configuration, playlist, backup, or key file. CI uses public source and synthetic fixtures. A separate signing job has access to the protected `TIVIATE_KEYSTORE` Actions secret.
