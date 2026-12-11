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
| `feature/project-address-book` | موجود | شاخه اختصاصی دفترچه آدرس پروژه؛ مبنای زنجیره شاخه‌های مستقل بعدی |
| `feature/account-management-standalone` | ایجاد شد | شاخه مستقل مدیریت حساب؛ بر پایه `feature/project-address-book` |
| `feature/target-management-standalone` | ایجاد شد | شاخه مستقل مدیریت تارگت حساب (روزانه/هفتگی/ماهانه)؛ زنجیره توسعه پس از مدیریت حساب |
| `feature/trade-management-standalone` | ایجاد شد | صفحه مستقل مدیریت معاملات با منطق مشترک و قابلیت انتخاب تب اولیه |
| `feature/trade-overview-standalone` | ایجاد شد | ورودی مستقل صفحه نمای کلی معاملات؛ استفاده از منطق مشترک مدیریت معاملات |
| `feature/open-trades-standalone` | ایجاد شد | ورودی مستقل صفحه معاملات باز؛ استفاده از منطق مشترک مدیریت معاملات |
| `feature/new-trade-standalone` | ایجاد شد | ورودی مستقل ثبت معامله جدید؛ فرم اصلی در ماژول مشترک معاملات نگهداری می‌شود |
| `feature/trade-history-standalone` | ایجاد شد | ورودی مستقل تاریخچه معاملات؛ استفاده از منطق مشترک مدیریت معاملات |
| `feature/trade-profit-targets-standalone` | موجود | صفحه مستقل مدیریت قیمت تارگت سود معاملات باز |
| `bugfix/disable-live-pnl-history-samples` | ایجاد شد | جلوگیری از ثبت تغییرات قیمت زنده در تاریخچه سود و زیان؛ فقط ثبت شروع و نتیجه نهایی معامله |

## قابلیت‌های برنامه
| قابلیت | فایل صفحه مستقل | شاخه اختصاصی جدید | وضعیت |
|---|---|---|---|
| مدیریت حساب | `lib/features/account_management/screens/account_management_module_page.dart` | `feature/account-management-standalone` | کد صفحه موجود کپی و نام کلاس مستقل شد؛ اتصال ناوبری/آزمون باقی است |
| مدیریت تارگت حساب | `lib/features/account_management/screens/target_management_page.dart` | `feature/target-management-standalone` | کد تارگت روزانه/هفتگی/ماهانه منتقل شد؛ اتصال ناوبری/آزمون باقی است |
| مدیریت معاملات | `lib/features/trade_management/screens/trade_management_module_page.dart` | `feature/trade-management-standalone` | کد اصلی مدیریت معاملات منتقل شد؛ قابلیت نمایش تب مستقل اضافه شد؛ آزمون باقی است |
| نمای کلی معاملات | `lib/features/trade_management/screens/trade_overview_page.dart` | `feature/trade-overview-standalone` | ورودی مستقل به تب نمای کلی با منطق مشترک معاملات |
| معاملات باز | `lib/features/trade_management/screens/open_trades_page.dart` | `feature/open-trades-standalone` | ورودی مستقل به تب معاملات باز با منطق مشترک معاملات |
| معامله جدید | `lib/features/trade_management/screens/new_trade_page.dart` | `feature/new-trade-standalone` | ورودی مستقل فرم ثبت معامله؛ فرم و اعتبارسنجی در ماژول مشترک باقی است |
| تاریخچه معاملات | `lib/features/trade_management/screens/trade_history_page.dart` | `feature/trade-history-standalone` | ورودی مستقل تاریخچه با منطق مشترک معاملات |
| تارگت‌های معاملاتی / مدیریت تارگت‌های سود | `lib/features/trade_management/screens/trade_profit_targets_page.dart` | `feature/trade-profit-targets-standalone` | صفحه مستقل مشاهده/ویرایش/حذف قیمت تارگت سود معاملات باز |
| تاریخچه سود و زیان | `lib/features/trade_management/repositories/trade_pnl_history_repository.dart` | `bugfix/disable-live-pnl-history-samples` | تغییرات قیمت زنده دیگر ذخیره نمی‌شوند؛ فقط نمونه ورود و ثبت نهایی هنگام بستن معامله نگهداری می‌شود |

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
| 2026-12-11 | `feature/account-management-standalone` تا `feature/trade-profit-targets-standalone` | ایجاد هشت شاخه و فایل ورودی/صفحه مستقل برای مدیریت حساب، مدیریت تارگت، مدیریت معاملات، نمای کلی، معاملات باز، معامله جدید، تاریخچه و تارگت سود معاملاتی | فایل‌ها ایجاد شدند؛ اتصال ناوبری، تحلیل ایستا و آزمون‌های یکپارچه باقی است |

