# beaty · بيتي

تطبيق Flutter بالعربي لجدولة شغل البيت وحفظ وصفاتك.

[افتحي beaty على GitHub Pages](https://wisamidris77.github.io/beaty/)

- افتحي التقويم لاختيار يوم. أضيفي لكل تاريخ مهامه وأوقاتها. تقدرين تنسخين مهام يوم سابق إلى يوم فاضي وتعدّلينها. تبدأ علامات الإنجاز من جديد بعد النسخ.
- في «وصفاتي»، اكتبي اسم الطبخة ومقاديرها وخطواتها. أضيفي صورك من الجهاز، وعدّلي ترتيب الخطوات إذا احتجتِ.
- افتحي الوصفة واختاريها لطبخة اليوم. علّمي على الخطوات المنجزة أثناء الطبخ. يتابع التطبيق الإنجاز لكل تاريخ.
- تُحفَظ خططك ووصفاتك وصورك محليًا. في الويب يرتبط الحفظ بالمتصفح وعنوان التطبيق.

## تشغيل المشروع

```powershell
flutter pub get
flutter run -d edge
```

لتجهيز نسخة الويب استخدمي `flutter build web --no-web-resources-cdn`. على الآيفون، افتحي رابط النسخة المستضافة في Safari ثم أضيفيها إلى الشاشة الرئيسية.

نسخة GitHub Pages تُبنى بالأمر `flutter build web --base-href /beaty/ --no-web-resources-cdn`، وتُنشر ملفات البناء من جذر الفرع `gh-pages` مع ملف `.nojekyll`.

لتجهيز ملف تثبيت أندرويد للتجربة المحلية، شغّلي `flutter build apk --release --target-platform android-arm64,android-x64`. ملف التثبيت الناتج يكون في `build/app/outputs/flutter-apk/app-release.apk`.

رسمة الغلاف `assets/images/home.webp` من ImageGen. خط Alexandria مرفق مع ترخيصه في `assets/fonts/OFL.txt`.
