//
//  PrivacyPolicyView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("隐私政策")
                            .font(.appTitle)
                            .foregroundColor(.appTextPrimary)

                        Text("最后更新：2026年2月10日")
                            .font(.appCaption)
                            .foregroundColor(.appTextTertiary)
                    }

                        // Introduction
                        Text("FocusOnYou（以下简称\"我们\"）非常重视您的隐私保护。本隐私政策说明了我们如何收集、使用、存储和保护您的个人信息。请在使用我们的服务前仔细阅读本政策。")
                            .font(.appBody)
                            .foregroundColor(.appTextSecondary)
                            .lineSpacing(6)

                        // Content
                        VStack(alignment: .leading, spacing: 20) {
                            PrivacySection(
                                title: "1. 信息收集",
                                content: """
                                我们可能收集以下类型的信息：

                                **账号信息**
                                • 注册时提供的邮箱、昵称
                                • Apple ID 关联信息
                                • 头像图片

                                **使用数据**
                                • 拍摄的照片（存储在您的设备和我们的服务器）
                                • 拍摄评分和统计数据
                                • 应用使用习惯和偏好设置

                                **设备信息**
                                • 设备型号、操作系统版本
                                • 唯一设备标识符
                                • 网络状态
                                """
                            )

                            PrivacySection(
                                title: "2. 信息使用",
                                content: """
                                我们使用收集的信息用于：
                                • 提供、维护和改进我们的服务
                                • 处理您的拍摄请求和评分
                                • 发送服务通知和更新
                                • 进行数据分析以改善用户体验
                                • 防止欺诈和滥用行为
                                • 履行法律义务
                                """
                            )

                            PrivacySection(
                                title: "3. 信息共享",
                                content: """
                                我们不会出售您的个人信息。我们仅在以下情况下共享您的信息：

                                • **您的同意**：在获得您明确同意后
                                • **服务提供商**：与帮助我们运营服务的第三方共享
                                • **法律要求**：应法律法规或政府机关要求
                                • **业务转让**：在公司合并、收购或资产出售时
                                """
                            )

                            PrivacySection(
                                title: "4. 数据安全",
                                content: """
                                我们采取合理的技术和组织措施保护您的信息安全：
                                • 使用 SSL/TLS 加密传输数据
                                • 对敏感数据进行加密存储
                                • 定期进行安全审计
                                • 限制员工访问权限

                                尽管我们努力保护您的数据，但无法保证绝对安全。
                                """
                            )

                            PrivacySection(
                                title: "5. 数据存储",
                                content: """
                                • 您的数据存储在中国境内的服务器
                                • 照片和账号数据将保留至您删除或注销账号
                                • 某些数据可能在您删除后保留一段时间用于备份和审计目的
                                """
                            )

                            PrivacySection(
                                title: "6. 您的权利",
                                content: """
                                您对自己的个人信息享有以下权利：
                                • **访问权**：查看我们持有的您的信息
                                • **更正权**：更正不准确的信息
                                • **删除权**：请求删除您的信息
                                • **数据可携带权**：获取您的数据副本
                                • **撤回同意权**：撤回之前给予的同意

                                如需行使上述权利，请通过应用内的"设置-账号安全"或联系我们。
                                """
                            )

                            PrivacySection(
                                title: "7. 儿童隐私",
                                content: """
                                我们的服务不面向13岁以下的儿童。如果我们发现收集了儿童的个人信息，将立即删除。如果您认为我们可能收集了您孩子的信息，请联系我们。
                                """
                            )

                            PrivacySection(
                                title: "8. Cookie 和追踪技术",
                                content: """
                                我们可能使用以下技术：
                                • **Cookie**：存储您的偏好设置
                                • **分析工具**：了解应用使用情况
                                • **推送通知**：发送提醒和更新

                                您可以在设备设置中管理这些选项。
                                """
                            )

                            PrivacySection(
                                title: "9. 政策更新",
                                content: """
                                我们可能不时更新本隐私政策。更新后的政策将在应用内公布，并在重大变更时通知您。继续使用服务即表示您接受更新后的政策。
                                """
                            )

                            PrivacySection(
                                title: "10. 联系我们",
                                content: """
                                如有任何隐私相关问题，请联系我们：

                                邮箱：privacy@focusonyou.app
                                地址：中国北京市朝阳区
                                """
                            )
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("隐私政策")
            .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Privacy Section
struct PrivacySection: View {
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.appHeadline)
                .foregroundColor(.appTextPrimary)

            Text(LocalizedStringKey(content))
                .font(.appBody)
                .foregroundColor(.appTextSecondary)
                .lineSpacing(6)
        }
    }
}

#Preview {
    PrivacyPolicyView()
}
