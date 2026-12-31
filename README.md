<p align="center"><img src="docs/images/logo.svg" width="96" alt="شعار مصروفي"></p>

<h1 align="center">مصروفي</h1>

تطبيق أندرويد لتتبع المصروف، بالعربية والإنجليزية. يعمل كله بلا إنترنت، وبلا حساب، والبيانات تبقى على الهاتف.

- يوضح كم تقدر تصرف اليوم من ميزانية الشهر.
- محافظ وتحويلات بينها، وميزانيات وفئات، وإحصائيات.
- قفل ببصمة الهاتف أو رمزه.

<table align="center" dir="rtl">
  <tr><th>الرئيسية</th><th>إضافة حركة</th><th>الإحصائيات</th><th>المحافظ</th></tr>
  <tr>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/images/home-dark.svg">
      <img src="docs/images/home-light.svg" width="200" alt="الصفحة الرئيسية: تقدر تصرف اليوم 27,500 د.ع">
    </picture></td>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/images/add-dark.svg">
      <img src="docs/images/add-light.svg" width="200" alt="إضافة مصروف: المبلغ والفئة ثم الحفظ">
    </picture></td>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/images/stats-dark.svg">
      <img src="docs/images/stats-light.svg" width="200" alt="الإحصائيات: توزيع المصروف على الفئات">
    </picture></td>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/images/wallets-dark.svg">
      <img src="docs/images/wallets-light.svg" width="200" alt="المحافظ وأرصدتها">
    </picture></td>
  </tr>
</table>

الصور من [التصميم](docs/design/README.md)، والأسماء والمبالغ فيها أمثلة فقط.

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

يُوقَّع الملف بالمفتاح المحدد في `android/key.properties`، وهو خارج git. بدونه يُوقَّع بمفتاح debug، فلا يعمل كتحديث فوق النسخة المنشورة.

## الوثائق

- [وثيقة التصميم](docs/superpowers/specs/2026-12-25-msrofy-design.md)
- [محتوى الصفحات](docs/superpowers/specs/2026-12-25-msrofy-screens.md)
- [التصميم المرئي](docs/design/README.md)

الأيقونات من [Lucide](https://lucide.dev) برخصة ISC، والخط IBM Plex Sans Arabic برخصة OFL.
