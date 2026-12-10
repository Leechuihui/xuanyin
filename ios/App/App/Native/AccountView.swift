import SwiftUI

/// Login / register sheet, matching the site's account flow.
struct AuthSheet: View {
    @ObservedObject private var api = APIClient.shared
    @Environment(\.dismiss) private var dismiss

    @State private var mode: Mode = .login
    @State private var account = ""
    @State private var email = ""
    @State private var password = ""
    @State private var remember = true
    @State private var busy = false
    @State private var error: String?

    enum Mode { case login, register }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Text("玄音台")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(YTM.text)
                        .padding(.top, 24)

                    Text(mode == .login ? L("auth.loginHint") : L("auth.registerHint"))
                        .font(.system(size: 14))
                        .foregroundStyle(YTM.textDim)

                    VStack(spacing: 12) {
                        field(L("auth.account"), text: $account, keyboard: .default)
                        if mode == .register {
                            field(L("auth.email"), text: $email, keyboard: .emailAddress)
                        }
                        secureField(L("auth.password"), text: $password)
                    }
                    .padding(.top, 8)

                    if mode == .login {
                        Toggle(L("auth.remember"), isOn: $remember)
                            .font(.system(size: 14))
                            .foregroundStyle(YTM.textDim)
                            .tint(YTM.violet)
                    }

                    if let error {
                        Text(error)
                            .font(.system(size: 13))
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }

                    Button(action: submit) {
                        HStack {
                            if busy { ProgressView().tint(YTM.onAccent) }
                            Text(mode == .login ? L("auth.login") : L("auth.register"))
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundStyle(YTM.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(YTM.violet, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(busy || account.isEmpty || password.isEmpty)

                    Button {
                        withAnimation { mode = mode == .login ? .register : .login }
                        error = nil
                    } label: {
                        Text(mode == .login ? L("auth.toRegister") : L("auth.toLogin"))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(YTM.textDim)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
            .background(YTM.bg)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.close")) { dismiss() }
                        .foregroundStyle(YTM.text)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func field(_ placeholder: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .font(.system(size: 15))
            .foregroundStyle(YTM.text)
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(YTM.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func secureField(_ placeholder: String, text: Binding<String>) -> some View {
        SecureField(placeholder, text: text)
            .font(.system(size: 15))
            .foregroundStyle(YTM.text)
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(YTM.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func submit() {
        busy = true
        error = nil
        Task {
            do {
                if mode == .login {
                    try await api.login(account: account, password: password, remember: remember)
                } else {
                    try await api.register(username: account, email: email, password: password)
                }
                busy = false
                dismiss()
            } catch {
                busy = false
                self.error = error.localizedDescription
            }
        }
    }
}

/// Profile screen: account info, counts, sign out.
struct AccountView: View {
    @ObservedObject private var api = APIClient.shared
    @ObservedObject private var member = Membership.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showAuth = false
    @State private var showMembership = false
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let user = api.user {
                        avatar(user)
                        Text(user.username)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(YTM.text)
                        if let email = user.email {
                            Text(email)
                                .font(.system(size: 13))
                                .foregroundStyle(YTM.textDim)
                        }

                        HStack(spacing: 12) {
                            statCard(L("account.favorites"), "\(api.counts.favorites)")
                            statCard(L("account.history"), "\(api.counts.history)")
                        }
                        .padding(.top, 6)

                        Button { showMembership = true } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 16))
                                    .foregroundStyle(YTM.violetBright)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L("settings.membership"))
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(YTM.text)
                                    Text(L(member.effectiveTier.titleKey))
                                        .font(.system(size: 12))
                                        .foregroundStyle(YTM.textDim)
                                }
                                Spacer(minLength: 0)
                                Text(member.isActive ? L("member.active") : L("member.upgrade"))
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(member.isActive ? YTM.violetBright : YTM.onAccent)
                                    .padding(.horizontal, 12)
                                    .frame(height: 26)
                                    .background(
                                        member.isActive ? YTM.chip : YTM.violet,
                                        in: Capsule()
                                    )
                            }
                            .padding(14)
                            .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)

                        VStack(spacing: 0) {
                            row(L("library.favorites"), "star")
                            Divider().overlay(YTM.divider)
                            row(L("library.history"), "clock.arrow.circlepath")
                            Divider().overlay(YTM.divider)
                            row(L("library.notifications"), "bell")
                        }
                        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .padding(.top, 8)

                        Button {
                            confirmLogout = true
                        } label: {
                            Text(L("account.logout"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    } else {
                        Text(L("account.notLoggedIn"))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(YTM.text)
                            .padding(.top, 60)
                        Text(L("account.loginHint"))
                            .font(.system(size: 14))
                            .foregroundStyle(YTM.textDim)
                        Button { showAuth = true } label: {
                            Text(L("account.login"))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(YTM.onAccent)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(YTM.violet, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 12)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(YTM.bg)
            .navigationTitle(L("account.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .sheet(isPresented: $showAuth) { AuthSheet() }
            .sheet(isPresented: $showMembership) { MembershipView() }
            .confirmationDialog(L("account.logoutConfirm"), isPresented: $confirmLogout, titleVisibility: .visible) {
                Button(L("account.logout"), role: .destructive) {
                    Task { await api.logout(); dismiss() }
                }
                Button(L("common.cancel"), role: .cancel) {}
            }
        }
        .preferredColorScheme(.dark)
    }

    private func avatar(_ user: XYUser) -> some View {
        ZStack {
            Circle().fill(YTM.surfaceHigh)
            Text(String(user.username.prefix(1)).uppercased())
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(YTM.text)
        }
        .frame(width: 88, height: 88)
        .padding(.top, 20)
    }

    private func statCard(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(YTM.text)
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(YTM.textDim)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 76)
        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func row(_ title: String, _ icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundStyle(YTM.textDim)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(YTM.text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(YTM.textFaint)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
    }
}
