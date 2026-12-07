import XCTest
@testable import проекта_моя_ферма_любимая

// Если Xcode не находит модуль, замените имя в @testable import
// на название таргета игры (пробелы заменяются на «_»).

final class GameStateTests: XCTestCase {

    var state: GameState!

    override func setUp() {
        super.setUp()
        if let id = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: id)
        }
        state = GameState()
    }

    override func tearDown() {
        if let id = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: id)
        }
        state = nil
        super.tearDown()
    }

    // MARK: Деньги

    func testSpendFailsWhenNotEnoughCoins() {
        state.coins = 10
        XCTAssertFalse(state.spend(20))
        XCTAssertEqual(state.coins, 10)
    }

    func testSpendSucceeds() {
        state.coins = 100
        XCTAssertTrue(state.spend(30))
        XCTAssertEqual(state.coins, 70)
    }

    // MARK: Продажа

    func testQuickSellNotEnoughReturnsZero() {
        state.inventory[.wheat] = 1
        XCTAssertEqual(state.quickSell(.wheat, quantity: 2), 0)
        XCTAssertEqual(state.count(.wheat), 1)
    }

    func testQuickSellInvalidQuantity() {
        state.inventory[.wheat] = 5
        XCTAssertEqual(state.quickSell(.wheat, quantity: 0), 0)
        XCTAssertEqual(state.quickSell(.wheat, quantity: -3), 0)
    }

    func testQuickSellSuccess() {
        state.coins = 0
        state.inventory[.wheat] = 3
        let expected = 2 * state.quickSellUnitPrice(.wheat)
        XCTAssertEqual(state.quickSell(.wheat, quantity: 2), expected)
        XCTAssertEqual(state.count(.wheat), 1)
        XCTAssertEqual(state.coins, expected)
    }

    func testCoalCannotBeSold() {
        state.inventory[.coal] = 5
        XCTAssertEqual(state.quickSell(.coal, quantity: 1), 0)
        XCTAssertEqual(state.count(.coal), 5)
    }

    func testSellAllSkipsCoal() {
        state.coins = 0
        for item in Item.allCases { state.inventory[item] = 0 }
        state.inventory[.egg] = 2
        state.inventory[.coal] = 4
        state.sellAll()
        XCTAssertGreaterThan(state.coins, 0)
        XCTAssertEqual(state.count(.egg), 0)
        XCTAssertEqual(state.count(.coal), 4)
    }

    // MARK: Улучшения

    func testUpgradeStopsAtMaxLevel() {
        state.coins = 100_000_000
        for _ in 0..<20 { state.buy(.market) }
        XCTAssertEqual(state.level(.market), Upgrade.market.maxLevel)
    }

    func testUpgradeNotBoughtWithoutMoney() {
        state.coins = 0
        state.buy(.fertilizer)
        XCTAssertEqual(state.level(.fertilizer), 0)
    }

    // MARK: Пекарня

    func testBakeryUpgradeLimit() {
        state.coins = 100_000_000
        state.bakeryLevel = 1
        state.upgradeBakery()
        state.upgradeBakery()
        state.upgradeBakery()
        XCTAssertEqual(state.bakeryLevel, 3)
        XCTAssertNil(state.bakeryUpgradeCost)
    }

    func testQueueBakeConsumesIngredients() {
        state.inventory[.wheat] = Balance.breadWheat
        state.inventory[.coal] = Balance.coalPerBatch
        state.bakeQueue = 0
        XCTAssertTrue(state.canBake)
        state.queueBake()
        XCTAssertEqual(state.bakeQueue, 1)
        XCTAssertEqual(state.count(.wheat), 0)
        XCTAssertEqual(state.count(.coal), 0)
    }

    func testQueueBakeWithoutIngredientsDoesNothing() {
        state.inventory[.wheat] = 0
        state.inventory[.coal] = 0
        state.queueBake()
        XCTAssertEqual(state.bakeQueue, 0)
    }

    // MARK: Пироги

    func testPieConsumesIngredients() {
        state.pieQueue = 0
        state.inventory[.wheat] = 2
        state.inventory[.milk] = 1
        state.inventory[.egg] = 1
        state.inventory[.coal] = 1
        XCTAssertTrue(state.canBakePie)
        state.startPie()
        XCTAssertEqual(state.pieQueue, 1)
        XCTAssertEqual(state.count(.wheat), 0)
        XCTAssertEqual(state.count(.milk), 0)
        XCTAssertEqual(state.count(.egg), 0)
        XCTAssertEqual(state.count(.coal), 0)
    }

    func testPieNotStartedWithoutEgg() {
        state.inventory[.wheat] = 2
        state.inventory[.milk] = 1
        state.inventory[.egg] = 0
        state.inventory[.coal] = 1
        XCTAssertFalse(state.canBakePie)
    }

    // MARK: Сыроварня

    func testCheesePriceIsFiveMilk() {
        XCTAssertEqual(Item.cheese.price, Item.milk.price * 5)
    }

    func testCannotQueueCheeseWithoutDairy() {
        state.dairyLevel = 0
        state.inventory[.milk] = 10
        XCTAssertFalse(state.canQueueCheese)
    }

    func testQueueCheeseUsesThreeMilk() {
        state.dairyLevel = 1
        state.dairyQueue = 0
        state.dairyReady = 0
        state.inventory[.milk] = 3
        state.queueCheese()
        XCTAssertEqual(state.dairyQueue, 1)
        XCTAssertEqual(state.count(.milk), 0)
    }

    func testDairyCapacityLimit() {
        state.dairyLevel = 1
        state.dairyQueue = 1
        state.inventory[.milk] = 9
        XCTAssertFalse(state.canQueueCheese)
    }

    func testDairyUpgradeStopsAtLevelThree() {
        state.coins = 100_000_000
        state.dairyLevel = 0
        for _ in 0..<6 { state.buyOrUpgradeDairy() }
        XCTAssertEqual(state.dairyLevel, 3)
        XCTAssertNil(state.dairyNextCost)
    }

    func testDairyWorkerRequiresLevelTwo() {
        state.coins = 100_000
        state.dairyLevel = 1
        state.dairyWorkerHired = false
        XCTAssertFalse(state.canHireDairyWorker)
        state.dairyLevel = 2
        XCTAssertTrue(state.canHireDairyWorker)
    }

    // MARK: Животные

    func testSlaughterGivesMeat() {
        state.animals[.chicken] = 2
        state.inventory[.chickenMeat] = 0
        state.slaughter(.chicken)
        XCTAssertEqual(state.animalCount(.chicken), 1)
        XCTAssertEqual(state.count(.chickenMeat), 2)
    }

    func testSlaughterWithoutAnimalsDoesNothing() {
        state.animals[.cow] = 0
        state.slaughter(.cow)
        XCTAssertEqual(state.count(.beef), 0)
    }

    func testCannotBuyAnimalWithoutPen() {
        state.coins = 100_000
        state.penUnlocked = []
        state.animals[.cow] = 0
        state.buyAnimal(.cow)
        XCTAssertEqual(state.animalCount(.cow), 0)
    }

    // MARK: Садовник

    func testGardenerDoesNotPlantWhenDisabled() {
        state.gardenerAutoPlant = false
        state.coins = 10_000
        XCTAssertFalse(state.canGardenerPlant(.wheat))
    }

    func testGardenerKeepsReserve() {
        state.gardenerAutoPlant = true
        state.gardenerReserve = 100
        state.coins = 100
        XCTAssertFalse(state.canGardenerPlant(.wheat))
        state.coins = 100 + Crop.wheat.seedCost
        XCTAssertTrue(state.payForGardenerPlanting(.wheat))
        XCTAssertEqual(state.coins, 100)
    }

    // MARK: Сохранение

    func testSaveAndLoadCoins() {
        state.coins = 12345
        state.dairyLevel = 2
        state.save()
        let loaded = GameState()
        XCTAssertEqual(loaded.coins, 12345)
        XCTAssertEqual(loaded.dairyLevel, 2)
    }
}
