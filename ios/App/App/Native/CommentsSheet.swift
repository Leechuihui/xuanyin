import SwiftUI

/// Comment thread for a video, backed by /api/comments/<id>.
struct CommentsSheet: View {
    let videoId: String
    @ObservedObject private var api = APIClient.shared
    @Environment(\.dismiss) private var dismiss
    @State private var items: [CommentItem] = []
    @State private var draft = ""
    @State private var loading = true
    @State private var sending = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Group {
                    if loading {
                        ProgressView().tint(YTM.textDim)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if items.isEmpty {
                        empty(L("comments.empty"), L("comments.emptyHint"))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(items) { c in
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 8) {
                                            Text(c.username ?? "匿名")
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(YTM.text)
                                            if let at = c.at {
                                                Text(at)
                                                    .font(.system(size: 11))
                                                    .foregroundStyle(YTM.textFaint)
                                            }
                                        }
                                        Text(c.body)
                                            .font(.system(size: 14))
                                            .foregroundStyle(YTM.text.opacity(0.9))
                                            .multilineTextAlignment(.leading)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                }
                            }
                        }
                    }
                }

                if api.isLoggedIn {
                    composer
                } else {
                    Text(L("comments.loginRequired"))
                        .font(.system(size: 13))
                        .foregroundStyle(YTM.textDim)
                        .padding(.vertical, 16)
                }
            }
            .background(YTM.bg)
            .navigationTitle(L("comments.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .task {
                items = await api.comments(videoId: videoId)
                loading = false
            }
        }
        .preferredColorScheme(.dark)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField(L("comments.placeholder"), text: $draft, axis: .vertical)
                .font(.system(size: 14))
                .foregroundStyle(YTM.text)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(YTM.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

            Button {
                let body = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !body.isEmpty, !sending else { return }
                sending = true
                Task {
                    if await api.addComment(videoId: videoId, body: body) {
                        draft = ""
                        items = await api.comments(videoId: videoId)
                    }
                    sending = false
                }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(draft.isEmpty ? YTM.textFaint : YTM.text)
            }
            .buttonStyle(.plain)
            .disabled(draft.isEmpty || sending)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(YTM.bg)
        .overlay(alignment: .top) {
            Rectangle().fill(YTM.divider).frame(height: 0.5)
        }
    }
}
