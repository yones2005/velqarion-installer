# Velqarion Installer

راه‌انداز عمومی بازیابی چهار ربات Velqarion روی Ubuntu 22.04 است. کد اصلی پروژه و دیتابیس‌ها در این مخزن قرار ندارند.

## پیش‌نیاز دسترسی

از [این صفحه GitHub](https://github.com/settings/personal-access-tokens/new?name=Velqarion%20Restore&description=Read-only%20access%20for%20disaster%20recovery&target_name=yones2005&expires_in=30&contents=read) یک Fine-grained token بسازید:

- Resource owner: `yones2005`
- Repository access: فقط `velqarion-bot`
- Repository permissions / Contents: فقط `Read-only`

توکن را مانند رمز نگهداری کنید و آن را داخل دستور، فایل یا GitHub قرار ندهید. نصب‌کننده آن را مخفیانه در ترمینال دریافت و پس از دانلود پروژه از حافظه پاک می‌کند.

## اجرا

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yones2005/velqarion-installer/main/install.sh)
```

بررسی لینک و دسترسی بدون شروع نصب:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yones2005/velqarion-installer/main/install.sh) --verify-only
```

اسکریپت یک Fine-grained GitHub token با دسترسی فقط‌خواندن به مخزن خصوصی `velqarion-bot` دریافت می‌کند. توکن در فایل‌های نصب‌شده ذخیره نمی‌شود. اطلاعات NoaPay و Daramet بعداً از بکاپ دیتابیس هر ربات خوانده می‌شوند.

اگر ارتباط SSH وسط نصب قطع شد، همان دستور نصب را دوباره اجرا کنید. راه‌انداز فقط در صورت معتبر بودن نشان نسخه و کامل بودن فایل‌های منبع، نصب نیمه‌تمام را ادامه می‌دهد و پس از نهایی‌شدن اجازه اجرای مجدد نمی‌دهد.
