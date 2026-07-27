import RealityKit
import UIKit

/// RealityKit twin of CollectibleStoneBuilder: the same procedural side-find
/// stones for AR scenes (field-study table). Textures come from the shared
/// CoreGraphics drawing code, converted to TextureResources at build time.
@MainActor
enum CollectibleStoneEntityBuilder {

    static func build(kind: Artifact.Kind) -> Entity {
        switch kind {
        case .buntsandstein: return buildBuntsandstein()
        case .graniteQuartz: return buildGraniteQuartz()
        case .fernFossil:    return buildFernFossil()
        default:             return Entity()
        }
    }

    // MARK: - Study stone (field table centerpiece)

    /// High-detail melaquartz diorite for the study table: dark speckled
    /// blob with visibly integrated mineral zones. Returns the entity plus
    /// the local-space anchor point of each mineral zone, so annotation
    /// pins can point exactly at the right structure.
    static func buildStudyStone() -> (stone: Entity, anchors: [String: SIMD3<Float>]) {
        let root = Entity()
        root.name = "study-stone"

        // Dark diorite body with light feldspar + dark biotite speckles.
        var bodyMat = PhysicallyBasedMaterial()
        bodyMat.roughness = .init(floatLiteral: 0.82)
        if let cg = melaquartzTexture().cgImage,
           let tex = try? TextureResource.generate(from: cg, options: .init(semantic: .color)) {
            bodyMat.baseColor = .init(texture: .init(tex))
        } else {
            bodyMat.baseColor = .init(tint: UIColor(red: 0.22, green: 0.21, blue: 0.20, alpha: 1))
        }
        if let mesh = rockBlobMesh(radius: 0.105, squash: 0.72, roughness: 0.26, seed: 77,
                                   rings: 14, segments: 18) {
            let body = ModelEntity(mesh: mesh, materials: [bodyMat])
            body.position.y = 0.070
            root.addChild(body)
        }

        // ── Quartz zone: glassy prisms growing out of a fracture (top right)
        let quartzAnchor = SIMD3<Float>(0.052, 0.128, -0.020)
        var quartz = PhysicallyBasedMaterial()
        quartz.baseColor = .init(tint: UIColor(red: 0.85, green: 0.88, blue: 0.94, alpha: 1))
        quartz.roughness = .init(floatLiteral: 0.08)
        quartz.blending = .transparent(opacity: .init(floatLiteral: 0.82))
        quartz.faceCulling = .none
        let prismSpecs: [(Float, Float, Float, Float)] = [
            (0.045, -0.025, 0.008, 0.030),
            (0.060, -0.012, 0.006, 0.022),
            (0.040, -0.005, 0.005, 0.018),
        ]
        for (x, z, r, h) in prismSpecs {
            guard let mesh = hexCrystalMesh(r: r, h: h) else { continue }
            let c = ModelEntity(mesh: mesh, materials: [quartz])
            c.position = SIMD3<Float>(x, 0.118, z)
            c.orientation = simd_quatf(angle: 0.3, axis: [1, 0, 0.5])
            root.addChild(c)
        }

        // ── Feldspar zone: light rounded inclusions (left flank)
        let feldsparAnchor = SIMD3<Float>(-0.070, 0.095, 0.030)
        var feldspar = PhysicallyBasedMaterial()
        feldspar.baseColor = .init(tint: UIColor(red: 0.88, green: 0.86, blue: 0.80, alpha: 1))
        feldspar.roughness = .init(floatLiteral: 0.55)
        for (i, offset) in [SIMD3<Float>(-0.068, 0.090, 0.028),
                            SIMD3<Float>(-0.075, 0.075, 0.014),
                            SIMD3<Float>(-0.060, 0.105, 0.040)].enumerated() {
            let blobR = 0.010 + Float(i % 2) * 0.004
            let inclusion = ModelEntity(mesh: .generateSphere(radius: blobR),
                                        materials: [feldspar])
            inclusion.position = offset
            inclusion.scale = SIMD3<Float>(1.0, 0.6, 0.9)
            root.addChild(inclusion)
        }

        // ── Hornblende zone: dark needle clusters (front)
        let hornblendeAnchor = SIMD3<Float>(0.010, 0.085, 0.078)
        var hornblende = PhysicallyBasedMaterial()
        hornblende.baseColor = .init(tint: UIColor(red: 0.08, green: 0.09, blue: 0.08, alpha: 1))
        hornblende.roughness = .init(floatLiteral: 0.35)
        for i in 0..<5 {
            let needle = ModelEntity(
                mesh: .generateBox(width: 0.003, height: 0.016 + Float(i % 3) * 0.006,
                                   depth: 0.003, cornerRadius: 0.001),
                materials: [hornblende])
            needle.position = SIMD3<Float>(-0.008 + Float(i) * 0.007,
                                           0.080,
                                           0.070 + hashNoise(i, 4, 31) * 0.012)
            needle.orientation = simd_quatf(angle: 0.4 + hashNoise(i, 6, 32) * 0.6,
                                            axis: [1, 0, 0.3])
            root.addChild(needle)
        }

        return (root, ["quartz": quartzAnchor,
                       "feldspar": feldsparAnchor,
                       "hornblende": hornblendeAnchor])
    }

