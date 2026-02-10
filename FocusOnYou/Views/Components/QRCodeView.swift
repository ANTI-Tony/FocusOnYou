//
//  QRCodeView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - QR Code View
struct QRCodeView: View {
    let code: String
    let size: CGFloat
    let foregroundColor: Color
    let backgroundColor: Color

    init(
        code: String,
        size: CGFloat = 200,
        foregroundColor: Color = .black,
        backgroundColor: Color = .white
    ) {
        self.code = code
        self.size = size
        self.foregroundColor = foregroundColor
        self.backgroundColor = backgroundColor
    }

    var body: some View {
        if let image = generateQRCode(from: code) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appBackgroundSecondary)
                    .frame(width: size, height: size)

                VStack(spacing: 8) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 40))
                        .foregroundColor(.appTextTertiary)
                    Text("生成失败")
                        .font(.appCaption)
                        .foregroundColor(.appTextTertiary)
                }
            }
        }
    }

    private func generateQRCode(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()

        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"

        guard let outputImage = filter.outputImage else { return nil }

        // Scale up the image
        let scaleX = size / outputImage.extent.size.width
        let scaleY = size / outputImage.extent.size.height
        let scaledImage = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }
}

// MARK: - QR Code Display Sheet
struct QRCodeDisplaySheet: View {
    @Environment(\.dismiss) var dismiss

    let title: String
    let subtitle: String
    let code: String
    let accentColor: Color
    let expiresIn: Int?

    @State private var showCopied = false

    init(
        title: String,
        subtitle: String,
        code: String,
        accentColor: Color = .appAccent,
        expiresIn: Int? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.code = code
        self.accentColor = accentColor
        self.expiresIn = expiresIn
    }

    var body: some View {
        VStack(spacing: 24) {
            // Title
            Text(title)
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            // QR Code
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .frame(width: 240, height: 240)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)

                QRCodeView(code: code, size: 200)
            }

            // Code Display
            VStack(spacing: 8) {
                Text("邀请码")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                HStack(spacing: 12) {
                    Text(code)
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(accentColor)

                    Button(action: copyCode) {
                        Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 16))
                            .foregroundColor(showCopied ? .green : accentColor)
                    }
                }
            }

            // Expiry info
            if let expiresIn = expiresIn {
                Text("\(expiresIn / 60) 分钟后过期")
                    .font(.appCaption)
                    .foregroundColor(.appTextTertiary)
            }

            // Subtitle
            Text(subtitle)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            // Actions
            HStack(spacing: 16) {
                AppButton("分享", icon: "square.and.arrow.up", style: .outline) {
                    shareCode()
                }

                AppButton("完成", style: .primary) {
                    dismiss()
                }
            }

            Spacer()
        }
        .padding(24)
        .background(Color.appBackground)
    }

    private func copyCode() {
        UIPasteboard.general.string = code

        withAnimation {
            showCopied = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                showCopied = false
            }
        }
    }

    private func shareCode() {
        let text = "\(title)\n邀请码: \(code)\n\n下载 FocusOnYou 开始一起拍照吧！"
        let activityVC = UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

// MARK: - Invite Code Input View
struct InviteCodeInputView: View {
    @Binding var code: String
    let placeholder: String
    let accentColor: Color
    let onSubmit: () -> Void
    let onScan: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("或输入邀请码")
                .font(.appCaption)
                .foregroundColor(.appTextTertiary)

            HStack(spacing: 12) {
                // Code Input
                TextField(placeholder, text: $code)
                    .font(.system(size: 18, weight: .medium, design: .monospaced))
                    .foregroundColor(.appTextPrimary)
                    .multilineTextAlignment(.center)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.appCard)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(code.count == 8 ? accentColor : .clear, lineWidth: 2)
                    )

                // Scan Button
                Button(action: onScan) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 24))
                        .foregroundColor(accentColor)
                        .frame(width: 52, height: 52)
                        .background(accentColor.opacity(0.15))
                        .cornerRadius(12)
                }

                // Submit Button
                Button(action: onSubmit) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(code.count == 8 ? accentColor : .appTextTertiary)
                }
                .disabled(code.count != 8)
            }
        }
    }
}

#Preview {
    VStack {
        QRCodeView(code: "ABCD1234", size: 200)

        InviteCodeInputView(
            code: .constant("ABCD"),
            placeholder: "输入8位邀请码",
            accentColor: .modelRole,
            onSubmit: {},
            onScan: {}
        )
        .padding()
    }
}
