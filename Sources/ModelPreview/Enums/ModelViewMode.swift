//
//  ModelViewMode.swift
//  ModelPreview
//
//  How the interactive view draws a model.
//
//  Created by David Sherlock on 12/13/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// How ``ModelSceneView`` draws its model (``ModelSceneView/viewMode``).
public enum ModelViewMode: String, CaseIterable, Sendable {
    /// Lit and textured, as it opens.
    case shaded
    /// Shaded, every triangle's edges drawn over it.
    case shadedWireframe
    /// Only the triangles' edges, nothing filled.
    case wireframe
    /// Shaded, the box that holds the whole model drawn round it.
    case boundingBox
}