    /// Dark diorite texture: near-black base, light feldspar and glassy
    /// speckles — denser and darker than the collectible granite.
    private static func melaquartzTexture(size: Int = 512) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { ctx in
            UIColor(red: 0.20, green: 0.19, blue: 0.18, alpha: 1).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
            let speckles: [(UIColor, Int)] = [
                (UIColor(white: 0.75, alpha: 1), 900),                     // feldspar
                (UIColor(white: 0.55, alpha: 1), 500),                     // quartz glints
                (UIColor(red: 0.05, green: 0.06, blue: 0.05, alpha: 1), 650), // hornblende/biotite
            ]
            var s = 17
            for (color, count) in speckles {
                color.setFill()
                for i in 0..<count {
                    let x = CGFloat(hashNoise(i, 0, s)) * CGFloat(size)
                    let y = CGFloat(hashNoise(0, i, s &+ 7)) * CGFloat(size)
                    let r = 1.2 + CGFloat(hashNoise(i, i, s &+ 13)) * 3.6
                    ctx.cgContext.fillEllipse(in: CGRect(x: x, y: y, width: r, height: r))
                }
                s &+= 101
            }
        }
    }

    private static func hashNoise(_ x: Int, _ y: Int, _ seed: Int) -> Float {
        var h = UInt64(bitPattern: Int64(x &* 374761393 &+ y &* 668265263 &+ seed &* 1442695041))
        h = (h ^ (h >> 13)) &* 1274126177
        return Float(h % 10000) / 10000
    }

    // MARK: - Builders

    private static func buildBuntsandstein() -> Entity {
        let root = Entity()
        root.name = "buntsandstein"
        let layerColors: [(CGFloat, CGFloat, CGFloat)] = [
            (0.55, 0.28, 0.18), (0.62, 0.34, 0.22), (0.50, 0.25, 0.16),
            (0.66, 0.38, 0.25), (0.58, 0.30, 0.20),
        ]
        var y: Float = 0
        for (i, c) in layerColors.enumerated() {
            let h = Float(0.016 + 0.012 * Double(hashNoise(i, 2, 21)))
            let w = Float(0.115) - Float(i) * 0.007 + hashNoise(i, 5, 22) * 0.012
            let d = Float(0.085) - Float(i) * 0.005 + hashNoise(i, 9, 23) * 0.010
            var mat = PhysicallyBasedMaterial()
            mat.baseColor = .init(tint: UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1))
            mat.roughness = .init(floatLiteral: 0.95)
            let slab = ModelEntity(
                mesh: .generateBox(width: w, height: h, depth: d, cornerRadius: h * 0.35),
                materials: [mat])
            slab.position = SIMD3<Float>(hashNoise(i, 1, 24) * 0.014 - 0.007,
                                         y + h / 2,
                                         hashNoise(i, 7, 25) * 0.012 - 0.006)
            slab.orientation = simd_quatf(angle: hashNoise(i, 3, 26) * 0.5 - 0.25, axis: [0, 1, 0])
            root.addChild(slab)
            y += h * 0.92
        }
        return root
    }

    private static func buildGraniteQuartz() -> Entity {
        let root = Entity()
        root.name = "granite-quartz"

        var rockMat = PhysicallyBasedMaterial()
        rockMat.roughness = .init(floatLiteral: 0.85)
        if let cg = CollectibleStoneBuilder.graniteTexture().cgImage,
           let tex = try? TextureResource.generate(from: cg, options: .init(semantic: .color)) {
            rockMat.baseColor = .init(texture: .init(tex))
        } else {
            rockMat.baseColor = .init(tint: UIColor(red: 0.56, green: 0.55, blue: 0.53, alpha: 1))
        }
        if let blobMesh = rockBlobMesh(radius: 0.062, squash: 0.75, roughness: 0.30, seed: 42) {
            let rock = ModelEntity(mesh: blobMesh, materials: [rockMat])
            rock.position.y = 0.048
            root.addChild(rock)
        }

        var quartz = PhysicallyBasedMaterial()
        quartz.baseColor = .init(tint: UIColor(red: 0.86, green: 0.89, blue: 0.94, alpha: 1))
        quartz.roughness = .init(floatLiteral: 0.10)
        quartz.blending = .transparent(opacity: .init(floatLiteral: 0.85))
        quartz.faceCulling = .none

        let specs: [(Float, Float, Float, Float)] = [
            (0.000, -0.006, 0.009, 0.034),
            (0.016, 0.010, 0.007, 0.024),
            (-0.015, 0.004, 0.006, 0.020),
            (0.006, 0.018, 0.005, 0.016),
        ]
        for (x, z, r, h) in specs {
            guard let mesh = hexCrystalMesh(r: r, h: h) else { continue }
            let c = ModelEntity(mesh: mesh, materials: [quartz])
            c.position = SIMD3<Float>(x, 0.085, z)
            c.orientation = simd_quatf(angle: hashNoise(Int(x * 1000), 1, 9) * 0.5 - 0.25, axis: [1, 0, 0])
                          * simd_quatf(angle: hashNoise(Int(z * 1000), 2, 9) * 0.5 - 0.25, axis: [0, 0, 1])
            root.addChild(c)
        }
        return root
    }

    private static func buildFernFossil() -> Entity {
        let root = Entity()
        root.name = "fern-fossil"

        var top = PhysicallyBasedMaterial()
        top.roughness = .init(floatLiteral: 0.9)
        if let cg = CollectibleStoneBuilder.fernTexture().cgImage,
           let tex = try? TextureResource.generate(from: cg, options: .init(semantic: .color)) {
            top.baseColor = .init(texture: .init(tex))
        } else {
            top.baseColor = .init(tint: UIColor(red: 0.42, green: 0.40, blue: 0.38, alpha: 1))
        }

        // RealityKit boxes take one material — use the textured shale for the
        // whole slab (sides pick up the banding, which reads fine).
        let slab = ModelEntity(
            mesh: .generateBox(width: 0.13, height: 0.018, depth: 0.155, cornerRadius: 0.006),
            materials: [top])
        slab.position.y = 0.009
        slab.orientation = simd_quatf(angle: 0.2, axis: [0, 1, 0])
        root.addChild(slab)

        var side = PhysicallyBasedMaterial()
        side.baseColor = .init(tint: UIColor(red: 0.36, green: 0.34, blue: 0.32, alpha: 1))
        side.roughness = .init(floatLiteral: 0.95)
        let chip = ModelEntity(
            mesh: .generateBox(width: 0.028, height: 0.014, depth: 0.034, cornerRadius: 0.004),
            materials: [side])
        chip.position = SIMD3<Float>(0.075, 0.007, 0.06)
        chip.orientation = simd_quatf(angle: 0.7, axis: [0, 1, 0])
        root.addChild(chip)
        return root
    }

    // MARK: - Meshes

    private static func rockBlobMesh(radius: Float, squash: Float, roughness: Float, seed: Int,
                                     rings: Int = 10, segments: Int = 14) -> MeshResource? {
        var grid: [[SIMD3<Float>]] = []
        for r in 0...rings {
            var row: [SIMD3<Float>] = []
            let theta = Float(r) / Float(rings) * .pi
            for s in 0...segments {
                let phi = Float(s % segments) / Float(segments) * 2 * .pi
                let n = hashNoise(s % segments, r, seed)
                let rad = radius * (1 - roughness / 2 + roughness * n)
                row.append(SIMD3<Float>(rad * sin(theta) * cos(phi),
                                        rad * cos(theta) * squash,
                                        rad * sin(theta) * sin(phi)))
            }
            grid.append(row)
        }
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = []
        var uvs: [SIMD2<Float>] = [], indices: [UInt32] = []
        func addTri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>) {
            var n = simd_cross(b - a, c - a)
            let l = simd_length(n)
            guard l > 1e-8 else { return }
            n /= l
            for p in [a, b, c] {
                positions.append(p)
                normals.append(n)
                // Simple spherical UVs so the speckle texture wraps.
                let u = (atan2(p.z, p.x) / (2 * .pi)) + 0.5
                let v = (p.y / (radius * squash) + 1) / 2
                uvs.append(SIMD2<Float>(u, v))
                indices.append(UInt32(positions.count - 1))
            }
        }
        for r in 0..<rings {
            for s in 0..<segments {
                addTri(grid[r][s], grid[r][s+1], grid[r+1][s])
                addTri(grid[r][s+1], grid[r+1][s+1], grid[r+1][s])
            }
        }
        var d = MeshDescriptor(name: "rock-blob")
        d.positions = MeshBuffer(positions)
        d.normals = MeshBuffer(normals)
        d.textureCoordinates = MeshBuffer(uvs)
        d.primitives = .triangles(indices)
        return try? MeshResource.generate(from: [d])
    }

    private static func hexCrystalMesh(r: Float, h: Float) -> MeshResource? {
        var ring0: [SIMD3<Float>] = [], ring1: [SIMD3<Float>] = []
        for i in 0..<6 {
            let a = Float(i) / 6 * 2 * .pi
            ring0.append(SIMD3<Float>(r * cos(a), 0, r * sin(a)))
            ring1.append(SIMD3<Float>(r * cos(a), h, r * sin(a)))
        }
        let apex = SIMD3<Float>(0, h * 1.45, 0)
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], indices: [UInt32] = []
        func addTri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>) {
            var n = simd_cross(b - a, c - a)
            let l = simd_length(n)
            guard l > 1e-8 else { return }
            n /= l
            for p in [a, b, c] {
                positions.append(p)
                normals.append(n)
                indices.append(UInt32(positions.count - 1))
            }
        }
        for i in 0..<6 {
            let j = (i + 1) % 6
            addTri(ring0[i], ring1[i], ring0[j])
            addTri(ring0[j], ring1[i], ring1[j])
            addTri(ring1[i], apex, ring1[j])
        }
        var d = MeshDescriptor(name: "quartz")
        d.positions = MeshBuffer(positions)
        d.normals = MeshBuffer(normals)
        d.primitives = .triangles(indices)
        return try? MeshResource.generate(from: [d])
    }
}
