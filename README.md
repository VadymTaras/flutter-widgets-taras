# flutter-widgets-taras

Практична робота 5 «Розробка віджетів у Flutter» (дисципліна «Програмування для мобільних платформ»). Студент: Тарас Вадим, група аІк43.

Застосунок показує чотири власні віджети й три екрани навколо них: профіль, кнопка з кількома стилями, анімований лічильник і картка товару зі свайпом, zoom і shimmer. Стан (обране, кошик, користувач) живе в одному `ChangeNotifier`. Платформа: Flutter Web (Chrome). Flutter 3.50, Dart 3.14.

## Запуск

```bash
git clone https://github.com/VadymTaras/flutter-widgets-taras.git
cd flutter-widgets-taras
flutter pub get
flutter run -d chrome          # локально в браузері
flutter test                   # 31 тест
flutter analyze                # No issues found!
flutter build web --release    # збірка в build/web
```

Пакет `material_ui` підключений замість `package:flutter/material.dart`, який у цій версії SDK позначений застарілим; API однаковий.

## Структура

```
lib/
  main.dart                    застосунок, маршрути, AppScope
  screens/                     home, profile, products, showcase
  widgets/                     custom_button, profile_widget, product_card, animated_counter
  models/                      user, product
  utils/                       constants, themes, app_state
test/
  widgets/                     тести кожного власного віджета
  app_state_test.dart          логіка стану
  app_flow_test.dart           наскрізні сценарії (навігація, обране, кошик, профіль)
docs/                          скріншоти, підсумок покриття
```

## Реалізовані віджети

| Віджет | Що вміє |
|---|---|
| `CustomButton` | 4 стилі (`primary`, `secondary`, `danger`, `outline`), іконка, `isLoading` (ігнорує натискання), анімація натискання (масштаб 0,94) |
| `ProfileWidget` | аватар з ініціалами, ім'я, роль, email, кнопка редагування; режим `isCompact`; у контейнері вужчому за 360 px перебудовується в колонку; кольори беруться з `Theme` |
| `AnimatedCounter` | масштаб числа при зміні (`TweenSequence`), плавна зміна кольору на максимумі, «пружинка» на кнопках, плавний індикатор прогресу; значення обмежене 0…`maxValue` |
| `ProductCard` | свайп вліво/вправо перемикає обране (з «сердечком», що спливає), натискання на зображення збільшує його, анімовані кнопки, shimmer-заглушка `ProductCardSkeleton` |

## Екрани

| Головна | Профіль | Товари | Showcase |
|---|---|---|---|
| ![home](docs/home.png) | ![profile](docs/profile.png) | ![products](docs/products.png) | ![showcase](docs/showcase.png) |

Товари на широкому екрані (адаптивна сітка):

![products desktop](docs/products-desktop.png)

Скріншоти зроблені справжнім headless Chrome зі збірки `flutter build web` (темна тема системи). Мінімальна ширина вікна headless Chrome ~500 px, тому «мобільні» знімки такої ширини. Зображення товарів — кольорові плейсхолдери з іконкою, а не фото: застосунок не залежить від мережі. Анімації (свайп, zoom, shimmer, пружинки) на статичних знімках не видно; вони перевіряються віджет-тестами.

## Архітектура

```mermaid
flowchart TB
    subgraph UI["Екрани (lib/screens)"]
        H[HomeScreen]
        P[ProfileScreen]
        PR[ProductsScreen]
        SH[ShowcaseScreen]
    end
    subgraph W["Власні віджети (lib/widgets)"]
        CB[CustomButton]
        PW[ProfileWidget]
        AC[AnimatedCounter]
        PC[ProductCard]
        SK[ProductCardSkeleton]
    end
    subgraph S["Стан (lib/utils/app_state.dart)"]
        AS[AppState: ChangeNotifier]
        SC[AppScope: InheritedNotifier]
    end
    subgraph M["Моделі"]
        U[User]
        PD[Product]
    end
    H --> PW
    P --> PW
    PR --> PC
    PR --> SK
    SH --> CB
    SH --> AC
    SH --> PW
    UI -- читає і змінює --> SC
    SC --> AS
    AS --> U
    AS --> PD
```

## Дерево віджетів головних екранів

