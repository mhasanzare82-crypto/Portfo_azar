# دفترچه آدرس پروژه Portfo_jadid

این سند مرجع ساختار پروژه است و باید با هر ایجاد فایل، شاخه، قابلیت، تغییر مسیر یا ادغام به‌روزرسانی شود.

## قواعد ثبت
- هر قابلیت اصلی یک صفحه/فایل Dart مستقل و یک شاخه توسعه مستقل دارد.
- فایل‌های مشترک (پایگاه داده، مدل‌های عمومی، سرویس‌های زیرساختی و مسیریابی) در بخش مشترک باقی می‌مانند و در هر ماژول تکرار نمی‌شوند.
- هیچ شاخه‌ای بدون بررسی اختلاف‌ها و تأیید وضعیت آزمون‌ها در `main` ادغام نمی‌شود.
- وضعیت «ایجادشده» به معنی پیاده‌سازی یا تأیید عملکرد نیست.
- دفترچه داخل برنامه باید از همین ساختار و سوابق تغذیه شود؛ این سند مرجع ثبت نسخه‌ای در Git است.

## وضعیت مخزن در زمان شروع ثبت
- مخزن: `mhasanzare82-crypto/Portfo_jadid`
- شاخه پیش‌فرض: `main`
- محتوای مشاهده‌شده در `main`: فقط `README.md`
- شاخه مبنای کد برنامه برای ادامه این مرحله: `feature/trade-management-complete`
- دلیل انتخاب شاخه مبنا: شامل ساختار Flutter، پایگاه داده، حساب و معاملات است؛ شروع از `main` فعلی باعث از دست رفتن کدهای برنامه در شاخه کاری می‌شد.

## شاخه‌ها
| نام شاخه | وضعیت ثبت‌شده | توضیح |
|---|---|---|
| `main` | موجود | در زمان بررسی فقط README.md مشاهده شد |
| `feature/account-management` | موجود | نسخه اولیه مدیریت حساب |
| `feature/account-management-account-summary` | موجود | هم‌سرآیند با feature/account-management در زمان بررسی |
| `feature/account-management-asset-management` | موجود | هم‌سرآیند با feature/account-management در زمان بررسی |
| `feature/account-management-capital-management` | موجود | پیاده‌سازی اولیه محاسبه سرمایه |
| `feature/account-management-integrated` | موجود | مدیریت سرمایه و تارگت به‌صورت یکپارچه |
| `feature/account-management-profit-loss` | موجود | محاسبه سود و زیان |
| `feature/account-management-profit-targets` | موجود | تارگت‌های سود |
| `feature/trade-management-complete` | موجود | مبنای کد فعلی برنامه و شامل ماژول معاملات |
| `Feature/lbank-perpetual-price` | موجود | قیمت قراردادهای دائمی LBank و تنظیمات مرتبط |
| `feature/lbank-linear-perpetual-prices` | موجود | شاخه قیمت LBank |
| `feature/per-field-decimal-settings` | موجود | تنظیمات اعشار فیلدها |
| `feature/capital-management-module` | موجود | شاخه مرحله اولیه مدیریت سرمایه؛ مبنای شاخه مستقل بعدی |
| `feature/capital-management-standalone` | موجود | شاخه مستقل برای فایل صفحه مدیریت سرمایه؛ از feature/capital-management-module منشعب شده است |
| `feature/project-address-book` | ایجاد شد | شاخه اختصاصی دفترچه آدرس پروژه؛ از feature/capital-management-standalone منشعب شده است |

## قابلیت‌های برنامه
| قابلیت | فایل صفحه مستقل | شاخه اختصاصی جدید | وضعیت |
|---|---|---|---|
| مدیریت سرمایه | `lib/features/account_management/screens/capital_management_module_page.dart` | `feature/capital-management-standalone` | فایل مستقل صفحه ایجاد شد؛ هنوز به مسیریابی برنامه متصل و تست نشده است |
| مدیریت حساب | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| مدیریت تارگت | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| مدیریت معاملات | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| نمای کلی معاملات | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| معاملات باز | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| معامله جدید | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| تاریخچه معاملات | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |
| تارگت‌های معاملاتی | نیازمند تعیین/تثبیت فایل نهایی | در انتظار | شروع نشده |

## مسیرهای موجود مرتبط با مدیریت سرمایه در شاخه مبنا
- `lib/features/account_management/screens/capital_management_page.dart` — صفحه مدیریت سرمایه
- `lib/features/account_management/repositories/capital_management_repository.dart` — خواندن معاملات و محاسبه خلاصه سرمایه
- `lib/features/account_management/calculators/capital_pnl_calculator.dart` — محاسبات سود و زیان
- `lib/database/app_database.dart` — زیرساخت مشترک SQLite؛ نباید در ماژول کپی شود
- `lib/features/trade_management/services/live_prices_service.dart` — سرویس مشترک قیمت زنده؛ باید از منطق تکراری جلوگیری شود
- `lib/features/trade_management/models/trade.dart` — مدل مشترک معامله

## سوابق تغییرات
| تاریخ (UTC) | شاخه | تغییر | وضعیت |
|---|---|---|---|
| 2026-12-11 | `feature/capital-management-module` | ایجاد شاخه از `feature/trade-management-complete` | انجام شد |
| 2026-12-11 | `feature/capital-management-module` | ایجاد این دفترچه آدرس نسخه‌ای | انجام شد |
| 2026-12-11 | `feature/capital-management-standalone` | ایجاد فایل `lib/features/account_management/screens/capital_management_module_page.dart` با صفحه مستقل مدیریت سرمایه | انجام شد؛ اتصال و آزمون باقی است |
| 2026-12-11 | `feature/project-address-book` | ایجاد شاخه اختصاصی دفترچه آدرس و ثبت مسیر و وضعیت آن در `docs/PROJECT_ADDRESS_BOOK.md` | انجام شد؛ توسعه صفحه دفترچه داخل اپلیکیشن جداگانه باقی است |

## مواردی که پیش از تکمیل مدیریت سرمایه باید بررسی شوند
- سازگاری کلیدهای خلاصه سرمایه بین Repository و صفحه.
- استفاده از منبع واحد برای قیمت زنده و جلوگیری از پیاده‌سازی تکراری درخواست LBank.
- رفتار محاسبه سرمایه در نبود قیمت تازه و نمایش شفاف قیمت‌های قدیمی/ناموجود.
- تطابق محاسبات سود تحقق‌یافته و شناور با محاسبه‌گر اصلی معاملات.
- افزودن/تکمیل آزمون‌های واحد و اجرای Flutter analyze و flutter test.
- اتصال صفحه به مسیر/ناوبری برنامه بدون حذف امکانات موجود.

## دفترچه داخل برنامه
صفحه مستقل دفترچه آدرس در برنامه باید قابلیت جست‌وجو و مشاهده قابلیت‌ها، شاخه‌ها، فایل‌ها، وضعیت توسعه و سوابق ادغام را داشته باشد. ثبت‌ها باید در SQLite ذخیره شوند و همراه با تغییرات ساختاری به‌روزرسانی شوند.
