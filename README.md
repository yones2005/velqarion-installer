# Velqarion Installer

راه‌انداز عمومی بازیابی چهار ربات Velqarion روی Ubuntu 22.04 است. کد اصلی پروژه و دیتابیس‌ها در این مخزن قرار ندارند.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yones2005/velqarion-installer/main/install.sh)
```

بررسی لینک و دسترسی بدون شروع نصب:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yones2005/velqarion-installer/main/install.sh) --verify-only
```

اسکریپت یک Fine-grained GitHub token با دسترسی فقط‌خواندن به مخزن خصوصی `velqarion-bot` دریافت می‌کند. توکن در فایل‌های نصب‌شده ذخیره نمی‌شود. اطلاعات NoaPay و Daramet بعداً از بکاپ دیتابیس هر ربات خوانده می‌شوند.
