# Tiviate Remote

GPL-3.0 modifications to the public Tiviate project by Amit Kumar. Public releases include corresponding source and an APK for the distinct Android package `app.tiviate.remote`.

The TV D-pad Up returns to the current channel live. Down starts the current programme from the beginning where the playlist supports archive playback. These are individual fullscreen button actions. The creator's version notice is independent of the verified Remote APK offer.

The workflow checks stable upstream releases every six hours and also supports a manual run. Publication requires an unchanged Room schema, successful JVM and Android TV fixture tests, signing with the existing Remote certificate, and APK identity and Baseline Profile checks. A failed gate leaves the last published update in place. GitHub can disable public scheduled workflows after 60 days without repository activity. Check the Actions workflow state if official releases advance without a Remote release.

The release repository contains no viewer configuration, playlist, backup, or key file. CI uses public source and synthetic fixtures. A separate signing job has access to the protected `TIVIATE_KEYSTORE` Actions secret.
