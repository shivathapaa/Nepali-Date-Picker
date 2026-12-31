# nepali_date_picker_kmp example

A compact, single-file demo of the plugin: today's date through the conversion engine, the
embedded Material3 picker, and the dialog. The full multi-page showcase, covering every
picker variant, events, working days and theming, runs
[in your browser](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/). Its code is at
[`sample/flutterApp`](https://github.com/shivathapaa/Nepali-Date-Picker/tree/main/sample/flutterApp).

## Running

Android:

```sh
flutter run
```

While the wrapped library version is unpublished, publish it locally first from the repository
root (`./gradlew publishToMavenLocal`); the example already resolves `mavenLocal()`.

The web needs no preparation:

```sh
flutter run -d chrome
```

iOS additionally needs the Kotlin framework staged once:

```sh
../tool/stage_ios_framework.sh
flutter run
```

The integration tests run the golden conversion vectors against the real engine on a device or
simulator:

```sh
flutter test integration_test
```
