//
//  TermsOfServiceView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct TermsOfServiceView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("用户服务协议")
                            .font(.appTitle)
                            .foregroundColor(.appTextPrimary)

                        Text("最后更新：2026年2月10日")
                            .font(.appCaption)
                            .foregroundColor(.appTextTertiary)
                    }

                        // Content
                        VStack(alignment: .leading, spacing: 20) {
                            TermsSection(
                                title: "1. 服务条款的接受",
                                content: """
                                欢迎使用 FocusOnYou（以下简称"本应用"）。在使用本应用之前，请您仔细阅读以下服务条款。当您注册、登录或以任何方式使用本应用时，即表示您已阅读、理解并同意接受本服务协议的全部条款。

                                如果您不同意本协议的任何条款，请不要使用本应用。
                                """
                            )

                            TermsSection(
                                title: "2. 服务内容",
                                content: """
                                本应用是一款面向普通用户的拍照辅助工具，主要提供以下服务：
                                • 实时姿势指导与评分
                                • 远程协助拍摄功能
                                • 照片管理与分享
                                • 成就系统与排行榜
                                • 情侣/亲友绑定功能

                                我们保留随时修改、暂停或终止服务的权利，恕不另行通知。
                                """
                            )

                            TermsSection(
                                title: "3. 用户账号",
                                content: """
                                3.1 您需要注册账号才能使用本应用的完整功能。

                                3.2 您承诺提供真实、准确、完整的个人信息，并及时更新。

                                3.3 您有责任保管好自己的账号和密码，对账号下的所有活动负责。

                                3.4 如发现账号被盗用或其他安全问题，请立即通知我们。
                                """
                            )

                            TermsSection(
                                title: "4. 用户行为规范",
                                content: """
                                使用本应用时，您同意不会：
                                • 上传、发布违法、有害、侮辱性或侵权内容
                                • 冒充他人或虚假陈述身份
                                • 干扰或破坏服务器或网络
                                • 从事任何可能损害本应用或其他用户的行为
                                • 使用自动化工具访问服务
                                • 违反任何适用的法律法规
                                """
                            )

                            TermsSection(
                                title: "5. 知识产权",
                                content: """
                                5.1 本应用的所有内容（包括但不限于文字、图片、音频、视频、软件、程序、界面设计）均受知识产权法保护。

                                5.2 您在本应用上传的照片，版权归您所有。但您授予我们非独占性的使用许可，用于提供服务。

                                5.3 未经我们书面许可，您不得复制、修改、分发本应用的任何内容。
                                """
                            )

                            TermsSection(
                                title: "6. 隐私保护",
                                content: """
                                我们重视您的隐私保护。关于我们如何收集、使用和保护您的个人信息，请参阅我们的《隐私政策》。
                                """
                            )

                            TermsSection(
                                title: "7. 免责声明",
                                content: """
                                7.1 本应用按"现状"提供，不作任何明示或暗示的保证。

                                7.2 对于因使用本应用而产生的任何直接、间接、偶然或后果性损害，我们不承担责任。

                                7.3 AI评分仅供参考，不代表专业摄影评价标准。
                                """
                            )

                            TermsSection(
                                title: "8. 协议修改",
                                content: """
                                我们保留随时修改本协议的权利。修改后的协议将在本应用内公布。继续使用本应用即表示您接受修改后的协议。
                                """
                            )

                            TermsSection(
                                title: "9. 联系我们",
                                content: """
                                如有任何问题或建议，请通过以下方式联系我们：
                                邮箱：support@focusonyou.app
                                """
                            )
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("用户协议")
            .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Terms Section
struct TermsSection: View {
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.appHeadline)
                .foregroundColor(.appTextPrimary)

            Text(content)
                .font(.appBody)
                .foregroundColor(.appTextSecondary)
                .lineSpacing(6)
        }
    }
}

#Preview {
    TermsOfServiceView()
}
