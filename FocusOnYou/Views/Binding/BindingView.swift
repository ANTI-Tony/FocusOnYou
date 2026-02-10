//
//  BindingView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct BindingView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = UserProfileViewModel()
    @State private var selectedTab = 0
    @State private var showCreateCouple = false
    @State private var showCreateFamily = false
    @State private var showCoupleQRCode = false
    @State private var showFamilyQRCode = false
    @State private var showScanner = false
    @State private var coupleInviteCode = ""
    @State private var familyInviteCode = ""
    @State private var generatedCoupleCode = ""
    @State private var generatedFamilyCode = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSuccess = false
    @State private var successMessage = ""

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header

                // Tab Picker
                tabPicker

                // Content
                TabView(selection: $selectedTab) {
                    coupleBindingContent
                        .tag(0)

                    familyBindingContent
                        .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Loading overlay
            if viewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            }
        }
        .sheet(isPresented: $showCreateCouple) {
            CreateCoupleBindingSheet(
                onCodeGenerated: { code in
                    generatedCoupleCode = code
                    showCoupleQRCode = true
                },
                viewModel: viewModel
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showCreateFamily) {
            CreateFamilyGroupSheet(
                onGroupCreated: { group in
                    generatedFamilyCode = group.inviteCode
                    showFamilyQRCode = true
                    // Update app state
                    appState.familyGroups.append(group)
                },
                viewModel: viewModel
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showCoupleQRCode) {
            QRCodeDisplaySheet(
                title: "情侣绑定",
                subtitle: "让对方扫描二维码或输入邀请码完成绑定",
                code: generatedCoupleCode,
                accentColor: .modelRole,
                expiresIn: 300
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showFamilyQRCode) {
            QRCodeDisplaySheet(
                title: "加入亲友圈",
                subtitle: "让朋友扫描二维码或输入邀请码加入",
                code: generatedFamilyCode,
                accentColor: .appSecondary
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $showScanner) {
            InviteCodeScannerView(
                title: selectedTab == 0 ? "扫描情侣邀请码" : "扫描亲友圈邀请码",
                subtitle: "将邀请码二维码对准框内",
                accentColor: selectedTab == 0 ? .modelRole : .appSecondary
            ) { code in
                handleScannedCode(code)
            }
        }
        .alert("错误", isPresented: $showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .alert("成功", isPresented: $showSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(successMessage)
        }
        .task {
            await viewModel.fetchCoupleBinding()
            await viewModel.fetchFamilyGroups()
            // Sync with app state
            appState.coupleBinding = viewModel.coupleBinding
            appState.familyGroups = viewModel.familyGroups
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Text("绑定关系")
                .font(.appLargeTitle)
                .foregroundColor(.appTextPrimary)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    // MARK: - Tab Picker
    private var tabPicker: some View {
        HStack(spacing: 0) {
            BindingTabButton(
                title: "情侣绑定",
                icon: "heart.fill",
                isSelected: selectedTab == 0,
                color: .modelRole
            ) {
                withAnimation { selectedTab = 0 }
            }

            BindingTabButton(
                title: "亲友圈",
                icon: "person.3.fill",
                isSelected: selectedTab == 1,
                color: .appSecondary
            ) {
                withAnimation { selectedTab = 1 }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    // MARK: - Couple Binding Content
    private var coupleBindingContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                if appState.coupleBinding != nil {
                    // Bound State
                    CoupleBindingCard()
                } else {
                    // Unbound State
                    unboundCoupleView
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }

    private var unboundCoupleView: some View {
        VStack(spacing: 24) {
            // Illustration
            ZStack {
                Circle()
                    .fill(Color.modelRole.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: "heart.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.modelRole)
            }
            .padding(.top, 40)

            VStack(spacing: 12) {
                Text("绑定你的另一半")
                    .font(.appTitle2)
                    .foregroundColor(.appTextPrimary)

                Text("一键约拍、情侣专属相册、共同成就")
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }

            // Create Binding Button
            AppButton("发起情侣绑定", icon: "heart.fill", style: .model) {
                showCreateCouple = true
            }

            // Or Enter Code with Scan
            InviteCodeInputView(
                code: $coupleInviteCode,
                placeholder: "输入8位邀请码",
                accentColor: .modelRole,
                onSubmit: {
                    Task {
                        await acceptCoupleBinding(code: coupleInviteCode)
                    }
                },
                onScan: {
                    showScanner = true
                }
            )
            .padding(.top, 16)

            // Features
            VStack(spacing: 16) {
                Text("情侣绑定专属功能")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                FeatureRow(icon: "photo.on.rectangle.angled", title: "情侣专属相册", description: "自动归集双方互拍的照片")
                FeatureRow(icon: "calendar", title: "约拍日历", description: "设置拍照计划，互相提醒")
                FeatureRow(icon: "trophy.fill", title: "共同成就", description: "解锁专属徽章和纪念")
                FeatureRow(icon: "bolt.fill", title: "一键快捷拍摄", description: "无需房间码，直接发起")
            }
            .padding(.top, 32)
        }
    }

    // MARK: - Family Binding Content
    private var familyBindingContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                if appState.familyGroups.isEmpty {
                    unboundFamilyView
                } else {
                    ForEach(appState.familyGroups) { group in
                        FamilyGroupCard(group: group)
                    }

                    AppButton("创建新亲友圈", icon: "plus", style: .outline) {
                        showCreateFamily = true
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }

    private var unboundFamilyView: some View {
        VStack(spacing: 24) {
            // Illustration
            ZStack {
                Circle()
                    .fill(Color.appSecondary.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: "person.3.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.appSecondary)
            }
            .padding(.top, 40)

            VStack(spacing: 12) {
                Text("创建亲友圈")
                    .font(.appTitle2)
                    .foregroundColor(.appTextPrimary)

                Text("与家人朋友组队拍摄，共享相册")
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }

            // Create Button
            AppButton("创建亲友圈", icon: "person.3.fill", style: .secondary) {
                showCreateFamily = true
            }

            // Or Enter Code with Scan
            InviteCodeInputView(
                code: $familyInviteCode,
                placeholder: "输入8位邀请码",
                accentColor: .appSecondary,
                onSubmit: {
                    Task {
                        await joinFamilyGroup(code: familyInviteCode)
                    }
                },
                onScan: {
                    showScanner = true
                }
            )
            .padding(.top, 16)

            // Features
            VStack(spacing: 16) {
                Text("亲友圈专属功能")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                FeatureRow(icon: "photo.stack", title: "家庭相册", description: "组内共享，所有互拍照片自动归集")
                FeatureRow(icon: "chart.bar.fill", title: "群组排行榜", description: "竞争家庭最佳摄影师")
                FeatureRow(icon: "flag.checkered", title: "亲友挑战赛", description: "组内成员PK拍照技术")
                FeatureRow(icon: "person.3.sequence.fill", title: "组队任务", description: "共同完成拍摄任务")
            }
            .padding(.top, 32)
        }
    }

    // MARK: - Actions
    private func handleScannedCode(_ code: String) {
        if selectedTab == 0 {
            coupleInviteCode = code
            Task {
                await acceptCoupleBinding(code: code)
            }
        } else {
            familyInviteCode = code
            Task {
                await joinFamilyGroup(code: code)
            }
        }
    }

    private func acceptCoupleBinding(code: String) async {
        let success = await viewModel.acceptCoupleBinding(code: code)
        if success {
            appState.coupleBinding = viewModel.coupleBinding
            successMessage = "情侣绑定成功！"
            showSuccess = true
            coupleInviteCode = ""
        } else {
            errorMessage = viewModel.error ?? "绑定失败，请检查邀请码是否正确"
            showError = true
        }
    }

    private func joinFamilyGroup(code: String) async {
        let success = await viewModel.joinFamilyGroup(code: code)
        if success {
            appState.familyGroups = viewModel.familyGroups
            successMessage = "成功加入亲友圈！"
            showSuccess = true
            familyInviteCode = ""
        } else {
            errorMessage = viewModel.error ?? "加入失败，请检查邀请码是否正确"
            showError = true
        }
    }
}

// MARK: - Binding Tab Button
struct BindingTabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                Text(title)
                    .font(.appSubheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .appTextSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isSelected ? color : Color.appCard)
            .cornerRadius(12)
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.appAccent)
                .frame(width: 40, height: 40)
                .background(Color.appAccent.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appSubheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)

                Text(description)
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)
            }

            Spacer()
        }
        .padding(16)
        .background(Color.appCard)
        .cornerRadius(12)
    }
}

// MARK: - Couple Binding Card
struct CoupleBindingCard: View {
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.modelRole)
                Text("已绑定")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Text("30天")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)
            }

            // Stats
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text("28")
                        .font(.appTitle2)
                        .foregroundColor(.appTextPrimary)
                    Text("共同拍摄")
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 4) {
                    Text("156")
                        .font(.appTitle2)
                        .foregroundColor(.appTextPrimary)
                    Text("照片数")
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 4) {
                    Text("85.2")
                        .font(.appTitle2)
                        .foregroundColor(.appTextPrimary)
                    Text("平均评分")
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }
                .frame(maxWidth: .infinity)
            }

            // Quick Actions
            HStack(spacing: 12) {
                Button(action: {}) {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                        Text("一键约拍")
                    }
                    .font(.appSubheadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(LinearGradient.modelGradient)
                    .cornerRadius(10)
                }

                Button(action: {}) {
                    HStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle")
                        Text("相册")
                    }
                    .font(.appSubheadline)
                    .foregroundColor(.modelRole)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.modelRole.opacity(0.15))
                    .cornerRadius(10)
                }
            }
        }
        .padding(20)
        .background(Color.appCard)
        .cornerRadius(16)
    }
}

