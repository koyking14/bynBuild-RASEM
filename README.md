# Unlimited Images

تطبيق Flutter لتوليد الصور باستخدام خدمة Pollinations.

## البناء التلقائي لملف APK

1. ارفع محتويات هذا المجلد إلى مستودع GitHub.
2. افتح تبويب **Actions** في المستودع.
3. شغّل **Build APK** أو ادفع commit جديداً.
4. بعد انتهاء البناء بنجاح، افتح نتيجة التشغيل (Workflow run).
5. نزّل ملف `app-release` من قسم **Artifacts**.

## البناء محلياً

يتطلب Flutter SDK متوافقاً مع Dart 3.3 أو أحدث:

```bash
flutter pub get
flutter create --platforms=android .
flutter build apk --release
```

ملف APK الناتج:
`build/app/outputs/flutter-apk/app-release.apk`

> يعتمد توليد الصور على اتصال الإنترنت وتوفر خدمة Pollinations. لا يضمن التطبيق أن الخدمة مجانية أو متاحة بلا حدود بشكل دائم.