```mermaid
flowchart TB
    A[FlutterWidgetsApp] --> B[AppScope]
    B --> C[MaterialApp + routes]
    C --> D["/ : HomeScreen"]
    C --> E["/profile : ProfileScreen"]
    C --> F["/products : ProductsScreen"]
    C --> G["/showcase : ShowcaseScreen"]
    F --> F1[Scaffold]
    F1 --> F2[AppBar: фільтр обраного, Badge з кількістю в кошику]
    F1 --> F3[GridView.builder]
    F3 --> F4[ProductCard x6 або ProductCardSkeleton x6]
    F4 --> F5[GestureDetector: свайп]
    F5 --> F6[Card]
    F6 --> F7["Зображення: GestureDetector + AnimatedScale"]
    F6 --> F8["Рядок: назва, опис, ціна"]
    F6 --> F9[Кнопки: обране, кошик]
```

## Потік стану (обране і кошик)

```mermaid
sequenceDiagram
    participant U as Користувач
    participant C as ProductCard
    participant PS as ProductsScreen
    participant S as AppState
    participant H as HomeScreen
    U->>C: свайп або тап по серцю
    C->>PS: onFavoriteToggle()
    PS->>S: toggleFavorite(product)
    S-->>S: нова копія списку обраного
    S-->>PS: notifyListeners() через AppScope
    PS-->>C: isFavorite = true (перебудова)
    U->>C: тап «у кошик»
    C->>PS: onAddToCart()
    PS->>S: addToCart(product)
    alt уже 9 шт.
        S-->>PS: StateError
        PS-->>U: SnackBar з повідомленням
    else
        S-->>PS: notifyListeners()
        PS-->>U: Badge у AppBar оновлено
    end
    U->>H: назад
    H-->>U: «Обране: 1 · Кошик: 1»
```

Принципи: єдине джерело правди (`AppState`), оновлення без мутацій (кожна зміна створює нову колекцію, зовнішні списки лише для читання), валідація (`updateUser` перевіряє ім'я та email, `addToCart` обмежує кількість), логіка не залежить від віджетів і тестується окремо.

## Контракт даних (mock)

API немає, дані локальні (`lib/utils/constants.dart`). Форма, яку очікують екрани:

```json
{
  "user":    { "name": "string", "email": "string", "role": "string" },
  "product": { "id": "string", "title": "string", "description": "string", "price": 0, "colorSeed": 0 }
}
```

Якщо підключати реальний сервер, достатньо замінити джерело `demoProducts` і `demoUser`; екрани від цього не залежать.

## Тести

`flutter test`: 31 тест, `flutter analyze` без зауважень.

- віджет-тести: рендер, колбеки, стан завантаження, стилі кнопки, межі лічильника, режими профілю й перебудова в колонку, свайп, zoom і shimmer картки;
- логіка стану: обране, кошик, ліміт 9 шт., очищення, валідація профілю;
- наскрізні сценарії: навігація, shimmer → картки, синхронізація обраного й кошика між екранами, редагування профілю з валідацією, перемикання параметрів у showcase.

Покриття ліній у `lib/`: 425 з 438, **97,0 %**, деталі в [docs/coverage.txt](docs/coverage.txt).

## Що не входить у цей репозиторій

Завдання вимагає ще такі артефакти, яких тут немає, бо їх не можна створити з коду:

- дизайн-система у Figma/Sketch і діаграми в Miro/Draw.io (діаграми архітектури, дерева віджетів і потоку стану дано вище в Mermaid);
- відео-демонстрація 2–3 хвилини;
- розгортання (Firebase Hosting, GitHub Pages) і APK: збірка web лежить у `build/web` після `flutter build web`, APK потребує Android-інструментів, яких на цьому комп'ютері немає.

## Труднощі

- Назва `WidgetsApp` збігається з класом самого Flutter, тому кореневий віджет називається `FlutterWidgetsApp`.
- Знак «₴» у вебзбірці відображався порожнім прямокутником (немає у шрифті за замовчуванням), тому ціна показується як «грн».
- Shimmer — це нескінченна анімація, тому в тестах на екрані завантаження замість `pumpAndSettle` використано `pump` із заданою тривалістю.
