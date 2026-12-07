# UpGiw Native Telegram-iOS SkinChanger Kit

Нативный патч-кит для официального **Telegram-iOS** (чистый Swift, без WebView и без оверлеев) + автосборка готового `.ipa` на бесплатных серверах GitHub Actions (`macos-15` + Xcode).

## Что добавляется прямо в сам Telegram
- **Отдельная нативная кнопка `💎 Скинченджер`** в самом низу твоего Профиля / Настроек (`PeerInfoScreen`).
- **Смена номера на `+888`** (ручной ввод + генератор случайных `+888`) прямо в заголовке твоего профиля и настроек Telegram.
- **Верификация Major ★**, **Telegram Verified ✓**, **Telegram Premium ✦** и смена имени / `@username`.
- **Подарки, фоны, узоры и крафт**: создание подарков (Модель / Фон / Узор), объединение 2 подарков в редкий (крафт) и копирование чужих подарков по ссылке `t.me/nft/...`.
- **Покраска профиля / Gram-карточки** в палитры Telegram (`Sapphire`, `Onyx Black`, `Emerald`, `Amber`, `Ruby` и др.).

## Как собрать настоящий `.ipa` без Mac (3 шага)
1. Получи свои `api_id` и `api_hash` на [my.telegram.org](https://my.telegram.org) (раздел *API development tools*).
2. Создай приватный репозиторий на GitHub и загрузи туда **всё содержимое папки `TelegramSkinChangerKit`** (включая скрытую папку `.github/workflows/build-ipa.yml`, `apply_patches.py` и папку `patches/`).
3. В репозитории открой вкладку **Actions → Build Native Telegram SkinChanger IPA → Run workflow**, введи свой `api_id` и `api_hash` и нажми **Run workflow**.
4. Когда сборка завершится, скачай готовый `UpGiwGram-Native-SkinChanger.ipa` из блока **Artifacts** и установи на iPhone через **Sideloadly / AltStore / SideStore / ESign / TrollStore**.
