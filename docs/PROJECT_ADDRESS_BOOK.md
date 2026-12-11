# دفترچه آدرس پروژه Portfo_jadid

این سند مرجع ساختار پروژه است و باید با هر تغییر در شاخه‌ها، قابلیت‌ها، مسیر فایل‌ها یا ادغام‌ها به‌روزرسانی شود. نسخه داخل برنامه از فهرست نسخه‌ای قابلیت‌ها و شاخه‌ها استفاده می‌کند و آن را در SQLite نگه می‌دارد.

## وضعیت بررسی
- مخزن: \`mhasanzare82-crypto/Portfo_jadid\`
- شاخه پیش‌فرض: \`main\`
- تعداد شاخه‌های GitHub در زمان بررسی 2026-12-11: **24** (با احتساب main)
- 23 شاخه توسعه در کنار main وجود دارد.
- مقایسه شاخه‌ها با main نشان داد 6 شاخه واگرا و دارای commit منحصربه‌فرد هستند؛ 17 شاخه دیگر از نظر commit عقب‌ترند و commit منحصربه‌فردی نسبت به main ندارند.
- «عقب‌تر از main» یعنی نوک شاخه در تاریخ بررسی در تاریخچه main قابل دسترسی بوده است؛ این برچسب به معنی آزمون عملکردی فایل‌ها نیست.
- هیچ‌یک از شاخه‌های واگرا صرفاً به دلیل وجود در GitHub ادغام‌شده محسوب نمی‌شوند.

## قواعد معماری
- هر قابلیت باید نام روشن، فایل‌های مسئول و وضعیت توسعه/ادغام داشته باشد.
- منطق مشترک (پایگاه داده، مدل‌ها، سرویس‌های زیرساختی و محاسبات مشترک) در یک محل نگهداری شود و در صفحات مستقل تکثیر نشود.
- ایجاد شاخه جدید برای هر اصلاح کوچک لازم نیست؛ تغییرات کوچک و تأییدشده می‌توانند مستقیماً در فایل مربوط در main انجام شوند.
- پیش از ادغام شاخه واگرا، اختلاف‌ها، آزمون‌ها و احتمال حذف قابلیت‌های موجود بررسی شوند.
- وضعیت «فایل ایجاد شده» به معنی عملکرد تأییدشده نیست.
- فهرست داخل برنامه در تنظیمات > دفترچه آدرس قرار دارد و قابلیت جست‌وجوی نام قابلیت، شاخه و مسیر فایل را ارائه می‌کند.

## فهرست کامل شاخه‌ها
| شاخه | قابلیت/موضوع | وضعیت نسبت به main |
|---|---|---|
| \`main\` | نسخه اصلی برنامه | شاخه پیش‌فرض |
| \`Feature/lbank-perpetual-price\` | قیمت قراردادهای دائمی LBank | واگرا؛ 68 جلو / 26 عقب |
| \`bugfix/disable-live-pnl-history-samples\` | اصلاح نمونه‌های تاریخچه سود و زیان زنده | واگرا؛ 8 جلو / 7 عقب |
| \`feature/account-management\` | مدیریت حساب اولیه | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/account-management-account-summary\` | خلاصه حساب | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/account-management-asset-management\` | مدیریت دارایی‌ها | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/account-management-capital-management\` | مدیریت سرمایه حساب | واگرا؛ 8 جلو / 93 عقب |
| \`feature/account-management-integrated\` | مدیریت حساب یکپارچه | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/account-management-profit-loss\` | محاسبه سود و زیان حساب | واگرا؛ 8 جلو / 93 عقب |
| \`feature/account-management-profit-targets\` | تارگت سود حساب | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/account-management-standalone\` | صفحه مستقل مدیریت حساب | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/capital-management-module\` | ماژول مدیریت سرمایه | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/capital-management-standalone\` | صفحه مستقل مدیریت سرمایه | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/lbank-linear-perpetual-prices\` | قیمت قراردادهای خطی LBank | واگرا؛ 46 جلو / 26 عقب |
| \`feature/new-trade-standalone\` | صفحه مستقل معامله جدید | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/open-trades-standalone\` | صفحه مستقل معاملات باز | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/per-field-decimal-settings\` | تنظیم اعشار فیلدها | واگرا؛ 39 جلو / 26 عقب |
| \`feature/project-address-book\` | دفترچه آدرس پروژه | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/target-management-standalone\` | صفحه مستقل مدیریت تارگت حساب | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/trade-history-standalone\` | صفحه مستقل تاریخچه معاملات | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/trade-management-complete\` | ماژول کامل مدیریت معاملات | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/trade-management-standalone\` | صفحه مستقل مدیریت معاملات | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/trade-overview-standalone\` | صفحه مستقل نمای کلی معاملات | عقب‌تر؛ commit منحصربه‌فرد ندارد |
| \`feature/trade-profit-targets-standalone\` | مدیریت تارگت سود معاملات باز | عقب‌تر؛ commit منحصربه‌فرد ندارد |

## فایل‌های اصلی در main
- \`lib/main.dart\` — نقطه ورود برنامه
- \`lib/database/app_database.dart\` — پایگاه داده SQLite و مهاجرت نسخه 5
- \`lib/features/account_management/screens/account_management_page.dart\` — داشبورد مدیریت حساب و دسترسی به تنظیمات
- \`lib/features/account_management/screens/settings_page.dart\` — صفحه تنظیمات
- \`lib/features/project_address_book/data/project_address_book_data.dart\` — فهرست نسخه‌ای قابلیت‌ها، شاخه‌ها و مسیر فایل‌ها
- \`lib/features/project_address_book/repositories/project_address_book_repository.dart\` — ذخیره/بازیابی دفترچه از SQLite
- \`lib/features/project_address_book/screens/project_address_book_page.dart\` — صفحه جست‌وجو و نمایش دفترچه
- \`lib/features/trade_management/services/live_prices_service.dart\` — سرویس مشترک قیمت زنده LBank

## دفترچه داخل برنامه
مسیر دسترسی: داشبورد مدیریت حساب ← آیکون چرخ‌دنده ← دفترچه آدرس.
هر ردیف شامل نام شاخه، قابلیت مرتبط، وضعیت نسبت به main، توضیح و مسیر فایل‌ها است. جست‌وجو در همه این فیلدها انجام می‌شود. داده‌های فهرست در جدول \`project_address_book\` ذخیره می‌شوند و snapshot نسخه‌ای برنامه هنگام بازشدن دفترچه به‌روزرسانی می‌شود.

## اصلاح قیمت LBank
سرویس قدیمی از میزبان و مسیر قدیمی \`lbkperp.lbank.com/cfd/openApi/v1/pub/marketData\` استفاده می‌کرد. سرویس main به API نسخه 3 منتقل شده است: \`POST https://openapi.lbank.com/api/v3/market/tickers\` با \`category=linear\`، فهرست نمادها، و هدر \`ex-timestamp\`. پاسخ \`data.list\` خوانده می‌شود و قیمت از \`lastPrice\` یا فیلد کوتاه \`c\` استخراج می‌شود. در صورت پاسخ‌ندادن همه نمادها، خطای روشن برگردانده می‌شود؛ قیمت ناقص یا نامعتبر به‌عنوان قیمت واقعی ثبت نمی‌شود.

## سوابق تغییرات
| تاریخ | تغییر | وضعیت |
|---|---|---|
| 2026-12-11 | بررسی تمام 24 شاخه و مقایسه هر شاخه توسعه با main | فهرست و وضعیت ثبت شد |
| 2026-12-11 | ایجاد صفحه تنظیمات و اتصال آیکون چرخ‌دنده در داشبورد | کد در main ثبت شد؛ بیلد در حال بررسی |
| 2026-12-11 | ایجاد دفترچه آدرس با جست‌وجو و ذخیره SQLite | کد و مهاجرت پایگاه داده در main ثبت شد؛ بیلد در حال بررسی |
| 2026-12-11 | جایگزینی endpoint قدیمی LBank با API V3 | کد در main ثبت شد؛ بیلد و آزمون عملکردی لازم است |

