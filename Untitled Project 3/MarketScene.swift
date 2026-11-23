import SpriteKit
import UIKit

extension GameScene {

    // MARK: - Прилавок

    func buildMarket() {
        let root = SKNode()

        root.position = marketPos
        root.zPosition = -(marketPos.y - 40) / 10

        let ground = ellipse(
            240,
            150,
            UIColor(
                red: 0.86,
                green: 0.78,
                blue: 0.58,
                alpha: 1
            ),
            line: 2
        )

        ground.position = CGPoint(x: 0, y: -30)
        root.addChild(ground)

        for x in [CGFloat(-65), CGFloat(65)] {
            let leg = rect(
                12,
                42,
                UIColor(
                    red: 0.43,
                    green: 0.28,
                    blue: 0.16,
                    alpha: 1
                ),
                r: 2
            )

            leg.position = CGPoint(x: x, y: -18)
            root.addChild(leg)
        }

        let tabletop = rect(
            180,
            54,
            UIColor(
                red: 0.70,
                green: 0.48,
                blue: 0.27,
                alpha: 1
            ),
            r: 7
        )

        tabletop.position = CGPoint(x: 0, y: 12)
        tabletop.zPosition = 1
        root.addChild(tabletop)

        for x in [CGFloat(-48), CGFloat(0), CGFloat(48)] {
            let box = rect(
                36,
                25,
                UIColor(
                    red: 0.86,
                    green: 0.67,
                    blue: 0.39,
                    alpha: 1
                ),
                r: 3
            )

            box.position = CGPoint(x: x, y: 20)
            box.zPosition = 2
            root.addChild(box)
        }

        let label = SKLabelNode(text: "Прилавок")

        label.fontName = "AvenirNext-Heavy"
        label.fontSize = 24
        label.fontColor = .white
        label.position = CGPoint(x: 0, y: 78)
        label.zPosition = 4

        root.addChild(label)
        addChild(root)

        buildCustomerRoad()
    }

    // MARK: - Дорога покупателя

    private func customerRoute() -> [CGPoint] {
        [
            CGPoint(
                x: worldSize.width - 100,
                y: marketPos.y - 200
            ),

            CGPoint(
                x: marketPos.x,
                y: marketPos.y - 200
            ),

            CGPoint(
                x: marketPos.x,
                y: marketPos.y - 80
            )
        ]
    }

    private func buildCustomerRoad() {
        let points = customerRoute()

        let path = CGMutablePath()
        path.move(to: points[0])

        for point in points.dropFirst() {
            path.addLine(to: point)
        }

        let road = SKShapeNode(path: path)

        road.strokeColor = UIColor(
            red: 0.85,
            green: 0.77,
            blue: 0.54,
            alpha: 1
        )

        road.lineWidth = 32
        road.lineCap = .round
        road.lineJoin = .round
        road.zPosition = -965

        addChild(road)
    }

    // MARK: - Покупатель

    func updateMarketCustomer() {
        let market = MarketState.shared
        market.update()

        if market.phase == .pause {
            childNode(
                withName: "marketCustomer"
            )?.removeFromParent()

            return
        }

        let customer: SKNode

        if let existing = childNode(
            withName: "marketCustomer"
        ) {
            customer = existing
        } else {
            customer = makeMarketCustomer()
            customer.name = "marketCustomer"

            addChild(customer)
        }

        let route = customerRoute()

        let target: CGPoint

        switch market.phase {
        case .approaching:
            target = pointAlongRoute(
                route,
                progress: market.phaseProgress
            )

        case .waiting:
            target = route[route.count - 1]

        case .leaving:
            target = pointAlongRoute(
                route,
                progress: 1 - market.phaseProgress
            )

        case .pause:
            return
        }

        let dx = target.x - customer.position.x

        customer.position = target
        customer.zPosition = -target.y / 10

        let walking =
            market.phase == .approaching
            || market.phase == .leaving

        if let flip = customer.childNode(withName: "flip") {
            if walking {
                if abs(dx) > 0.01 {
                    flip.xScale = dx > 0 ? 1 : -1
                }

                if flip.action(forKey: "customerWalk") == nil {
                    flip.run(
                        .repeatForever(
                            .sequence([
                                .moveBy(
                                    x: 0,
                                    y: 4,
                                    duration: 0.15
                                ),

                                .moveBy(
                                    x: 0,
                                    y: -4,
                                    duration: 0.15
                                )
                            ])
                        ),
                        withKey: "customerWalk"
                    )
                }
            } else {
                flip.removeAction(forKey: "customerWalk")
                flip.position = .zero
            }
        }

        if let bubble = customer.childNode(
            withName: "customerBubble"
        ) as? SKLabelNode {

            if market.phase == .leaving {
                bubble.text = market.angry
                    ? "Слишком дорого или долго!"
                    : "До свидания!"
            } else if let order = market.order {
                var orderText = ""

                for (index, item) in order.items.enumerated() {
                    let quantity = order.quantities[index]

                    if !orderText.isEmpty {
                        orderText += "\n"
                    }

                    orderText += "\(item.emoji) × \(quantity)"
                }

                bubble.text = orderText
            }
        }
    }

