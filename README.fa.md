<div align="center" dir="rtl">

# بسته نصب و راه‌اندازی چندسکویی پرینتر HP LaserJet P2035 / P2035n

[![Windows](https://img.shields.io/badge/Windows-7%20%7C%208%20%7C%2010%20%7C%2011%20(x64)-0078D6?logo=windows&logoColor=white)](windows/README.md)
[![macOS](https://img.shields.io/badge/macOS-12%20--%2015%20(Intel%20%26%20Apple%20Silicon)-000000?logo=apple&logoColor=white)](macos/README.md)
[![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Fedora%20%7C%20Arch%20%7C%20openSUSE-FCC624?logo=linux&logoColor=black)](linux/README.md)
[![Release](https://img.shields.io/github/v/release/NimaArGit/hp-laserjet-p2035-driver-?include_prereleases&label=Download)](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/releases/latest)

**[English](README.md)** | **فارسی**

*نصاب مدرن، تمیز و بدون ابزارهای منسوخ برای راه‌اندازی پرینتر **HP LaserJet P2035 / P2035n** در ویندوز ۱۱/۱۰/۸/۷، مک‌او‌اس و لینوکس*

</div>

---

<div dir="rtl">

## چرا این مخزن ساخته شده است؟

پرینتر **HP LaserJet P2035** یکی از بادوام‌ترین چاپگرهای لیزری است، اما فایل نصبی رسمی سال ۲۰۱۲ شرکت HP (`ljP2035-gdi-pnp-win64-en.exe`) در **ویندوز ۱۱** به دلیل استفاده از فریم‌ورک منسوخ **DIFxAPI v2.1** و Co-Installerهای قدیمی از کار می‌افتد؛ در حالی که فایل‌های ۶۴ بیتی درایور و امضای دیجیتال **Microsoft WHQL** آن (`HP203064.CAT`) کاملاً سالم و سازگار با ویندوز ۱۱ هستند.

در **macOS 12 به بعد** نیز نصاب رسمی Apple HP 5.1.1 به دلیل محدودیت نسخه سیستم‌عامل بلاک می‌شود و از آنجا که P2035 از پروتکل **ZjStream** استفاده می‌کند، درایورهای عمومی Generic PCL روی آن کار نمی‌کنند.

این مخزن یک راه‌حل استاندارد، امن و آماده برای همه سیستم‌عامل‌ها فراهم می‌کند.

---

## دانلود مستقیم

آخرین نسخه بسته‌های آماده را از بخش **[GitHub Releases](https://github.com/NimaArGit/hp-laserjet-p2035-driver-/releases/latest)** دریافت کنید:

- **ویندوز (۶۴ بیتی):** `hp-p2035-windows-x64.zip`
- **مک‌او‌اس (۱۲ تا ۱۵):** `hp-p2035-macos.tar.gz`
- **لینوکس:** `hp-p2035-linux.tar.gz`
- **بررسی صحت فایل‌ها:** `SHA256SUMS.txt`

---

## راهنمای نصب سریع

### ۱. ویندوز (Windows 11 / 10 / 8.1 / 8 / 7 — 64-bit)
۱. فایل `hp-p2035-windows-x64.zip` را دانلود و از حالت فشرده خارج کنید.
۲. روی فایل **`windows/install.bat`** راست‌کلیک کرده و گزینه **Run as administrator** را بزنید.
۳. کابل USB پرینتر را متصل کرده و دستگاه را روشن کنید.

### ۲. مک‌او‌اس (macOS 12–15، اینتل و اپل سیلیکون M1/M2/M3/M4)
```bash
chmod +x macos/install.sh
./macos/install.sh
```
این اسکریپت **بدون نیاز به غیرفعال کردن SIP**، در صورت نیاز Rosetta 2 را نصب کرده و درایور رسمی HP 5.1.1 را در `/Library/Printers` مستقر می‌کند. سپس از **System Settings → Printers & Scanners** پرینتر را اضافه کرده و در بخش **Use** گزینه **HP LaserJet P2035** را انتخاب کنید.

### ۳. لینوکس (Ubuntu / Debian / Fedora / Arch / openSUSE)
```bash
chmod +x linux/install.sh
./linux/install.sh
```
می‌توانید بین **HPLIP رسمی** (پیشنهادی) و **درایور کاملاً متن‌باز `foo2zjs-z1`** (بدون نیاز به پلاگین انحصاری) یکی را انتخاب کنید.

---

## امنیت و اصالت فایل‌ها
تمام فایل‌های درایور ویندوز دست‌نخورده و دارای امضای رسمی **Microsoft WHQL** هستند و هش‌های SHA-256 آن‌ها در فایل [SHA256SUMS.txt](SHA256SUMS.txt) برای بررسی عمومی منتشر شده است.

</div>
