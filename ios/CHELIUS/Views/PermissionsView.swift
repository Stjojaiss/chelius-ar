import SwiftUI

struct PermissionsView: View {
    @EnvironmentObject private var coord: AppCoordinator

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [SwiftUI.Color(red: 0.10, green: 0.08, blue: 0.07),
                         BrandTokens.Color.sediment],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: BrandTokens.Space.s5) {
                Spacer()

                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(BrandTokens.Color.brass)

                Text("PERMISSIONS")
                    .font(.system(size: 17, weight: .bold))
                    .tracking(3)
                    .foregroundStyle(BrandTokens.Color.brass.opacity(0.9))

                Text("Two things, to bring Chelius to life")
                    .font(.system(.title2, design: .serif).bold())
                    .foregroundStyle(BrandTokens.Color.parchment)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, BrandTokens.Space.s6)

                VStack(spacing: BrandTokens.Space.s3) {
                    permissionCard(icon: "location.fill", label: "Location",
                                   detail: "To guide you safely to the stone in the Odenwald.")
                    permissionCard(icon: "camera.fill", label: "Camera",
                                   detail: "So Chelius and his tools can appear in AR before you.")
                }
                .padding(.horizontal, BrandTokens.Space.s5)

                Text("Only used during the experience — nothing is stored or shared.")
                    .font(.system(size: 16, design: .serif).italic())
                    .foregroundStyle(BrandTokens.Color.graniteMist)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, BrandTokens.Space.s6)

                Spacer()

                BrassButton(title: "Allow Access", systemImage: "checkmark.shield") {
                    coord.advance(to: .geoparkAgreement)
                }
                .padding(.horizontal, BrandTokens.Space.s5)
                .padding(.bottom, BrandTokens.Space.s7)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func permissionCard(icon: String, label: String, detail: String) -> some View {
        HStack(spacing: BrandTokens.Space.s4) {
            ZStack {
                RoundedRectangle(cornerRadius: BrandTokens.Radius.md)
                    .fill(BrandTokens.Color.brass.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(BrandTokens.Color.brass)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(BrandTokens.Typeface.body)
                    .foregroundStyle(BrandTokens.Color.parchment)
                Text(detail)
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(BrandTokens.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.quartzSurface.opacity(0.6))
        )
    }
}
