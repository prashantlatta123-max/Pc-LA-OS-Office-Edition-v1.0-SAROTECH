# Sarotech LA OS — Office Edition (v1.0)
**Developer:** Prashant Latta (SAROTECH)
**Target Hardware:** 4GB RAM + Mechanical HDD (Legacy BIOS & UEFI दोनों सपोर्ट)
**Idle RAM Usage:** ~450 MB – 550 MB (ZRAM के साथ ~5.5–6 GB वर्चुअल क्षमता)

## इसमें क्या-क्या शामिल है?
- **Student, Cyber Cafe, e-Mitra & General User Essentials:** Firefox ESR (SSO Rajasthan, e-Mitra, DigiLocker, NCERT बुकमार्क्स), LibreOffice (Writer/Calc/Impress), Evince PDF Reader, PDF Arranger (Merge/Split), e-Mitra Photo/Sign Resizer (20KB–50KB), Full Printer & Scanner Support (CUPS, HPLIP, Gutenprint, Simple Scan), USB Mobile Transfer (MTP), Hindi/English Typing (IBus + Lohit Devanagari), Calculator, Notes, Screenshot, Media Viewer (Ristretto + MPV), Bluetooth & Wi-Fi Firmware, UFW Firewall।
- **Windows (.exe) & Android (F-Droid) Support:** Wine (`.exe` डबल-क्लिक सपोर्ट) और ऑन-डिमांड Waydroid + F-Droid Basic (बंद रहने पर 0 MB RAM)।
- **Win11 Look + SAROTECH Branding:** Fluent Round Dark Theme, Centered Taskbar, कस्टम LA Start Logo, 70% Tweaked Icons, 4 क्लीन वॉलपेपर्स (वॉटरमार्क रहित), और 60-फ्रेम Yellow-Red LA Plymouth बूट एनीमेशन।
- **Vyavasthit Installer:** Calamares GUI Installer (Next -> Next -> Install)।

## GitHub Actions से Bootable ISO कैसे बनाएं?
1. इस ZIP को अनज़िप करें और अंदर की सभी फ़ाइलें (`.github/`, `assets/`, `build-la-os-master.sh`, `README.md`) अपने GitHub रिपॉजिटरी (`LA-OS-SAROTECH`) में अपलोड/पुश करें।
2. GitHub रिपॉजिटरी के **Actions** टैब में जाएँ।
3. बाईं तरफ **Build Sarotech LA OS Office Edition ISO** चुनें और **Run workflow** बटन दबाएँ।
4. ~15–20 मिनट में बिल्ड पूरा होने पर **Artifacts** से `LA-OS-Office-Edition-v1.0-ISO` डाउनलोड करें और Ventoy पेनड्राइव या VirtualBox में टेस्ट करें।
