# Release Validation

Latest local validation for the current `0.2.0` branch:

- `dart run tool/preflight.dart` -> passed
- `dart test --coverage=coverage` -> passed
- `dart test test/kiwoom/realtime_client_test.dart` -> passed
- `dart run example/main.dart` without credentials -> exits safely with the expected environment-variable message

Realtime validation scope in this repository is based on a local mock WebSocket server test harness. Live Kiwoom production validation still requires real credentials and a production-safe environment review.