// MARK: - Family Group Card
struct FamilyGroupCard: View {
    let group: FamilyGroup

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "person.3.fill")
                    .foregroundColor(.appSecondary)

                Text(group.name)
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)

                Spacer()

                Text("\(group.memberCount)/\(group.maxMembers)")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)
            }

            // Members preview (placeholder)
            HStack(spacing: -8) {
                ForEach(0..<min(group.memberCount, 4), id: \.self) { i in
                    Circle()
                        .fill(Color.appBackgroundTertiary)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Text("\(i + 1)")
                                .font(.appCaption)
                                .foregroundColor(.appTextSecondary)
                        )
                }
                Spacer()
            }

            HStack(spacing: 12) {
                Button(action: {}) {
                    Text("进入圈子")
                        .font(.appSubheadline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.appSecondary)
                        .cornerRadius(10)
                }
            }
        }
        .padding(20)
        .background(Color.appCard)
        .cornerRadius(16)
    }
}

// MARK: - Create Couple Binding Sheet
struct CreateCoupleBindingSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var inviteCode: String?
    @State private var isLoading = false
    @State private var showCopied = false

    let onCodeGenerated: (String) -> Void
    @ObservedObject var viewModel: UserProfileViewModel

    var body: some View {
        VStack(spacing: 24) {
            Text("情侣绑定")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            if isLoading {
                ProgressView()
                    .tint(.modelRole)
                    .padding(.vertical, 40)
            } else if let code = inviteCode {
                VStack(spacing: 8) {
                    Text("你的邀请码")
                        .font(.appSubheadline)
                        .foregroundColor(.appTextSecondary)

                    Text(code)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.modelRole)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .background(Color.appCard)
                        .cornerRadius(12)
                }

                Text("将邀请码分享给你的另一半")
                    .font(.appCaption)
                    .foregroundColor(.appTextTertiary)

                HStack(spacing: 16) {
                    AppButton(showCopied ? "已复制" : "复制", icon: showCopied ? "checkmark" : "doc.on.doc", style: .outline) {
                        UIPasteboard.general.string = code
                        showCopied = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showCopied = false
                        }
                    }

                    AppButton("显示二维码", icon: "qrcode", style: .model) {
                        dismiss()
                        onCodeGenerated(code)
                    }
                }
            } else {
                VStack(spacing: 16) {
                    Text("点击下方按钮生成邀请码")
                        .font(.appSubheadline)
                        .foregroundColor(.appTextSecondary)

                    AppButton("生成邀请码", icon: "heart.fill", style: .model) {
                        Task {
                            isLoading = true
                            if let code = await viewModel.createCoupleBinding() {
                                inviteCode = code
                            }
                            isLoading = false
                        }
                    }
                }
                .padding(.vertical, 40)
            }

            Spacer()
        }
        .padding(24)
        .background(Color.appBackground)
    }
}

