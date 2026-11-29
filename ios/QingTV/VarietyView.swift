import SwiftUI

/// 综艺仓库：豆瓣综艺榜 + 常青综艺快捷入口，点开直接进详情页播放
struct VarietyView: View {
    @EnvironmentObject var store: Store
    @State private var items: [DoubanItem] = []
    @State private var start = 0
    @State private var loading = false
    @State private var msg = "加载中…"
    @State private var playTarget: PlayTarget?

    private let hPad: CGFloat = 12
    private let gap: CGFloat = 10

    private let hot: [String] = [
        "奔跑吧", "极限挑战", "向往的生活", "王牌对王牌", "你好星期六",
        "歌手", "披荆斩棘", "乘风破浪", "中国好声音", "天赐的声音",
        "声生不息", "大侦探", "密室大逃脱", "脱口秀大会", "喜剧之王单口季",
        "非诚勿扰", "变形计", "爸爸去哪儿", "花儿与少年", "中餐厅",
        "亲爱的客栈", "明星大侦探", "我是歌手", "我们的歌",
    ]

    var body: some View {
        NavigationView {
            GeometryReader { geo in
                let cw = max(80, (geo.size.width - hPad * 2 - gap * 2) / 3)
                let ch = cw * 1.48

                ZStack {
                    BrandBackground()

                    VStack(spacing: 0) {
                        HStack(spacing: 6) {
                            Text("🎬").font(.footnote)
                            Text("综艺仓库")
                                .font(.footnote.bold())
                                .foregroundColor(Theme.warm)
                            Spacer()
                            Text(msg).font(.caption2).foregroundColor(Theme.dim).lineLimit(1)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 4)

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                hotRow
                                if items.isEmpty {
                                    if loading { skeleton(cw: cw, ch: ch) }
                                } else {
                                    grid(cw: cw, ch: ch)
                                    pager
                                }
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .navigationTitle("综艺")
                .navigationBarTitleDisplayMode(.large)
                .fullScreenCover(item: $playTarget) { t in
                    MovieView(title: t.title, pic: t.pic, rate: t.rate,
                              doubanID: t.doubanID, kind: t.kind)
                        .environmentObject(store)
                }
                .task { if items.isEmpty { load() } }
                .tint(Theme.accent)
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - 常青综艺

    private var hotRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("常青综艺")
                .font(.footnote.bold())
                .foregroundColor(Theme.dim)
                .padding(.horizontal, hPad)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(hot, id: \.self) { t in
                        Button {
                            playTarget = PlayTarget(title: t, pic: "", rate: "", doubanID: "", kind: "tv")
                        } label: {
                            Text(t)
                                .font(.footnote.bold())
                                .padding(.horizontal, 13).padding(.vertical, 8)
                                .background(Theme.card)
                                .foregroundColor(Theme.text)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Theme.warm.opacity(0.35), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, hPad)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: - 榜单

    private func grid(cw: CGFloat, ch: CGFloat) -> some View {
        let rows: [[DoubanItem]] = stride(from: 0, to: items.count, by: 3).map {
            Array(items[$0 ..< min($0 + 3, items.count)])
        }
        return VStack(spacing: 14) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: gap) {
                    Spacer(minLength: 0)
                    ForEach(row) { it in
                        Button {
                            playTarget = PlayTarget(title: it.name, pic: it.pic, rate: it.rate,
                                                    doubanID: it.id, kind: "tv")
                        } label: {
                            card(it, cw: cw, ch: ch)
                        }
                        .buttonStyle(.plain)
                        .frame(width: cw)
                    }
                    if row.count < 3 {
                        ForEach(0 ..< (3 - row.count), id: \.self) { _ in
                            Color.clear.frame(width: cw, height: 1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 10)
    }

    private func card(_ it: DoubanItem, cw: CGFloat, ch: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topTrailing) {
                NetImage(url: it.pic)
                    .frame(width: cw, height: ch)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1))
                if !it.rate.isEmpty && it.rate != "0" {
                    Text(it.rate)
                        .font(.caption2.bold())
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(Theme.warm)
                        .foregroundColor(.black)
                        .clipShape(Capsule())
                        .padding(5)
                }
            }
            Text(it.name)
                .font(.caption)
                .foregroundColor(Theme.text)
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.85)
                .frame(width: cw, alignment: .leading)
        }
        .frame(width: cw)
    }

    private func skeleton(cw: CGFloat, ch: CGFloat) -> some View {
        VStack(spacing: 14) {
            ForEach(0..<3, id: \.self) { _ in
                HStack(spacing: gap) {
                    Spacer(minLength: 0)
                    ForEach(0..<3, id: \.self) { _ in
                        VStack(alignment: .leading, spacing: 6) {
                            Skeleton(height: ch).frame(width: cw)
                            Skeleton(height: 10).frame(width: cw)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.top, 10)
    }

    private var pager: some View {
        HStack(spacing: 16) {
            Button { start = max(0, start - 20); load() } label: {
                Label("上一页", systemImage: "chevron.left").font(.footnote)
            }
            .buttonStyle(.plain)
            .disabled(start == 0)
            .opacity(start == 0 ? 0.35 : 1)

            Text("第 \(start / 20 + 1) 页").font(.caption2).foregroundColor(Theme.dim)

            Button { start += 20; load() } label: {
                Label("下一页", systemImage: "chevron.right").font(.footnote)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 22)
    }

    private func load() {
        guard !loading else { return }
        loading = true
        msg = "加载中…"
        let st = start
        Task {
            let r = await Douban.list(type: "tv", tag: "综艺", start: st)
            await MainActor.run {
                items = r
                msg = r.isEmpty ? "没拉到综艺，稍后再试" : "第 \(st / 20 + 1) 页 · \(r.count) 部"
                loading = false
            }
        }
    }
}
