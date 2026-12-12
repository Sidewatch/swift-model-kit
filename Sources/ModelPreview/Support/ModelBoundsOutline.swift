//
//  ModelBoundsOutline.swift
//  ModelPreview
//
//  The twelve edges of the box that holds a model, as lines SceneKit draws.
//
//  Created by David Sherlock on 12/13/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import AppKit
import SceneKit

/// The box that holds a whole model, drawn as its twelve edges (``ModelViewMode/boundingBox``).
public enum ModelBoundsOutline {
    /// The name of the node ``node(for:color:)`` builds, so a view can find and remove it.
    public static let nodeName = "ModelPreview.boundsOutline"

    /// The box's twelve edges between `low` and `high`, as 24 points: each pair one edge, along one axis.
    public static func edges(low: SIMD3<Float>, high: SIMD3<Float>) -> [SIMD3<Float>] {
        func corner(_ i: Int) -> SIMD3<Float> {
            SIMD3(i & 1 == 0 ? low.x : high.x, i & 2 == 0 ? low.y : high.y, i & 4 == 0 ? low.z : high.z)
        }
        var points: [SIMD3<Float>] = []
        for i in 0..<8 {
            for bit in [1, 2, 4] where i & bit == 0 {  // from each corner, along each axis it has not gone yet
                points.append(corner(i))
                points.append(corner(i | bit))
            }
        }
        return points
    }

    /// A node drawing the box that holds everything under `root` (its own outline left out), unlit, in `color`; nil
    /// for an empty scene.
    public static func node(for root: SCNNode, color: NSColor) -> SCNNode? {
        let (low, high) = root.boundingBox
        let lo = SIMD3<Float>(Float(low.x), Float(low.y), Float(low.z))
        let hi = SIMD3<Float>(Float(high.x), Float(high.y), Float(high.z))
        guard hi.x >= lo.x, hi.y >= lo.y, hi.z >= lo.z, lo != hi else { return nil }
        let points = edges(low: lo, high: hi).map { SCNVector3($0.x, $0.y, $0.z) }
        let source = SCNGeometrySource(vertices: points)
        let element = SCNGeometryElement(indices: (0..<UInt16(points.count)).map { $0 }, primitiveType: .line)
        let geometry = SCNGeometry(sources: [source], elements: [element])
        let material = SCNMaterial()
        material.lightingModel = .constant
        material.diffuse.contents = color
        material.isDoubleSided = true
        geometry.materials = [material]
        let node = SCNNode(geometry: geometry)
        node.name = nodeName
        return node
    }
}
