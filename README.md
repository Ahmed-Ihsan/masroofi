# مصروفي

تطبيق أندرويد لتتبع المصروف، بالعربية والإنجليزية. يعمل كله بلا إنترنت، وبلا حساب، والبيانات تبقى على الهاتف.

- يوضح كم تقدر تصرف اليوم من ميزانية الشهر.
- محافظ وتحويلات بينها، وميزانيات وفئات، وإحصائيات.
- قفل ببصمة الهاتف أو رمزه.

## التشغيل

يحتاج Flutter 3.50 أو أحدث، وAndroid SDK 36.

```bash
flutter run
```

## الاختبارات

```bash
flutter analyze
```

```bash
flutter test
```

المسار الكامل على محاكي، من أول تشغيل حتى الإحصائيات. **لا تشغّله على هاتف فيه بياناتك:** أداة Flutter تحذف التطبيق وبياناته بعد الاختبار.

```bash
flutter test integration_test -d emulator-5580
```

## ملف APK

```bash
flutter build apk --release
```

```bash
tool/verify_apk.sh build/app/outputs/flutter-apk/app-release.apk
```

يتأكد السكربت من غياب صلاحية الإنترنت، ومن معرّف التطبيق وإصدار أندرويد المستهدف، ومن دعم صفحات الذاكرة 16KB.

الملف موقّع بمفتاح debug الخاص بهذا الجهاز، فالتحديث فوق نسخة مثبتة يعمل فقط إذا بُني من الجهاز نفسه.

## الوثائق

- [وثيقة التصميم](docs/superpowers/specs/2026-12-25-msrofy-design.md)
- [محتوى الصفحات](docs/superpowers/specs/2026-12-25-msrofy-screens.md)
- [التصميم المرئي](docs/design/README.md)

الأيقونات من [Lucide](https://lucide.dev) برخصة ISC، والخط IBM Plex Sans Arabic برخصة OFL.
