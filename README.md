# SkyCast Weather

## Configure a weather API key

Put your key in `.env`:

```text
WEATHER_API_KEY=your_api_key_here
```

- OpenWeatherMap is preselected; no other environment settings are needed. `.env` is ignored by Git.
- Run/build normally with `flutter run` or `flutter build apk --release`.
- Mobile app keys are still extractable from a built APK. Restrict the key in your API provider dashboard; use a backend proxy for secrets that must remain private.

You can copy `.env.example` if needed; it contains the same single key setting.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
