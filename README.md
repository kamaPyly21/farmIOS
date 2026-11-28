# Моя ферма

Игра для iPhone на Swift (SwiftUI и SpriteKit): выращивай культуры, разводи животных, готовь хлеб, пироги и сыр, торгуйся с покупателями.


## Проблема и пользователь
Простая экономическая игра для тех, кто любит спокойные симуляторы фермы. Цель проекта: законченный продукт с логикой, интерфейсом, сохранением и тестами.

## Функции MVP

1. **Главная функция:** выращивание культур на грядках (пшеница, морковь, капуста) и продажа урожая за монеты.
2. **Животные:** покупка загонов и животных, сбор продукции (яйца, шерсть, молоко).
3. **Производство:** пекарня (хлеб, пироги) и сыроварня (сыр) с очередью и таймерами.
4. **Торговля:** быстрая продажа товаров и рынок, где покупатели делают заказы, а игрок торгуется.
5. **Дополнительно:** шахта для добычи угля, улучшения, наёмные работники, задания, автосохранение.

## Пользовательский сценарий
1. Посадить культуру и собрать урожай.
2. Купить загон и животных.
3. Приготовить хлеб, пирог или сыр.
4. Продать товары быстро или через рынок.
5. Купить улучшения и расширить ферму.

## Технологии
- Swift, SwiftUI (интерфейс), SpriteKit (игровая сцена), Combine.
- Сохранение: `UserDefaults`.
- Тесты: XCTest.
- Внешних библиотек нет.

## Запуск
1. Открой `Untitled Project 3.xcodeproj` в Xcode.
2. Выбери симулятор или iPhone.
3. Нажми `⌘R`.
4. Для запуска на телефоне выбери свою команду в Signing & Capabilities.

## Тесты
Нажми `⌘U`. Проверяются траты, продажа, улучшения, пекарня, пироги, сыроварня, животные, садовник и сохранение.

## Структура
- `GameState.swift`: состояние игры, производство, сохранение.
- `MarketState.swift`, `MarketView.swift`: рынок и торг.
- `MarketScene.swift`: сцена, покупатели и работники.
- `DairyView.swift`: экран сыроварни.
- `Untitled Project 3UntTests`: Unit-тесты.

## Обработка ошибок
Покупки и производство защищены проверками: нельзя уйти в минус, превысить уровень улучшения или вместимость, продать больше, чем есть на складе.

## Известные ограничения
- Только iOS.
- Сохранение локальное.
- каждые 7 дней надо переустанавливать(правила Apple).

## Скриншоты
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 11 25" src="https://github.com/user-attachments/assets/5c51c127-9e92-4982-9ebb-6e66837b3e5d" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 11 19" src="https://github.com/user-attachments/assets/a72c914f-9fd4-4710-9f7f-3a009719cad4" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 11 10" src="https://github.com/user-attachments/assets/e5c29549-0c3c-471d-91ba-30ef67aa87b6" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 10 59" src="https://github.com/user-attachments/assets/a30f6659-d73d-421f-aecc-c97da2368e95" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 10 54" src="https://github.com/user-attachments/assets/48e4ea86-1698-4b8d-81bd-ad5e35d29778" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 10 50" src="https://github.com/user-attachments/assets/bd2bb1c9-eb3e-4cac-84cc-2f52e183a94c" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 11 35" src="https://github.com/user-attachments/assets/853a5aaa-0d73-4e7b-95e8-8ff54da5ec77" />
<img width="1290" height="2796" alt="Screenshot iPhone 15 Pro Max 28 11 2026 at 14 11 29" src="https://github.com/user-attachments/assets/983aeb57-277d-49ad-a1a2-83acff9ebfb7" />


## Репозиторий
https://github.com/kamaPyly21/farmIOS
