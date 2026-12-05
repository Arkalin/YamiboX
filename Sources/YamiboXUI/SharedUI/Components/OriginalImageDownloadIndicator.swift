import SwiftUI
import YamiboXCore

extension View {
    func originalImageDownloadIndicator(isVisible: Bool) -> some View {
        overlay {
            if isVisible {
                ProgressView(L10n.string("image.download_original_in_progress"))
                    .tint(.white)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .combine)
            }
        }
    }
}
