# CubicLauncher iOS

Оптимизированный порт **Minecraft: Java Edition** лаунчера для iOS / iPadOS в фирменном тёмном стиле **CubicLauncher PC** (`#0A0A0A` / `#111113` / `#18181A`), собранный на базе проверенного нативного движка **Amethyst-iOS (PojavLauncher iOS)** с полной поддержкой **JIT** (StikDebug, SideStore, AltStore, TrollStore, iOS 14 — iOS 26).

---

## Что сделано и оптимизировано

### 1. Внешний вид CubicLauncher PC
- Фирменная обсидиановая палитра CubicLauncher PC (`#0A0A0A` фон, `#111113` боковая панель и карточки, `#18181A` активный элемент, `#F4F4F5` текст, контрастная кнопка **Играть**, `#22C55E` статус JIT).
- Встроенная оффлайн-панель **Cubic Dashboard** с живым отображением модели устройства, ядер CPU, объёма ОЗУ / JVM Heap, статуса JIT, рендерера и активных оптимизаций.
- Полная русская и английская локализация новых настроек.
- Отдельный Bundle ID (`dev.cubiclauncher.ios`) — можно устанавливать рядом с обычным Amethyst без конфликта.

### 2. Максимальная оптимизация под iOS (Apple Silicon ARM64)
- **Cubic Turbo JVM (`java.cubic_turbo_gc`, вкл. по умолчанию):**
  - Настроенный **G1GC** с короткими паузами (`MaxGCPauseMillis=35`, `G1HeapRegionSize=4M`, динамический расчёт `ParallelGCThreads` и `ConcGCThreads` по количеству ядер Apple Silicon).
  - `-XX:+PerfDisableSharedMem` (убирает микрофризы от записи `hsperfdata` во флеш-память iOS).
  - `-XX:+UseStringDeduplication` на Java 17/21/25 (экономия 10–15% ОЗУ на сборках с модами).
  - `-Dorg.lwjgl.util.NoChecks=true` (ускорение вызовов рендера LWJGL на ARM64).
  - Быстрый графический путь (`LIBGL_NOERROR=1`, `LIBGL_BATCH=1`, `LIBGL_FASTEX=1`, `MG_ENABLE_NOERROR=1`).
- **Cubic Авто-оптимизация графики (`video.cubic_auto_optimize`, вкл. по умолчанию):**
  - Для новых профилей автоматически выставляет высокопроизводительный `options.txt` под объём ОЗУ устройства (`renderDistance` 4/6, `graphicsMode:0`, `enableVsync:false`, `maxFps:260`, отключены тени сущностей и облака).
  - Исправлен баг с мутабельностью `lineList` в `MinecraftOptionUtils.m` и опечатка `controll.hardware_hide` в `SurfaceViewController.m`.
- **Графика и дисплей:**
  - Оптимизация `CAMetalLayer` (`presentsWithTransaction = NO`, `allowsNextDrawableTimeout = YES`, `opaque = YES`) для минимальной задержки кадров.
  - Динамическая поддержка ProMotion (120 Гц) через `CADisplayLink`.
  - Автоматический масштаб разрешения **80%** на 3x Retina OLED-экранах (экономит ~36% нагрузки на GPU без заметной потери чёткости; можно вернуть на 100% в настройках).
- **Сборка Release `-O3`:** нативный C/Obj-C мост компилируется с `-O3 -fomit-frame-pointer`.

---

## Как получить готовый `.ipa` (работающий с JIT)

Поскольку сборка нативного `.ipa` требует macOS и iOS SDK, в проекте уже настроен бесплатный автоматический **GitHub Actions** (`.github/workflows/build-cubic-ios.yml`) на облачном `macos-15`:

1. Создайте новый репозиторий на [GitHub](https://github.com/new) (например, `cubic-launcher-ios`).
2. Залейте папку этого проекта в ваш репозиторий:
   ```bash
   git remote set-url origin https://github.com/<ВАШ_НИК>/cubic-launcher-ios.git
   git add -A
   git commit -m "CubicLauncher iOS: theme, Turbo GC, Metal & CI build"
   git push -u origin main
   ```
3. Откройте вкладку **Actions** в вашем репозитории на GitHub и дождитесь окончания сборки **Build CubicLauncher iOS (.ipa / .tipa)** (~10–15 минут).
4. Скачайте готовый артефакт внизу страницы сборки:
   - **`CubicLauncher-iOS-IPA`** (`CubicLauncher-1.0-ios.ipa`) — для установки через **iloader / SideStore / AltStore** (включает встроенные JRE 8, 17, 21, 25).
   - **`CubicLauncher-iOS-TrollStore-TIPA`** (`CubicLauncher-1.0-ios-trollstore.tipa`) — для **TrollStore** (нативный JIT без ПК).
   - **`Slimmed`** версии — облегчённые (без встроенных JRE, их можно скачать позже).

---

## Как запускать с JIT на iPhone / iPad

- **iOS 17.4 — iOS 26 (iloader / SideStore / AltStore):**
  1. Установите `.ipa` через `iloader` / SideStore.
  2. Установите **StikDebug** (или **SideJITServer**).
  3. При нажатии **«Играть»** в CubicLauncher он автоматически передаст запрос в StikDebug (`stikjit://enable-jit?...` + `UniversalJIT26.js` на iOS 26) и запустит игру с активным JIT.
- **TrollStore (iOS 14.0 — 17.0):**
  1. Установите `.tipa` через TrollStore.
  2. В настройках TrollStore включите **URL Scheme**. JIT активируется автоматически при каждом запуске.

### Совет для максимального FPS
Создайте профиль **Fabric** прямо в разделе **Профили → «+»** и поставьте моды оптимизации:
- **Sodium** + **Lithium** + **ImmediatelyFast** + **FerriteCore** + **Entity Culling**

---

## Лицензия
Основано на [AngelAuraMC/Amethyst-iOS](https://github.com/AngelAuraMC/Amethyst-iOS) (GPLv3) и вдохновлено дизайном [CubicLauncher](https://github.com/CubicLauncherDevs/CubicLauncher) (GPLv3).