// MARK: - Create Family Group Sheet
struct CreateFamilyGroupSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var groupName = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    let onGroupCreated: (FamilyGroup) -> Void
    @ObservedObject var viewModel: UserProfileViewModel

    var body: some View {
        VStack(spacing: 24) {
            Text("创建亲友圈")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text("圈子名称")
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)

                TextField("例如：全家福", text: $groupName)
                    .font(.appBody)
                    .foregroundColor(.appTextPrimary)
                    .padding()
                    .background(Color.appCard)
                    .cornerRadius(12)
            }

            if let error = errorMessage {
                Text(error)
                    .font(.appCaption)
                    .foregroundColor(.red)
            }

            AppButton(
                isLoading ? "创建中..." : "创建",
                icon: "person.3.fill",
                style: .secondary
            ) {
                Task {
                    isLoading = true
                    errorMessage = nil
                    if let group = await viewModel.createFamilyGroup(name: groupName) {
                        dismiss()
                        onGroupCreated(group)
                    } else {
                        errorMessage = viewModel.error ?? "创建失败，请重试"
                    }
                    isLoading = false
                }
            }
            .disabled(groupName.isEmpty || isLoading)

            Spacer()
        }
        .padding(24)
        .background(Color.appBackground)
    }
}

#Preview {
    BindingView()
        .environmentObject(AppState())
}
