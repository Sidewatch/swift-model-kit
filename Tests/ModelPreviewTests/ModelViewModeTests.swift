//
//  ModelViewModeTests.swift
//  ModelPreviewTests
//
//  The four ways the view draws a model, and the box's twelve edges.
//
//  Created by David Sherlock on 12/13/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import SceneKit
import XCTest
@testable import ModelPreview

final class ModelViewModeTests: XCTestCase {
    func testTheBoxHasTwelveEdgesEachAlongOneAxis() {
        let points = ModelBoundsOutline.edges(low: [-1, -2, -3], high: [1, 2, 3])
        XCTAssertEqual(points.count, 24)
        var edges = Set<[Float]>()
        for i in stride(from: 0, to: points.count, by: 2) {
            let a = points[i], b = points[i + 1]
            let moved = (0..<3).filter { a[$0] != b[$0] }
            XCTAssertEqual(moved.count, 1, "edge \(a) → \(b) runs along one axis")
            let ends = [a, b].sorted { ($0.x, $0.y, $0.z) < ($1.x, $1.y, $1.z) }
            edges.insert([ends[0].x, ends[0].y, ends[0].z, ends[1].x, ends[1].y, ends[1].z])
        }
        XCTAssertEqual(edges.count, 12, "twelve different edges")
        let corners = Set(points.map { [$0.x, $0.y, $0.z] })
        XCTAssertEqual(corners.count, 8)
        XCTAssertTrue(corners.allSatisfy { $0.map(abs) == [1, 2, 3] }, "every end is a corner of the box")
    }

    func testEachModeDrawsTheModelItsWay() throws {
        let fixtures = try ModelFixtures(self)
        let model = try ModelLoader.load(contentsOf: fixtures.box("cube.obj", extent: [2, 1, 1]))
        let view = ModelSceneView(frame: NSRect(x: 0, y: 0, width: 200, height: 150))
        view.show(model)
        func fills() -> Set<Int> {
            Set(
                model.scene.rootNode.descendants.filter { $0.name != ModelBoundsOutline.nodeName }
                    .flatMap { $0.geometry?.materials ?? [] }.map { Int($0.fillMode.rawValue) })
        }
        func outlines() -> [SCNNode] { model.scene.rootNode.childNodes { n, _ in n.name == ModelBoundsOutline.nodeName } }
        XCTAssertFalse(fills().isEmpty, "the fixture has materials")

        XCTAssertEqual(view.viewMode, .shaded)
        XCTAssertFalse(view.debugOptions.contains(.showWireframe))
        XCTAssertEqual(fills(), [Int(SCNFillMode.fill.rawValue)])

        view.viewMode = .shadedWireframe
        XCTAssertTrue(view.debugOptions.contains(.showWireframe), "edges over the shading")
        XCTAssertEqual(fills(), [Int(SCNFillMode.fill.rawValue)], "still filled")

        view.viewMode = .wireframe
        XCTAssertFalse(view.debugOptions.contains(.showWireframe))
        XCTAssertEqual(fills(), [Int(SCNFillMode.lines.rawValue)], "edges alone")
        XCTAssertTrue(outlines().isEmpty)

        view.outlineColor = .systemTeal
        view.viewMode = .boundingBox
        XCTAssertEqual(fills(), [Int(SCNFillMode.fill.rawValue)], "filled again")
        let outline = try XCTUnwrap(outlines().first)
        XCTAssertEqual(outlines().count, 1)
        XCTAssertEqual(outline.geometry?.elements.first?.primitiveType, .line)
        XCTAssertEqual(outline.geometry?.elements.first?.primitiveCount, 12)
        XCTAssertEqual(outline.geometry?.materials.first?.diffuse.contents as? NSColor, .systemTeal)
        let (low, high) = outline.boundingBox
        XCTAssertEqual(Double(high.x - low.x), 2, accuracy: 0.001, "the box is the model's")

        view.viewMode = .shadedWireframe
        view.viewMode = .boundingBox
        XCTAssertEqual(outlines().count, 1, "never two boxes")
        view.viewMode = .shaded
        XCTAssertTrue(outlines().isEmpty, "the box goes with its mode")
    }

    func testAModelShownLaterIsDrawnInTheModeAlreadyChosen() throws {
        let fixtures = try ModelFixtures(self)
        let view = ModelSceneView(frame: NSRect(x: 0, y: 0, width: 200, height: 150))
        view.viewMode = .wireframe
        let model = try ModelLoader.load(contentsOf: fixtures.box("later.obj"))
        view.show(model)
        let fills = model.scene.rootNode.descendants.flatMap { $0.geometry?.materials ?? [] }.map(\.fillMode)
        XCTAssertFalse(fills.isEmpty)
        XCTAssertTrue(fills.allSatisfy { $0 == .lines })
    }
}