## مواردی که پیش از تکمیل مدیریت سرمایه باید بررسی شوند
- سازگاری کلیدهای خلاصه سرمایه بین Repository و صفحه.
- استفاده از منبع واحد برای قیمت زنده و جلوگیری از پیاده‌سازی تکراری درخواست LBank.
- رفتار محاسبه سرمایه در نبود قیمت تازه و نمایش شفاف قیمت‌های قدیمی/ناموجود.
- تطابق محاسبات سود تحقق‌یافته و شناور با محاسبه‌گر اصلی معاملات.
- افزودن/تکمیل آزمون‌های واحد و اجرای Flutter analyze و flutter test.
- اتصال صفحه به مسیر/ناوبری برنامه بدون حذف امکانات موجود.

## معماری صفحات معاملاتی مستقل
- منطق اصلی بارگذاری، قیمت زنده، ثبت، بستن، حذف و جزئیات معامله در `trade_management_module_page.dart` نگهداری می‌شود تا محاسبات و رفتارها تکثیر نشوند.
- صفحات نمای کلی، معاملات باز و تاریخچه، ورودی‌های مستقل با تب انتخاب‌شده هستند و از همان منطق مشترک استفاده می‌کنند.
- صفحه معامله جدید فرم اصلی و اعتبارسنجی را از ماژول مدیریت معاملات فراخوانی می‌کند.
- صفحه تارگت سود معاملاتی، قیمت `target_price` معاملات باز را از طریق `TradeRepository.updateTrade` ویرایش می‌کند؛ با تارگت حساب روزانه/هفتگی/ماهانه متفاوت است.
- تمام شاخه‌های هشت‌گانه به‌صورت زنجیره‌ای از `feature/project-address-book` منشعب شده‌اند تا فایل‌های قبلی در شاخه‌های بعدی حفظ شوند. هر شاخه شامل تغییرات شاخه‌های قبلی نیز هست.

## دفترچه داخل برنامه
صفحه مستقل دفترچه آدرس در برنامه باید قابلیت جست‌وجو و مشاهده قابلیت‌ها، شاخه‌ها، فایل‌ها، وضعیت توسعه و سوابق ادغام را داشته باشد. ثبت‌ها باید در SQLite ذخیره شوند و همراه با تغییرات ساختاری به‌روزرسانی شوند.


### اصلاح تاریخچه سود و زیان
- شاخه `bugfix/disable-live-pnl-history-samples` از `feature/trade-profit-targets-standalone` منشعب شد.
- متد `recordLiveSample` برای سازگاری با فراخوانی‌های قدیمی حفظ شده اما no-op است؛ بنابراین تغییرات قیمت بازاری وارد تاریخچه نمی‌شوند.
- `ensureEntrySample` فقط نمونه ورود را ثبت می‌کند و `recordFinalSample` نتیجه نهایی را هنگام بسته‌شدن معامله ثبت می‌کند.
- توجه: در نسخه بررسی‌شده، فراخوانی مستقیمی از `recordLiveSample` در فایل‌های اصلی پیدا نشد؛ اگر APK نصب‌شده هنوز نمونه‌های متعدد می‌سازد، احتمال اختلاف نسخه/شاخه APK با این سورس وجود دارد. اجرای build این شاخه برای تأیید لازم است.


### تنظیمات نام نمایشی برنامه
- فایل مرجع نام نمایشی: `app_name.txt` (مقدار فعلی: «پورتفو اصلی»).
- شناسه فنی Flutter در `pubspec.yaml` همچنان `portfo_azar` است و عمداً تغییر نکرده است.
- چون پوشه Android در مخزن نگهداری نمی‌شود و در CI تولید می‌شود، workflow نام لانچر Android را از `app_name.txt` می‌خواند.