    private func makeMarketCustomer() -> SKNode {
        let root = SKNode()

        // Начальное положение у входа на дорогу.
        root.position = customerRoute()[0]

        let outline = UIColor(
            red: 0.24,
            green: 0.18,
            blue: 0.14,
            alpha: 1
        )

        let jacketColors: [UIColor] = [
            UIColor(red: 0.30, green: 0.51, blue: 0.72, alpha: 1),
            UIColor(red: 0.72, green: 0.35, blue: 0.29, alpha: 1),
            UIColor(red: 0.43, green: 0.59, blue: 0.35, alpha: 1),
            UIColor(red: 0.63, green: 0.43, blue: 0.66, alpha: 1),
            UIColor(red: 0.85, green: 0.63, blue: 0.29, alpha: 1)
        ]

        let skinColors: [UIColor] = [
            UIColor(red: 0.97, green: 0.80, blue: 0.65, alpha: 1),
            UIColor(red: 0.82, green: 0.60, blue: 0.43, alpha: 1),
            UIColor(red: 0.58, green: 0.39, blue: 0.28, alpha: 1)
        ]

        let hairColors: [UIColor] = [
            UIColor(red: 0.24, green: 0.17, blue: 0.12, alpha: 1),
            UIColor(red: 0.55, green: 0.33, blue: 0.17, alpha: 1),
            UIColor(red: 0.84, green: 0.68, blue: 0.37, alpha: 1),
            UIColor(red: 0.53, green: 0.53, blue: 0.51, alpha: 1)
        ]

        let jacket = jacketColors.randomElement() ?? .systemBlue
        let skin = skinColors.randomElement() ?? .systemOrange
        let hair = hairColors.randomElement() ?? .brown

        let trousers = UIColor(
            red: 0.24,
            green: 0.29,
            blue: 0.35,
            alpha: 1
        )

        func roundedPart(
            width: CGFloat,
            height: CGFloat,
            radius: CGFloat,
            color: UIColor,
            x: CGFloat,
            y: CGFloat,
            z: CGFloat
        ) -> SKShapeNode {
            let node = SKShapeNode(
                rectOf: CGSize(width: width, height: height),
                cornerRadius: radius
            )

            node.fillColor = color
            node.strokeColor = outline
            node.lineWidth = 1.5
            node.position = CGPoint(x: x, y: y)
            node.zPosition = z

            return node
        }

        // Тень остаётся на земле, пока персонаж подпрыгивает.
        let shadow = SKShapeNode(
            ellipseOf: CGSize(width: 36, height: 11)
        )
        shadow.fillColor = UIColor.black.withAlphaComponent(0.16)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -20)
        shadow.zPosition = -1
        root.addChild(shadow)

        // Этот узел нужен существующей анимации и повороту.
        let flip = SKNode()
        flip.name = "flip"
        root.addChild(flip)

        // Ноги и обувь.
        for x: CGFloat in [-6, 6] {
            flip.addChild(
                roundedPart(
                    width: 9, height: 15, radius: 3,
                    color: trousers,
                    x: x, y: -11, z: 0
                )
            )

            flip.addChild(
                roundedPart(
                    width: 12, height: 6, radius: 2,
                    color: outline,
                    x: x + 1, y: -19, z: 1
                )
            )
        }

        // Рукава.
        for x: CGFloat in [-15, 15] {
            let sleeve = roundedPart(
                width: 9, height: 20, radius: 4,
                color: jacket,
                x: x, y: 2, z: 1
            )
            sleeve.zRotation = x < 0 ? -0.12 : 0.12
            flip.addChild(sleeve)

            flip.addChild(
                roundedPart(
                    width: 7, height: 8, radius: 3,
                    color: skin,
                    x: x, y: -9, z: 3
                )
            )
        }

        // Куртка.
        flip.addChild(
            roundedPart(
                width: 25, height: 28, radius: 7,
                color: jacket,
                x: 0, y: 2, z: 2
            )
        )

