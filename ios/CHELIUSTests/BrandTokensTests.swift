import Testing
@testable import CHELIUS

@Suite("BrandTokens")
struct BrandTokensTests {

    @Test("Spacing values are positive and increasing")
    func spacingIsPositiveAndIncreasing() {
        #expect(BrandTokens.Space.s1 > 0)
        #expect(BrandTokens.Space.s2 > BrandTokens.Space.s1)
        #expect(BrandTokens.Space.s9 > BrandTokens.Space.s8)
    }

    @Test("Radius values are positive and ordered")
    func radiusIsPositiveAndOrdered() {
        #expect(BrandTokens.Radius.sm > 0)
        #expect(BrandTokens.Radius.md > BrandTokens.Radius.sm)
        #expect(BrandTokens.Radius.card > BrandTokens.Radius.md)
        #expect(BrandTokens.Radius.lg > BrandTokens.Radius.card)
    }
}
