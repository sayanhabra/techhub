"""Idempotent multilingual recovery & digital safety seed catalog (en, bn, hi)."""

from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.guides.models import RecoveryGuide

SEED_GUIDES: list[dict[str, Any]] = [
    {
        "slug": "whatsapp-google-drive-restore",
        "platform": "whatsapp",
        "category_slug": "whatsapp-recovery",
        "category_name": "WhatsApp Recovery",
        "title": "Restore WhatsApp Chats from Google Drive Backup",
        "summary": (
            "Official steps to check and restore an existing WhatsApp cloud backup linked to "
            "your Google account and phone number."
        ),
        "disclaimer": (
            "Official educational guidance only. WhatsApp chats can only be restored if a cloud "
            "or local backup existed before deletion and you use the same phone number and "
            "Google account. No recovery is possible for unbacked overwritten data."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 4,
        "is_featured": True,
        "android_min_sdk": 26,
        "sort_order": 1,
        "prerequisites_json": [
            "Same mobile phone number used when the backup was created",
            "Same Google account signed in on Android",
            "Stable Wi-Fi connection for media restore",
        ],
        "warnings_json": [
            "Never share your 6-digit WhatsApp verification OTP with anyone.",
            "Avoid third-party apps claiming to decrypt deleted WhatsApp databases.",
            "Uninstalling WhatsApp without an existing backup erases local chat history.",
        ],
        "related_slugs_json": [
            "google-drive-trash-and-version-recovery",
            "privacy-and-otp-scam-protection",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Verify Google Account Sign-In",
                "instruction": (
                    "Open Android Settings > Passwords & accounts and confirm the exact Google "
                    "account holding your WhatsApp backup is active."
                ),
                "android_settings_action": "android.settings.SYNC_SETTINGS",
            },
            {
                "step_number": 2,
                "title": "Confirm Backup Exists in Google Drive",
                "instruction": (
                    "Open Google Drive app > Menu > Backups to verify a recent WhatsApp backup "
                    "entry appears before reinstalling."
                ),
                "android_settings_action": None,
            },
            {
                "step_number": 3,
                "title": "Reinstall Official WhatsApp & Verify Number",
                "instruction": (
                    "Install WhatsApp from Google Play Store, verify your phone number via "
                    "SMS or call, and tap Restore when Google Drive prompts."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "হোয়াটসঅ্যাপ রিকভারি",
                "title": "Google Drive ব্যাকআপ থেকে WhatsApp চ্যাট রিস্টোর করুন",
                "summary": (
                    "একই Google অ্যাকাউন্ট ও ফোন নম্বরে সংরক্ষিত WhatsApp ক্লাউড ব্যাকআপ "
                    "যাচাই ও রিস্টোর করার অফিসিয়াল ধাপ।"
                ),
                "disclaimer": (
                    "এটি কেবল অফিসিয়াল শিক্ষামূলক নির্দেশিকা। আগে থেকে ব্যাকআপ না থাকলে বা ডেটা "
                    "স্থায়ীভাবে ওভাররাইট হলে চ্যাট পুনরুদ্ধার সম্ভব নয়।"
                ),
                "prerequisites_json": [
                    "ব্যাকআপ তৈরির সময়ের একই মোবাইল নম্বর",
                    "অ্যান্ড্রয়েড ফোনে একই Google অ্যাকাউন্ট লগ-ইন থাকা",
                    "মিডিয়া ডাউনলোডের জন্য স্থিতিশীল Wi-Fi সংযোগ",
                ],
                "warnings_json": [
                    "কখনোই আপনার ৬-অঙ্কের WhatsApp OTP কারো সাথে শেয়ার করবেন না।",
                    "অস্বীকৃত থার্ড-পার্টি রিকভারি অ্যাপ ব্যবহার করবেন না।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Google অ্যাকাউন্ট যাচাই করুন",
                        "instruction": (
                            "Android Settings > Accounts থেকে নিশ্চিত করুন ব্যাকআপ থাকা সঠিক "
                            "Google অ্যাকাউন্টটি যুক্ত আছে।"
                        ),
                        "android_settings_action": "android.settings.SYNC_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "Google Drive ব্যাকআপ দেখুন",
                        "instruction": (
                            "Google Drive অ্যাপে Menu > Backups খুলে সাম্প্রতিক WhatsApp "
                            "ব্যাকআপ আছে কিনা পরীক্ষা করুন।"
                        ),
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 3,
                        "title": "অফিসিয়াল WhatsApp ইনস্টল ও রিস্টোর",
                        "instruction": (
                            "Play Store থেকে WhatsApp ইনস্টল করে নম্বর ভেরিফাই করুন এবং "
                            "অনুরোধ এলে Restore ট্যাপ করুন।"
                        ),
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "WhatsApp रिकवरी",
                "title": "Google Drive बैकअप से WhatsApp चैट रीस्टोर करें",
                "summary": (
                    "अपने Google खाते और फ़ोन नंबर से जुड़े मौजूदा WhatsApp बैकअप को जांचने "
                    "और रीस्टोर करने के आधिकारिक चरण।"
                ),
                "disclaimer": (
                    "यह केवल आधिकारिक शैक्षिक मार्गदर्शन है। यदि पहले से बैकअप नहीं था या "
                    "डेटा स्थायी रूप से ओवरराइट हो गया है, तो रिकवरी की गारंटी नहीं है।"
                ),
                "prerequisites_json": [
                    "बैकअप बनाते समय उपयोग किया गया वही मोबाइल नंबर",
                    "Android फ़ोन में वही Google खाता लॉग-इन होना",
                    "मीडिया रीस्टोर के लिए स्थिर Wi-Fi कनेक्शन",
                ],
                "warnings_json": [
                    "अपना 6-अंकीय WhatsApp OTP किसी के साथ साझा न करें।",
                    "संदिग्ध थर्ड-पार्टी रिकवरी ऐप्स से बचें।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Google खाता सत्यापित करें",
                        "instruction": (
                            "Android Settings > Accounts में जांचें कि बैकअप वाला सही "
                            "Google खाता साइन-इन है।"
                        ),
                        "android_settings_action": "android.settings.SYNC_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "Google Drive में बैकअप जांचें",
                        "instruction": (
                            "Google Drive ऐप खोलें > Menu > Backups में देखें कि "
                            "WhatsApp बैकअप सूचीबद्ध है या नहीं।"
                        ),
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 3,
                        "title": "आधिकारिक WhatsApp इंस्टॉल और रीस्टोर करें",
                        "instruction": (
                            "Play Store से WhatsApp इंस्टॉल करें, फ़ोन नंबर सत्यापित करें "
                            "और Restore विकल्प चुनें।"
                        ),
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "google-drive-trash-and-version-recovery",
        "platform": "google_drive",
        "category_slug": "google-drive-recovery",
        "category_name": "Google Drive Recovery",
        "title": "Recover Deleted Files from Google Drive Trash & File Versions",
        "summary": (
            "Check Google Drive Trash within the retention window and inspect older version "
            "history for modified documents."
        ),
        "disclaimer": (
            "Google Drive retains trashed files for 30 days unless Trash was manually emptied. "
            "Files permanently purged from Trash usually cannot be restored."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 3,
        "is_featured": True,
        "android_min_sdk": 26,
        "sort_order": 2,
        "prerequisites_json": [
            "Access to the Google account owning the file",
            "Deletion occurred within the last 30 days (for Trash)",
        ],
        "warnings_json": [
            "Do not tap 'Delete forever' inside Trash unless you are certain.",
            "Shared files owned by another user must be restored by the file owner.",
        ],
        "related_slugs_json": [
            "google-photos-trash-and-archive-recovery",
            "android-device-backup-checklist",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Open Google Drive Trash",
                "instruction": "In Google Drive, open the side menu and select Trash (Bin).",
                "android_settings_action": None,
            },
            {
                "step_number": 2,
                "title": "Restore Selected Item",
                "instruction": "Tap the three-dot menu beside the file and choose Restore.",
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "Google Drive রিকভারি",
                "title": "Google Drive ট্র্যাশ ও ফাইল ভার্সন থেকে ফাইল ফিরিয়ে আনুন",
                "summary": "৩০ দিনের মধ্যে মুছে ফেলা ফাইল Google Drive Trash থেকে রিস্টোর করুন।",
                "disclaimer": (
                    "Trash খালি না করলে ফাইল ৩০ দিন সংরক্ষিত থাকে। স্থায়ীভাবে মুছে ফেলা ফাইল "
                    "পুনরুদ্ধার সম্ভব নাও হতে পারে।"
                ),
                "prerequisites_json": ["ফাইলের মালিকানাধীন Google অ্যাকাউন্টে অ্যাক্সেস"],
                "warnings_json": ["Trash থেকে স্থায়ীভাবে Delete করবেন না।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Drive Trash খুলুন",
                        "instruction": "Google Drive মেনু থেকে Trash / Bin নির্বাচন করুন।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "ফাইল Restore করুন",
                        "instruction": "ফাইলের পাশের মেনুতে ট্যাপ করে Restore চাপুন।",
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "Google Drive रिकवरी",
                "title": "Google Drive ट्रैश से हटाई गई फ़ाइलें पुनर्प्राप्त करें",
                "summary": "30 दिनों की सीमा के भीतर Google Drive Trash से फ़ाइलें रीस्टोर करें।",
                "disclaimer": (
                    "जब तक Trash खाली न किया जाए, फ़ाइलें 30 दिनों तक सुरक्षित रहती हैं। "
                    "स्थायी रूप से हटाई गई फ़ाइलें वापस नहीं आ सकतीं।"
                ),
                "prerequisites_json": ["फ़ाइल वाले Google खाते में लॉग-इन होना"],
                "warnings_json": ["Trash से 'Delete forever' न दबाएं।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Drive Trash खोलें",
                        "instruction": "Google Drive मेनू में Trash (Bin) खोलें।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "फ़ाइल Restore करें",
                        "instruction": "फ़ाइल के तीन-डॉट मेनू पर टैप करके Restore चुनें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "google-photos-trash-and-archive-recovery",
        "platform": "photos",
        "category_slug": "photos-gallery-recovery",
        "category_name": "Photos & Gallery Recovery",
        "title": "Recover Deleted Photos from Android Gallery & Google Photos Bin",
        "summary": (
            "Check Google Photos Trash, Archive, and Locked Folder before assuming photos are lost."
        ),
        "disclaimer": (
            "Backed-up photos stay in Google Photos Trash for up to 60 days; unbacked device "
            "photos remain for 30 days on supported Android versions. Factory reset erases "
            "local copies."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 4,
        "is_featured": True,
        "android_min_sdk": 26,
        "sort_order": 3,
        "prerequisites_json": [
            "Photos were not permanently removed from Bin/Trash",
            "Device has not been factory reset without cloud backup",
        ],
        "warnings_json": [
            "Stop writing large files to device storage if you are troubleshooting local loss.",
            "Never grant unknown gallery-cleaner apps full storage access blindly.",
        ],
        "related_slugs_json": [
            "android-safe-data-recovery-limits",
            "android-device-backup-checklist",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Check Photos Collections > Bin / Trash",
                "instruction": (
                    "Open Google Photos > Collections > Trash and select missing photos."
                ),
                "android_settings_action": None,
            },
            {
                "step_number": 2,
                "title": "Check Archive & Device Gallery Bin",
                "instruction": (
                    "Also review Photos > Collections > Archive and your phone manufacturer's "
                    "built-in Gallery Recycle Bin."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "ছবি ও গ্যালারি রিকভারি",
                "title": "গ্যালারি ও Google Photos বিন থেকে মুছে যাওয়া ছবি ফেরত আনুন",
                "summary": "ছবি হারানোর আগে Google Photos Trash, Archive ও ডিভাইস বিন পরীক্ষা করুন।",
                "disclaimer": (
                    "ব্যাকআপ থাকা ছবি সাধারণত ৬০ দিন Trash-এ থাকে। ফ্যাক্টরি রিসেট করলে "
                    "লোকাল কপি স্থায়ীভাবে মুছে যায়।"
                ),
                "prerequisites_json": ["ছবি Trash থেকে স্থায়ীভাবে মুছে ফেলা হয়নি"],
                "warnings_json": ["অচেনা রিকভারি অ্যাপে স্টোরেজ পারমিশন দেবেন না।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Google Photos Trash দেখুন",
                        "instruction": "Google Photos > Collections > Trash খুলে Restore করুন।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "Archive ও ডিভাইস বিন যাচাই করুন",
                        "instruction": "Archive এবং ফোনের নিজস্ব গ্যালারির Recycle Bin দেখুন।",
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "फ़ोटो और गैलरी रिकवरी",
                "title": "गैलरी और Google Photos बिन से हटाई गई फ़ोटो वापस पाएं",
                "summary": "Google Photos Trash, Archive और डिवाइस के रीसायकल बिन की जांच करें।",
                "disclaimer": (
                    "बैकअप वाली फ़ोटो 60 दिनों तक Trash में रहती हैं। फ़ैक्टरी रीसेट स्थानीय फ़ोटो को "
                    "स्थायी रूप से मिटा देता है।"
                ),
                "prerequisites_json": ["फ़ोटो को बिन से स्थायी रूप से हटाया न गया हो"],
                "warnings_json": ["अविश्वसनीय रिकवरी ऐप्स को स्टोरेज अनुमति न दें।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Photos Trash जांचें",
                        "instruction": "Google Photos > Collections > Trash में जाकर Restore चुनें।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "Archive और फोन गैलरी बिन देखें",
                        "instruction": "Archive फ़ोल्डर और फ़ोन की गैलरी के बिन को भी जांचें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "android-safe-data-recovery-limits",
        "platform": "android",
        "category_slug": "android-data-recovery",
        "category_name": "Android Data Recovery",
        "title": "What Android File Recovery Can & Cannot Restore Safely",
        "summary": (
            "Understand Android file-based encryption, why factory resets erase keys, and safe "
            "official recovery paths."
        ),
        "disclaimer": (
            "Modern Android devices (Android 8+) use File-Based Encryption (FBE). Once encrypted "
            "data blocks are discarded or factory-reset, no app can truthfully un-delete them."
        ),
        "difficulty": "intermediate",
        "estimated_read_minutes": 5,
        "is_featured": False,
        "android_min_sdk": 26,
        "sort_order": 4,
        "prerequisites_json": [
            "Check Google Account backups, OEM cloud, or PC/USB copies first",
        ],
        "warnings_json": [
            "Factory reset wipes the encryption keys — continued device usage reduces any chance.",
            "Do not root a daily-driver phone just for untrusted recovery software.",
        ],
        "related_slugs_json": [
            "android-device-backup-checklist",
            "android-file-organization-and-duplicates",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Inspect Official Google One / Device Backup",
                "instruction": (
                    "Open Android Settings > Google > Backup to see app data, SMS, call history, "
                    "and photos synced before reset or loss."
                ),
                "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
            },
            {
                "step_number": 2,
                "title": "Check Manufacturer Cloud & SD Card Separately",
                "instruction": (
                    "Remove any physical microSD card safely before testing it on a computer "
                    "reader so no new writes overwrite sectors."
                ),
                "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "অ্যান্ড্রয়েড ডেটা রিকভারি",
                "title": "অ্যান্ড্রয়েড ডেটা রিকভারির বাস্তব সীমাবদ্ধতা ও নিরাপদ উপায়",
                "summary": "অ্যান্ড্রয়েড এনক্রিপশন ও ফ্যাক্টরি রিসেটের পর কেন ডেটা ফেরে না তা জানুন।",
                "disclaimer": (
                    "আধুনিক অ্যান্ড্রয়েডে এনক্রিপশন থাকে। ফ্যাক্টরি রিসেট করলে কী মুছে যায় "
                    "এবং কোনো অ্যাপ শতভাগ রিকভারির নিশ্চয়তা দিতে পারে না।"
                ),
                "prerequisites_json": ["প্রথমে Google Backup বা কম্পিউটার কপি পরীক্ষা করুন"],
                "warnings_json": [
                    "রিকভারির জন্য ফোন রুট করবেন না বা ভুয়া অ্যাপ ইনস্টল করবেন না।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "অ্যান্ড্রয়েড ব্যাকআপ সেটিংস দেখুন",
                        "instruction": "Settings > Google > Backup থেকে সংরক্ষিত ব্যাকআপ দেখুন।",
                        "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "স্টোরেজ ও SD কার্ড আলাদাভাবে যাচাই করুন",
                        "instruction": "SD কার্ডে নতুন ফাইল সেভ করা বন্ধ রেখে পিসিতে রিড-অনলি দেখুন।",
                        "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
                    },
                ],
            },
            "hi": {
                "category_name": "Android डेटा रिकवरी",
                "title": "Android डेटा रिकवरी की वास्तविक सीमाएं और सुरक्षित तरीके",
                "summary": "जानें कि फ़ैक्टरी रीसेट और एन्क्रिप्शन के बाद क्या रीस्टोर हो सकता है।",
                "disclaimer": (
                    "आधुनिक Android फ़ोन फ़ाइल-आधारित एन्क्रिप्शन का उपयोग करते हैं। "
                    "फ़ैक्टरी रीसेट के बाद बिना बैकअप डेटा रिकवरी की कोई गारंटी नहीं होती।"
                ),
                "prerequisites_json": ["पहले Google Backup या OEM क्लाउड बैकअप की जांच करें"],
                "warnings_json": [
                    "संदिग्ध रिकवरी ऐप्स के लिए अपना फ़ोन रूट न करें।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "डिवाइस बैकअप जांचें",
                        "instruction": "Settings > Google > Backup में जाकर अंतिम सिंक देखें।",
                        "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "स्टोरेज और SD कार्ड जांचें",
                        "instruction": "SD कार्ड पर नया डेटा लिखना रोकें और कंप्यूटर रीडर से जांचें।",
                        "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
                    },
                ],
            },
        },
    },
    {
        "slug": "google-account-official-recovery",
        "platform": "account",
        "category_slug": "account-recovery",
        "category_name": "Account Recovery",
        "title": "Recover Access via Official Google Account Recovery Portal",
        "summary": (
            "Use Google's official recovery flow from a familiar device and Wi-Fi network to "
            "regain access safely."
        ),
        "disclaimer": (
            "TechHub+ never asks for your password, OTP, or recovery codes. Always perform "
            "account recovery strictly on official accounts.google.com pages."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 4,
        "is_featured": False,
        "android_min_sdk": 26,
        "sort_order": 5,
        "prerequisites_json": [
            "Use a previously signed-in phone or home Wi-Fi connection if possible",
            "Keep your recovery phone or backup email accessible",
        ],
        "warnings_json": [
            "Never trust paid 'account recovery agents' on social media.",
            "Never enter your password or OTP outside official login portals.",
        ],
        "related_slugs_json": [
            "privacy-and-otp-scam-protection",
            "whatsapp-google-drive-restore",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Visit Official Recovery Page",
                "instruction": (
                    "Open accounts.google.com/signin/recovery in Chrome on a trusted device."
                ),
                "android_settings_action": None,
            },
            {
                "step_number": 2,
                "title": "Verify with Previously Linked Methods",
                "instruction": (
                    "Follow official prompts for recovery SMS, backup email, or trusted-device "
                    "confirmation, then update your password and 2-Step Verification."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "অ্যাকাউন্ট রিকভারি",
                "title": "অফিসিয়াল Google Account Recovery পোর্টালের মাধ্যমে অ্যাক্সেস ফেরান",
                "summary": "পরিচিত ডিভাইস ও নিরাপদ অফিসিয়াল পোর্টাল থেকে অ্যাকাউন্ট পুনরুদ্ধারের নিয়ম।",
                "disclaimer": (
                    "TechHub+ কখনোই আপনার পাসওয়ার্ড বা OTP চায় না। শুধু অফিসিয়াল "
                    "accounts.google.com পেজে রিকভারি সম্পন্ন করুন।"
                ),
                "prerequisites_json": ["পূর্বের পরিচিত ফোন বা হোম Wi-Fi ব্যবহার করুন"],
                "warnings_json": ["পাসওয়ার্ড পুনরুদ্ধারের নামে কোনো এজেন্টকে টাকা বা OTP দেবেন না।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "অফিসিয়াল পোর্টাল খুলুন",
                        "instruction": "ব্রাউজারে accounts.google.com/signin/recovery ভিজিট করুন।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "রিকভারি ইমেইল/নম্বর যাচাই করুন",
                        "instruction": "অফিসিয়াল নির্দেশনা মেনে পাসওয়ার্ড ও 2FA আপডেট করুন।",
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "अकाउंट रिकवरी",
                "title": "आधिकारिक Google Account Recovery के माध्यम से खाता वापस पाएं",
                "summary": "विश्वसनीय डिवाइस और आधिकारिक पोर्टल से खाता रिकवरी के सुरक्षित चरण।",
                "disclaimer": (
                    "TechHub+ कभी भी आपका पासवर्ड या OTP नहीं मांगता। हमेशा केवल आधिकारिक "
                    "accounts.google.com पोर्टल का उपयोग करें।"
                ),
                "prerequisites_json": ["पहले से साइन-इन किए गए फ़ोन या नेटवर्क का उपयोग करें"],
                "warnings_json": ["किसी भी अनजान एजेंट को अपना पासवर्ड या OTP न दें।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "आधिकारिक रिकवरी पेज खोलें",
                        "instruction": "Chrome में accounts.google.com/signin/recovery खोलें।",
                        "android_settings_action": None,
                    },
                    {
                        "step_number": 2,
                        "title": "रिकवरी विकल्प सत्यापित करें",
                        "instruction": "SMS या बैकअप ईमेल से पुष्टि करके नया मजबूत पासवर्ड सेट करें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "android-file-organization-and-duplicates",
        "platform": "files",
        "category_slug": "file-management",
        "category_name": "File Management",
        "title": "Clean Storage Safely Using Files by Google & Trash Review",
        "summary": (
            "Free up Android storage without accidentally erasing personal documents or photos."
        ),
        "disclaimer": (
            "Review Trash items carefully before confirming permanent deletion. Backing up "
            "important PDFs and photos beforehand prevents accidental loss."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 3,
        "is_featured": False,
        "android_min_sdk": 26,
        "sort_order": 6,
        "prerequisites_json": ["Back up critical Documents and DCIM folders first"],
        "warnings_json": [
            "Avoid aggressive third-party RAM/cache boosters that erase download folders silently.",
        ],
        "related_slugs_json": [
            "android-device-backup-checklist",
            "google-photos-trash-and-archive-recovery",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Inspect Large Files & App Cache via Android Settings",
                "instruction": (
                    "Open Android Settings > Storage to check which category uses space before "
                    "deleting files."
                ),
                "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
            },
            {
                "step_number": 2,
                "title": "Move Old Files Before Deleting",
                "instruction": (
                    "Use Files by Google > Clean to inspect duplicate downloads and verify Safe "
                    "Folder contents before removing originals."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "ফাইল ম্যানেজমেন্ট",
                "title": "Files by Google ও নিরাপদ স্টোরেজ ক্লিনআপ গাইড",
                "summary": "দরকারি ডকুমেন্ট না হারিয়ে অ্যান্ড্রয়েডের স্টোরেজ খালি করার নিয়ম।",
                "disclaimer": "স্থায়ীভাবে মুছে ফেলার আগে Trash ও Download ফোল্ডার ভালোভাবে দেখুন।",
                "prerequisites_json": ["গুরুত্বপূর্ণ PDF ও ছবির ব্যাকআপ নিন"],
                "warnings_json": ["ভুয়া ক্লিনার অ্যাপ ব্যবহার করবেন না।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "অ্যান্ড্রয়েড স্টোরেজ পরীক্ষা করুন",
                        "instruction": "Settings > Storage থেকে কোন ফোল্ডার বেশি জায়গা নিচ্ছে দেখুন।",
                        "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "যাচাই করে ডুপ্লিকেট সরান",
                        "instruction": (
                            "Files by Google-এ ডুপ্লিকেট ও অপ্রয়োজনীয় ডাউনলোড পরীক্ষা "
                            "করে সরান।"
                        ),
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "फ़ाइल प्रबंधन",
                "title": "Files by Google से सुरक्षित स्टोरेज क्लीनअप करें",
                "summary": "जरूरी दस्तावेज़ खोए बिना Android स्टोरेज खाली करने के आसान तरीके।",
                "disclaimer": "फ़ाइलें स्थायी रूप से हटाने से पहले Trash और Downloads फ़ोल्डर अवश्य जांचें।",
                "prerequisites_json": ["महत्वपूर्ण दस्तावेज़ों और फ़ोटो का बैकअप रखें"],
                "warnings_json": ["अविश्वसनीय फ़ोन-बूस्टर ऐप्स से बचें।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "स्टोरेज उपयोग देखें",
                        "instruction": "Settings > Storage खोलकर बड़ी फ़ाइलों और कैश की जांच करें।",
                        "android_settings_action": "android.settings.INTERNAL_STORAGE_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "डुप्लिकेट फ़ाइलें ध्यान से हटाएं",
                        "instruction": "Files by Google में केवल अनचाही डुप्लिकेट फ़ाइलें चुनें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "android-device-backup-checklist",
        "platform": "backup",
        "category_slug": "device-backup",
        "category_name": "Device Backup",
        "title": "Complete Android Backup Checklist Before Repair or Reset",
        "summary": (
            "Verify cloud, WhatsApp, authenticator codes, and local files before servicing or "
            "resetting your phone."
        ),
        "disclaimer": (
            "Service centers frequently perform factory resets. Completing this checklist ensures "
            "you keep backups and 2FA access."
        ),
        "difficulty": "intermediate",
        "estimated_read_minutes": 5,
        "is_featured": True,
        "android_min_sdk": 26,
        "sort_order": 7,
        "prerequisites_json": [
            "At least 30% battery or charger connected",
            "Wi-Fi connection & sufficient Google Drive / external USB storage",
        ],
        "warnings_json": [
            "Do not forget 2FA Authenticator backup codes before resetting a phone.",
        ],
        "related_slugs_json": [
            "whatsapp-google-drive-restore",
            "android-safe-data-recovery-limits",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Trigger Manual Google Backup",
                "instruction": (
                    "Go to Android Settings > Google > Backup and tap Back up now until "
                    "completion."
                ),
                "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
            },
            {
                "step_number": 2,
                "title": "Export Downloads, WhatsApp & 2FA Recovery Codes",
                "instruction": (
                    "Back up WhatsApp to Google Drive, copy the Downloads/Documents folder to a "
                    "PC or USB drive, and save offline 2FA backup codes."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "ডিভাইস ব্যাকআপ",
                "title": "ফোন রিসেট বা সার্ভিসিংয়ের আগে সম্পূর্ণ ব্যাকআপ চেকলিস্ট",
                "summary": "ফোন রিসেট করার আগে ছবি, চ্যাট ও 2FA ব্যাকআপ নিশ্চিত করুন।",
                "disclaimer": "সার্ভিস সেন্টারে অনেক সময় ফোন রিসেট করা হয়; আগে থেকেই ব্যাকআপ রাখুন।",
                "prerequisites_json": ["চার্জ ও ভালো Wi-Fi সংযোগ"],
                "warnings_json": ["রিসেটের আগে 2FA Authenticator ব্যাকআপ কোড সংরক্ষণ করুন।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Google Backup আপডেট করুন",
                        "instruction": "Settings > Google > Backup-এ গিয়ে Back up now চাপুন।",
                        "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "ডকুমেন্ট ও 2FA কোড কপি করুন",
                        "instruction": "Downloads ফোল্ডার ও WhatsApp চ্যাট ব্যাকআপ করে রাখুন।",
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "डिवाइस बैकअप",
                "title": "फ़ोन रीसेट या रिपेयर से पहले पूर्ण बैकअप चेकलिस्ट",
                "summary": "फ़ैक्टरी रीसेट से पहले फोटो, चैट, दस्तावेज़ और 2FA कोड सुरक्षित करें।",
                "disclaimer": "सर्विस सेंटर पर फ़ोन रीसेट हो सकता है; इसलिए पहले बैकअप अनिवार्य रूप से लें।",
                "prerequisites_json": ["स्थिर Wi-Fi और पर्याप्त स्टोरेज स्पेस"],
                "warnings_json": ["रीसेट से पहले 2FA ऑथेंटिकेटर बैकअप कोड अवश्य सहेजें।"],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "Google Backup चलाएं",
                        "instruction": "Settings > Google > Backup में जाकर Back up now पर टैप करें।",
                        "android_settings_action": "android.settings.BACKUP_AND_RESET_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "दस्तावेज़ और 2FA कोड सहेजें",
                        "instruction": "Downloads और WhatsApp बैकअप को किसी सुरक्षित स्थान पर कॉपी करें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
    {
        "slug": "privacy-and-otp-scam-protection",
        "platform": "privacy",
        "category_slug": "privacy-security",
        "category_name": "Privacy & Security",
        "title": "Protect Yourself from Fake Recovery Apps & OTP Scams",
        "summary": (
            "Recognize screen-sharing scams, malicious APK installers, and OTP fraud on Android."
        ),
        "disclaimer": (
            "Neither TechHub+, Google, WhatsApp, nor any bank ever requests your OTP, UPI PIN, "
            "or remote screen-sharing app for data or account recovery."
        ),
        "difficulty": "beginner",
        "estimated_read_minutes": 4,
        "is_featured": False,
        "android_min_sdk": 26,
        "sort_order": 8,
        "prerequisites_json": ["Enable Google Play Protect on your device"],
        "warnings_json": [
            "Never install APK files sent over WhatsApp or Telegram for recovery.",
            "Never share UPI PINs or screen-sharing codes with support callers.",
        ],
        "related_slugs_json": [
            "google-account-official-recovery",
            "whatsapp-google-drive-restore",
        ],
        "steps_json": [
            {
                "step_number": 1,
                "title": "Verify Google Play Protect & App Permissions",
                "instruction": (
                    "Open Android Settings > Security & privacy > App security and confirm Play "
                    "Protect scanning is active; revoke Accessibility or Device Admin access from "
                    "unfamiliar apps."
                ),
                "android_settings_action": "android.settings.SECURITY_SETTINGS",
            },
            {
                "step_number": 2,
                "title": "Use Official Two-Step Verification",
                "instruction": (
                    "Enable Two-Step Verification PIN inside WhatsApp and Google Security settings "
                    "so stolen SIMs or OTP messages alone cannot hijack accounts."
                ),
                "android_settings_action": None,
            },
        ],
        "translations_json": {
            "bn": {
                "category_name": "গোপনীয়তা ও নিরাপত্তা",
                "title": "ভুয়া রিকভারি অ্যাপ ও OTP প্রতারণা থেকে সুরক্ষিত থাকুন",
                "summary": "ক্ষতিকর APK, স্ক্রিন-শেয়ারিং স্ক্যাম ও OTP প্রতারণা চিনুন।",
                "disclaimer": (
                    "TechHub+, Google, WhatsApp বা কোনো ব্যাংক কখনোই আপনার OTP বা UPI পিন চায় না।"
                ),
                "prerequisites_json": ["ডিভাইসে Google Play Protect চালু রাখুন"],
                "warnings_json": [
                    "চ্যাট থেকে পাঠানো কোনো APK ফাইল ইনস্টল করবেন না।",
                    "অপরিচিত কলারের সাথে স্ক্রিন শেয়ার বা OTP দেবেন না।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "সিকিউরিটি সেটিংস ও পারমিশন দেখুন",
                        "instruction": (
                            "Settings > Security থেকে Play Protect ও সন্দেহজনক অ্যাপ "
                            "পারমিশন দেখুন।"
                        ),
                        "android_settings_action": "android.settings.SECURITY_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "Two-Step Verification চালু করুন",
                        "instruction": "WhatsApp ও Google অ্যাকাউন্টে 2FA পিন সেট করুন।",
                        "android_settings_action": None,
                    },
                ],
            },
            "hi": {
                "category_name": "गोपनीयता और सुरक्षा",
                "title": "फ़र्ज़ी रिकवरी ऐप्स और OTP धोखाधड़ी से बचें",
                "summary": "Android पर खतरनाक APK, स्क्रीन-शेयरिंग घोटालों और OTP फ्रॉड को पहचानें।",
                "disclaimer": (
                    "TechHub+, Google, WhatsApp या कोई भी बैंक कभी भी आपका OTP, UPI पिन या "
                    "स्क्रीन-शेयरिंग कोड नहीं मांगता।"
                ),
                "prerequisites_json": ["फ़ोन में Google Play Protect चालू रखें"],
                "warnings_json": [
                    "मैसेज से भेजी गई अनजान APK फ़ाइलें इंस्टॉल न करें।",
                    "किसी भी कॉलर को OTP या स्क्रीन शेयर न करें।",
                ],
                "steps_json": [
                    {
                        "step_number": 1,
                        "title": "सुरक्षा सेटिंग्स और अनुमतियां जांचें",
                        "instruction": "Settings > Security में जाकर Play Protect और ऐप अनुमतियां देखें।",
                        "android_settings_action": "android.settings.SECURITY_SETTINGS",
                    },
                    {
                        "step_number": 2,
                        "title": "टू-स्टेप वेरिफिकेशन चालू करें",
                        "instruction": "WhatsApp और Google खाते में 2-Step Verification पिन जोड़ें।",
                        "android_settings_action": None,
                    },
                ],
            },
        },
    },
]


async def seed_multilingual_guides(db: AsyncSession) -> tuple[int, int]:
    """Insert or enrich all 8 recovery guides idempotently. Returns (inserted, updated)."""
    inserted = 0
    updated = 0
    for item in SEED_GUIDES:
        existing = (
            await db.execute(select(RecoveryGuide).where(RecoveryGuide.slug == item["slug"]))
        ).scalar_one_or_none()
        if existing is None:
            db.add(RecoveryGuide(**item))
            inserted += 1
        else:
            changed = False
            for field, value in item.items():
                if getattr(existing, field) != value:
                    setattr(existing, field, value)
                    changed = True
            if changed:
                updated += 1
    return inserted, updated
