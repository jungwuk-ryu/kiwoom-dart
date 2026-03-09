# Production Checklist

- [ ] `dart analyze` passes
- [ ] `dart test` passes
- [ ] `dart run tool/verify_official_metadata.dart` passes
- [ ] All order safety checks enabled for production
- [ ] API keys are provided via secure secret manager
- [ ] `mock` environment replaced with `prod`
- [ ] Retry/rate-limit settings reviewed against operation policy
- [ ] Realtime subscriptions validated in a mock or production-safe environment
- [ ] Realtime group numbers and unsubscribe paths reviewed for application lifecycle
- [ ] Changelog updated
