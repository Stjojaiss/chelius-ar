import SceneKit
import UIKit

/// Procedural 3D models for the collectible side-find stones (Bunter
/// Sandstone, Granite Quartz, Fern Fossil). Same visual family as the
/// in-app quartz crystals: deterministic geometry, PBR materials, textures
/// drawn with CoreGraphics at runtime — no external assets needed.
enum CollectibleStoneBuilder {

    static func build(kind: Artifact.Kind) -> SCNNode {
        switch kind {
        case .buntsandstein: return buildBuntsandstein()
        case .graniteQuartz: return buildGraniteQuartz()
        case .fernFossil:    return buildFernFossil()
        default:             return StoneGeometryBuilder.buildMelaquarzdiorit()
        }
    }

    // MARK: - Deterministic noise

    private static func hashNoise(_ x: Int, _ y: Int, _ seed: Int) -> Float {
        var h = UInt64(bitPattern: Int64(x &* 374761393 &+ y &* 668265263 &+ seed &* 1442695041))
        h = (h ^ (h >> 13)) &* 1274126177
        return Float(h % 10000) / 10000
    }

    // MARK: - Bunter Sandstone (layered red slabs)

    private static func buildBuntsandstein() -> SCNNode {
        let root = SCNNode()
        root.name = "buntsandstein"
        let layerColors: [(CGFloat, CGFloat, CGFloat)] = [
            (0.55, 0.28, 0.18), (0.62, 0.34, 0.22), (0.50, 0.25, 0.16),
            (0.66, 0.38, 0.25), (0.58, 0.30, 0.20),
        ]
        var y: Float = 0
        for (i, c) in layerColors.enumerated() {
            let h = 0.016 + 0.012 * CGFloat(hashNoise(i, 2, 21))
            let w = 0.115 - CGFloat(i) * 0.007 + CGFloat(hashNoise(i, 5, 22)) * 0.012
            let d = 0.085 - CGFloat(i) * 0.005 + CGFloat(hashNoise(i, 9, 23)) * 0.010
            let box = SCNBox(width: w, height: h, length: d, chamferRadius: h * 0.35)
            box.materials = [pbr(UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1), rough: 0.95)]
            let n = SCNNode(geometry: box)
            n.position = SCNVector3(CGFloat(hashNoise(i, 1, 24)) * 0.014 - 0.007,
                                    CGFloat(y) + h / 2,
                                    CGFloat(hashNoise(i, 7, 25)) * 0.012 - 0.006)
            n.eulerAngles.y = Float(hashNoise(i, 3, 26)) * 0.5 - 0.25
            root.addChildNode(n)
            y += Float(h) * 0.92
        }
        return root
    }

    // MARK: - Granite Quartz (speckled blob + quartz prisms)

    private static func buildGraniteQuartz() -> SCNNode {
        let root = SCNNode()
        root.name = "granite-quartz"
        let blob = rockBlob(radius: 0.062, squash: 0.75, roughness: 0.30, seed: 42)
        blob.materials = [pbr(.white, rough: 0.85, diffuseImage: graniteTexture())]
        let rock = SCNNode(geometry: blob)
        rock.position.y = 0.048
        root.addChildNode(rock)

        let quartzMat = SCNMaterial()
        quartzMat.lightingModel = .physicallyBased
        quartzMat.diffuse.contents = UIColor(red: 0.86, green: 0.89, blue: 0.94, alpha: 1)
        quartzMat.roughness.contents = 0.10
        quartzMat.transparency = 0.85
        quartzMat.isDoubleSided = true

        let specs: [(Float, Float, Float, Float)] = [   // x, z, r, h
            (0.000, -0.006, 0.009, 0.034),
            (0.016, 0.010, 0.007, 0.024),
            (-0.015, 0.004, 0.006, 0.020),
            (0.006, 0.018, 0.005, 0.016),
        ]
        for (x, z, r, h) in specs {
            let c = SCNNode(geometry: hexCrystal(r: r, h: h, material: quartzMat))
            c.position = SCNVector3(CGFloat(x), 0.085, CGFloat(z))
            c.eulerAngles = SCNVector3(CGFloat(hashNoise(Int(x * 1000), 1, 9)) * 0.5 - 0.25, 0,
                                       CGFloat(hashNoise(Int(z * 1000), 2, 9)) * 0.5 - 0.25)
            root.addChildNode(c)
        }
        return root
    }

    // MARK: - Fern Fossil (shale slab with imprint)

    private static func buildFernFossil() -> SCNNode {
        let root = SCNNode()
        root.name = "fern-fossil"
        let slab = SCNBox(width: 0.13, height: 0.018, length: 0.155, chamferRadius: 0.006)
        let top = SCNMaterial()
        top.lightingModel = .physicallyBased
        top.diffuse.contents = fernTexture()
        top.roughness.contents = 0.9
        let side = pbr(UIColor(red: 0.36, green: 0.34, blue: 0.32, alpha: 1), rough: 0.95)
        // SCNBox material order: front, right, back, left, top, bottom
        slab.materials = [side, side, side, side, top, side]
        let n = SCNNode(geometry: slab)
        n.position.y = 0.009
        n.eulerAngles.y = 0.2
        root.addChildNode(n)

        let chip = SCNBox(width: 0.028, height: 0.014, length: 0.034, chamferRadius: 0.004)
        chip.materials = [side]
        let chipNode = SCNNode(geometry: chip)
        chipNode.position = SCNVector3(0.075, 0.007, 0.06)
        chipNode.eulerAngles.y = 0.7
        root.addChildNode(chipNode)
        return root
    }

    // MARK: - Shared geometry

    /// Lat-long sphere with per-vertex radial displacement, flat-shaded.
    private static func rockBlob(radius: Float, squash: Float, roughness: Float, seed: Int,
                                 rings: Int = 10, segments: Int = 14) -> SCNGeometry {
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
        var verts: [SIMD3<Float>] = [], norms: [SIMD3<Float>] = []
        var uvs: [CGPoint] = [], idx: [Int32] = []
        func addTri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>) {
            var n = simd_cross(b - a, c - a)
            let l = simd_length(n)
            guard l > 1e-8 else { return }
            n /= l
            for p in [a, b, c] {
                verts.append(p)
                norms.append(n)
                // Spherical UVs so the speckle texture wraps the blob.
                let u = CGFloat(atan2(p.z, p.x) / (2 * .pi) + 0.5)
                let v = CGFloat((p.y / (radius * squash) + 1) / 2)
                uvs.append(CGPoint(x: u, y: v))
                idx.append(Int32(verts.count - 1))
            }
        }
        for r in 0..<rings {
            for s in 0..<segments {
                addTri(grid[r][s], grid[r][s+1], grid[r+1][s])
                addTri(grid[r][s+1], grid[r+1][s+1], grid[r+1][s])
            }
        }
        let vSrc = SCNGeometrySource(vertices: verts.map { SCNVector3($0.x, $0.y, $0.z) })
        let nSrc = SCNGeometrySource(normals: norms.map { SCNVector3($0.x, $0.y, $0.z) })
        let tSrc = SCNGeometrySource(textureCoordinates: uvs)
        return SCNGeometry(sources: [vSrc, nSrc, tSrc],
                           elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
    }

    /// Flat-shaded hexagonal prism with pyramidal tip (base at y=0).
    private static func hexCrystal(r: Float, h: Float, material: SCNMaterial) -> SCNGeometry {
        var ring0: [SIMD3<Float>] = [], ring1: [SIMD3<Float>] = []
        for i in 0..<6 {
            let a = Float(i) / 6 * 2 * .pi
            ring0.append(SIMD3<Float>(r * cos(a), 0, r * sin(a)))
            ring1.append(SIMD3<Float>(r * cos(a), h, r * sin(a)))
        }
        let apex = SIMD3<Float>(0, h * 1.45, 0)
        var verts: [SIMD3<Float>] = [], norms: [SIMD3<Float>] = [], idx: [Int32] = []
        func addTri(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>) {
            var n = simd_cross(b - a, c - a)
            let l = simd_length(n)
            guard l > 1e-8 else { return }
            n /= l
            for p in [a, b, c] { verts.append(p); norms.append(n); idx.append(Int32(verts.count - 1)) }
        }
        for i in 0..<6 {
            let j = (i + 1) % 6
            addTri(ring0[i], ring1[i], ring0[j])
            addTri(ring0[j], ring1[i], ring1[j])
            addTri(ring1[i], apex, ring1[j])
        }
        let vSrc = SCNGeometrySource(vertices: verts.map { SCNVector3($0.x, $0.y, $0.z) })
        let nSrc = SCNGeometrySource(normals: norms.map { SCNVector3($0.x, $0.y, $0.z) })
        let geo = SCNGeometry(sources: [vSrc, nSrc],
                              elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
        geo.materials = [material]
        return geo
    }

    private static func pbr(_ color: UIColor, rough: CGFloat, diffuseImage: UIImage? = nil) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = diffuseImage ?? color
        m.roughness.contents = rough
        m.metalness.contents = 0.0
        return m
    }

    // MARK: - Runtime textures (CoreGraphics)

    static func graniteTexture(size: Int = 512) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { ctx in
            UIColor(red: 0.56, green: 0.55, blue: 0.53, alpha: 1).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
            let speckles: [(UIColor, Int)] = [
                (UIColor(white: 0.82, alpha: 1), 700),   // feldspar
                (UIColor(white: 0.25, alpha: 1), 520),   // biotite
                (UIColor(red: 0.72, green: 0.62, blue: 0.55, alpha: 1), 260),
            ]
            var s = 3
            for (color, count) in speckles {
                color.setFill()
                for i in 0..<count {
                    let x = CGFloat(hashNoise(i, 0, s)) * CGFloat(size)
                    let y = CGFloat(hashNoise(0, i, s &+ 7)) * CGFloat(size)
                    let r = 1.5 + CGFloat(hashNoise(i, i, s &+ 13)) * 4.5
                    ctx.cgContext.fillEllipse(in: CGRect(x: x, y: y, width: r, height: r))
                }
                s &+= 101
            }
        }
    }

    static func fernTexture(size: Int = 1024) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { ctx in
            let cg = ctx.cgContext
            UIColor(red: 0.42, green: 0.40, blue: 0.38, alpha: 1).setFill()
            cg.fill(CGRect(x: 0, y: 0, width: size, height: size))
            for i in 0..<14 {
                UIColor(white: 0.36 + CGFloat(hashNoise(i, 3, 5)) * 0.10, alpha: 0.35).setFill()
                cg.fill(CGRect(x: 0, y: CGFloat(i) * CGFloat(size) / 14,
                               width: CGFloat(size), height: CGFloat(size) / 22))
            }
            // Fern frond: stem + paired pinnae with side veins
            let imprint = UIColor(red: 0.24, green: 0.22, blue: 0.19, alpha: 0.9)
            imprint.setStroke()
            cg.saveGState()
            cg.translateBy(x: CGFloat(size) / 2, y: CGFloat(size) * 0.12)
            let s = CGFloat(size)
            let stem = UIBezierPath()
            stem.move(to: .zero)
            stem.addCurve(to: CGPoint(x: s * 0.06, y: s * 0.74),
                          controlPoint1: CGPoint(x: -s * 0.02, y: s * 0.3),
                          controlPoint2: CGPoint(x: s * 0.05, y: s * 0.5))
            stem.lineWidth = 7
            stem.stroke()
            for i in 0..<22 {
                let t = CGFloat(i) / 22
                let baseX = s * 0.06 * t * t * 3.2
                let baseY = s * 0.74 * t
                let len = s * 0.16 * (1 - t * 0.85)
                for dir: CGFloat in [-1, 1] {
                    let leaf = UIBezierPath()
                    leaf.move(to: CGPoint(x: baseX, y: baseY))
                    leaf.addCurve(to: CGPoint(x: baseX + dir * len, y: baseY + len * 0.45),
                                  controlPoint1: CGPoint(x: baseX + dir * len * 0.4, y: baseY + len * 0.05),
                                  controlPoint2: CGPoint(x: baseX + dir * len * 0.8, y: baseY + len * 0.25))
                    leaf.lineWidth = 3.5
                    leaf.stroke()
                    for j in 1..<5 {
                        let jt = CGFloat(j) / 5
                        let vx = baseX + dir * len * jt
                        let vy = baseY + len * 0.45 * jt * jt
                        let vein = UIBezierPath()
                        vein.move(to: CGPoint(x: vx, y: vy))
                        vein.addLine(to: CGPoint(x: vx + dir * len * 0.12, y: vy + len * 0.10))
                        vein.lineWidth = 1.8
                        vein.stroke()
                    }
                }
            }
            cg.restoreGState()
        }
    }
}
