import SwiftUI

// «Сейчас» (как в Android и вебе): сводка дня, плитки «Сегодня» и «Просроченное»,
// ниже — все дела плитками по сферам; нажатие раскрывает плитку.
struct NowView: View {
    @State var data: NowData
    @State private var openToday = true
    @State private var openOverdue = false
    @State private var selected: String? = nil

    init(data: NowData) { _data = State(initialValue: data) }

    var todayList: [Task] { data.tasks.filter { $0.due == data.today }.sorted { ($0.time ?? "99") < ($1.time ?? "99") } }
    var overdueList: [Task] { data.tasks.filter { ($0.due ?? "9999") < data.today } }
    var spheres: [(String, [Task])] {
        var order: [String] = []
        for t in data.tasks where !order.contains(t.sphere) { order.append(t.sphere) }
        return order.map { s in (s, data.tasks.filter { $0.sphere == s }) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(fullDate(data.today)).font(.subheadline).foregroundStyle(.secondary)
                    Spacer()
                    Text("Неудобно?").font(.subheadline).foregroundStyle(.secondary)
                }.padding(.top, 8)
                Text("Сейчас").font(.system(size: 44, weight: .regular))
                HStack(spacing: 8) {
                    Label("Сделано: \(data.doneToday)", systemImage: "checkmark")
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.delaContainer, in: Capsule())
                }.padding(.top, 4)

                HStack(spacing: 12) {
                    if !todayList.isEmpty {
                        Tile(name: "Сегодня", count: todayList.count, next: todayList.first?.title ?? "", accent: .delaPrimary, on: openToday) { openToday.toggle() }
                    }
                    if !overdueList.isEmpty {
                        Tile(name: "Просроченное", count: overdueList.count, next: overdueList.first?.title ?? "", accent: .delaError, on: openOverdue) { openOverdue.toggle() }
                    }
                }.padding(.top, 16)

                if openToday && !todayList.isEmpty { section("Сегодня", todayList) }
                if openOverdue && !overdueList.isEmpty { section("Просроченное", overdueList) }

                SectionTitle(text: "По сферам", count: data.tasks.count).padding(.top, 16)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 8) {
                    ForEach(spheres, id: \.0) { s, list in
                        Tile(name: s, count: list.count, next: list.first?.title ?? "", accent: sphereColor(s), on: selected == s) {
                            selected = selected == s ? nil : s
                        }
                    }
                }
                if let s = selected, let list = spheres.first(where: { $0.0 == s })?.1 { section(s, list, showSphere: false) }
            }
            .padding(.horizontal, 20).padding(.bottom, 40)
        }
    }

    @ViewBuilder func section(_ title: String, _ list: [Task], showSphere: Bool = true) -> some View {
        SectionTitle(text: title, count: list.count).padding(.top, 12)
        VStack(spacing: 4) {
            ForEach(list) { t in
                TaskRow(task: t, today: data.today, showSphere: showSphere) {
                    withAnimation { data.tasks.removeAll { $0.id == t.id }; data.doneToday += 1 }
                }
            }
        }
    }
}

struct SectionTitle: View {
    let text: String; let count: Int
    var body: some View {
        HStack(spacing: 8) {
            Text(text).font(.title3.weight(.medium))
            Text("\(count)").font(.caption.weight(.medium)).padding(.horizontal, 8).padding(.vertical, 3)
                .background(Color(.tertiarySystemFill), in: Capsule())
        }
    }
}

struct Tile: View {
    let name: String; let count: Int; let next: String; let accent: Color; let on: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Circle().fill(accent).frame(width: 12, height: 12)
                    Text(name).font(.headline).lineLimit(1).minimumScaleFactor(0.75)
                    Spacer()
                    if on { Image(systemName: "chevron.up").font(.caption) }
                }
                Text("\(count)").font(.system(size: 34, weight: .medium))
                Text(next).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .padding(.horizontal, 16).padding(.vertical, 18)
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
            .background(accent.opacity(on ? 0.30 : 0.14), in: RoundedRectangle(cornerRadius: on ? 32 : 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct TaskRow: View {
    let task: Task; let today: String; let showSphere: Bool
    let onDone: () -> Void
    var meta: String {
        [showSphere ? task.label : nil, task.due.flatMap { $0 == today ? nil : ruDate($0, today: today) }].compactMap { $0 }.joined(separator: " · ")
    }
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onDone) {
                Circle().strokeBorder(sphereColor(task.sphere), lineWidth: 3).frame(width: 26, height: 26)
                    .frame(width: 44, height: 44)
            }.buttonStyle(.plain).accessibilityLabel("Сделано")
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title).font(.body)
                if !meta.isEmpty { Text(meta).font(.subheadline).foregroundStyle(.secondary) }
            }
            Spacer()
            if let t = task.time { Text(t).font(.subheadline.weight(.semibold)).foregroundStyle(Color.delaPrimary) }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(Color.delaSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