        let seam = SKShapeNode(
            rectOf: CGSize(width: 1.5, height: 22)
        )
        seam.fillColor = outline.withAlphaComponent(0.45)
        seam.strokeColor = .clear
        seam.position = CGPoint(x: 0, y: 1)
        seam.zPosition = 3
        flip.addChild(seam)

        // Шея.
        flip.addChild(
            roundedPart(
                width: 9, height: 8, radius: 3,
                color: skin,
                x: 0, y: 18, z: 3
            )
        )

        // Голова и уши.
        for x: CGFloat in [-11, 11] {
            flip.addChild(
                roundedPart(
                    width: 6, height: 8, radius: 3,
                    color: skin,
                    x: x, y: 29, z: 3
                )
            )
        }

        flip.addChild(
            roundedPart(
                width: 23, height: 25, radius: 10,
                color: skin,
                x: 0, y: 30, z: 4
            )
        )

        // Волосы.
        flip.addChild(
            roundedPart(
                width: 25, height: 11, radius: 5,
                color: hair,
                x: 0, y: 40, z: 5
            )
        )

        flip.addChild(
            roundedPart(
                width: 8, height: 12, radius: 3,
                color: hair,
                x: -9, y: 35, z: 5
            )
        )

        // Глаза.
        for x: CGFloat in [-4, 5] {
            let eye = SKShapeNode(circleOfRadius: 1.3)
            eye.fillColor = outline
            eye.strokeColor = .clear
            eye.position = CGPoint(x: x, y: 30)
            eye.zPosition = 6
            flip.addChild(eye)
        }

        // Улыбка.
        let smilePath = CGMutablePath()
        smilePath.move(to: CGPoint(x: -3, y: 25))
        smilePath.addQuadCurve(
            to: CGPoint(x: 4, y: 25),
            control: CGPoint(x: 0.5, y: 21)
        )

        let smile = SKShapeNode(path: smilePath)
        smile.strokeColor = outline
        smile.lineWidth = 1.2
        smile.lineCap = .round
        smile.zPosition = 6
        flip.addChild(smile)

        // Сумка для покупок.
        let bagColor = UIColor(
            red: 0.77,
            green: 0.58,
            blue: 0.34,
            alpha: 1
        )

        let handlePath = CGMutablePath()
        handlePath.move(to: CGPoint(x: 17, y: -8))
        handlePath.addQuadCurve(
            to: CGPoint(x: 25, y: -8),
            control: CGPoint(x: 21, y: 4)
        )

        let handle = SKShapeNode(path: handlePath)
        handle.strokeColor = outline
        handle.lineWidth = 2
        handle.zPosition = 4
        flip.addChild(handle)

        flip.addChild(
            roundedPart(
                width: 17, height: 19, radius: 3,
                color: bagColor,
                x: 21, y: -16, z: 5
            )
        )

        // Заказ не зеркалится вместе с персонажем.
        let bubble = SKLabelNode()
        bubble.name = "customerBubble"
        bubble.fontName = "AvenirNext-Heavy"
        bubble.fontSize = 18
        bubble.fontColor = ink
        bubble.numberOfLines = 0
        bubble.preferredMaxLayoutWidth = 180
        bubble.horizontalAlignmentMode = .center
        bubble.verticalAlignmentMode = .bottom
        bubble.position = CGPoint(x: 0, y: 57)
        bubble.zPosition = 10
        root.addChild(bubble)

        return root
    }
    

    // MARK: - Движение по ломаной дороге

    private func pointAlongRoute(
        _ points: [CGPoint],
        progress: Double
    ) -> CGPoint {
        guard points.count >= 2 else {
            return points.first ?? .zero
        }

        var lengths: [CGFloat] = []
        var totalLength: CGFloat = 0

        for index in 0..<(points.count - 1) {
            let length = hypot(
                points[index + 1].x - points[index].x,
                points[index + 1].y - points[index].y
            )

            lengths.append(length)
            totalLength += length
        }

        var remaining =
            totalLength * CGFloat(min(1, max(0, progress)))

        for index in 0..<lengths.count {
            let length = lengths[index]

            if remaining <= length {
                let fraction = length > 0
                    ? remaining / length
                    : 0

                let start = points[index]
                let end = points[index + 1]

                return CGPoint(
                    x: start.x + (end.x - start.x) * fraction,
                    y: start.y + (end.y - start.y) * fraction
                )
            }

            remaining -= length
        }

        return points[points.count - 1]
    }
}
