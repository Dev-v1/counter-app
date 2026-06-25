#if canImport(SwiftUI)
import SwiftUI

public struct CounterRootView: View {
    @StateObject private var store = CounterStore()
    @State private var sheet: PresentedSheet?

    public init() {}

    public var body: some View {
        TabView(selection: $store.selectedIndex) {
            ForEach(store.counters.indices, id: \.self) { index in
                CounterDetailView(store: store, index: index, sheet: $sheet)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .never))
        .ignoresSafeArea()
        .sheet(item: $sheet) { item in
            switch item {
            case .allCounters:
                AllCountersView(store: store)
            case .settings(let index):
                CounterSettingsView(store: store, index: index) { destination in
                    sheet = destination
                }
            case .reports:
                ReportsView(store: store)
            }
        }
    }
}

enum PresentedSheet: Identifiable, Equatable {
    case allCounters, settings(Int), reports
    var id: String {
        switch self {
        case .allCounters: "allCounters"
        case .settings(let index): "settings-\(index)"
        case .reports: "reports"
        }
    }
}

private enum CounterMetrics {
    static let sheetBackground = Color(red: 0.94, green: 0.94, blue: 0.97)
    static let sectionHeader = Color.secondary.opacity(0.82)
    static let blueAction = Color(red: 0.05, green: 0.54, blue: 0.84)
}

struct CounterDetailView: View {
    @ObservedObject var store: CounterStore
    let index: Int
    @Binding var sheet: PresentedSheet?

    private var counter: Counter { store.counters[index] }
    private var theme: GradientTheme { GradientTheme.all[counter.themeID] }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: theme.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        VStack(spacing: 18) {
                            CircleIcon(systemName: "line.3.horizontal") { sheet = .settings(index) }
                            CircleIcon(systemName: "square.grid.3x3.fill") { sheet = .allCounters }
                            CircleIcon(systemName: "doc.text.magnifyingglass") { sheet = .reports }
                        }
                    }
                    .padding(.top, proxy.safeAreaInsets.top + 78)
                    .padding(.trailing, 28)

                    Spacer().frame(height: 122)

                    Text(counter.title)
                        .font(.system(size: 34, weight: .medium, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)

                    Text(String(format: "%04d", counter.value))
                        .font(.system(size: 104, weight: .bold, design: .rounded))
                        .tracking(4)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.24), radius: 15, y: 8)
                        .lineLimit(1)
                        .minimumScaleFactor(0.45)
                        .padding(.horizontal, 26)
                        .padding(.top, 78)

                    Text(counter.step >= 0 ? "+\(max(1, counter.step))" : "\(counter.step)")
                        .font(.system(size: 43, weight: .regular, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.20), radius: 9, y: 5)
                        .padding(.top, 36)

                    Spacer()

                    controlCluster
                        .padding(.bottom, max(proxy.safeAreaInsets.bottom + 70, 122))
                }
            }
        }
    }

    private var controlCluster: some View {
        HStack(alignment: .bottom, spacing: 34) {
            VStack(spacing: 28) {
                GlassButton(systemName: "arrow.counterclockwise", size: 72) { store.reset(index) }
                GlassButton(text: "−", size: 72) { store.decrement(index) }
            }
            GlassButton(text: "+", size: 164) { store.increment(index) }
        }
        .environment(\.layoutDirection, counter.leftHandedLayout ? .rightToLeft : .leftToRight)
    }
}

struct AllCountersView: View {
    @ObservedObject var store: CounterStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ForEach(store.counters.indices, id: \.self) { index in
                        CounterCard(
                            counter: store.counters[index],
                            theme: GradientTheme.all[store.counters[index].themeID]
                        ) {
                            store.selectedIndex = index
                            dismiss()
                        } minus: {
                            store.decrement(index)
                        } plus: {
                            store.increment(index)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
                .padding(.bottom, 24)
            }
            .background(CounterMetrics.sheetBackground.ignoresSafeArea())
            .navigationTitle("All Counters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { DoneButton { dismiss() } }
        }
        .presentationBackground(CounterMetrics.sheetBackground)
    }
}

struct CounterCard: View {
    let counter: Counter
    let theme: GradientTheme
    let open: () -> Void
    let minus: () -> Void
    let plus: () -> Void

    var body: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
                Text(counter.title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                HStack(alignment: .lastTextBaseline, spacing: 14) {
                    Text(String(format: "%04d", counter.value))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .tracking(2)
                    Text(counter.step >= 0 ? "+\(max(1, counter.step))" : "\(counter.step)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
            }
            .foregroundStyle(.white)
            .contentShape(Rectangle())
            .onTapGesture(perform: open)

            Spacer(minLength: 8)

            HStack(spacing: 14) {
                GlassButton(text: "−", size: 56, action: minus)
                GlassButton(text: "+", size: 56, action: plus)
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, 16)
        .frame(height: 102)
        .background(LinearGradient(colors: theme.colors, startPoint: .leading, endPoint: .trailing))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct CounterSettingsView: View {
    @ObservedObject var store: CounterStore
    let index: Int
    let navigate: (PresentedSheet) -> Void
    @Environment(\.dismiss) private var dismiss
    private var binding: Binding<Counter> { $store.counters[index] }
    private var stepBinding: Binding<Int> {
        Binding(
            get: { max(1, store.counters[index].step) },
            set: { store.counters[index].step = max(1, $0) }
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    settingsSection
                    themeSection
                    optionsSection
                    viewsSection
                    resetSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                .padding(.bottom, 34)
            }
            .background(CounterMetrics.sheetBackground.ignoresSafeArea())
            .navigationTitle(store.counters[index].title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { DoneButton { dismiss() } }
        }
        .presentationBackground(CounterMetrics.sheetBackground)
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Counter Settings")
            RoundedSection {
                SettingsRow(title: "Display title") {
                    TextField("Counter title", text: binding.title)
                        .multilineTextAlignment(.trailing)
                }
                Divider().padding(.leading, 0)
                SettingsRow(title: "Current number") {
                    TextField("0", value: binding.value, formatter: NumberFormatter.counterInteger)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
                Divider().padding(.leading, 0)
                SettingsRow(title: "Change echo tap") {
                    TextField("1", value: stepBinding, formatter: NumberFormatter.counterStep)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
    }

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Theme")
            RoundedSection(padding: 22) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 4), spacing: 14) {
                    ForEach(GradientTheme.all) { theme in
                        Button {
                            store.counters[index].themeID = theme.id
                        } label: {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(LinearGradient(colors: theme.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(height: 52)
                                .overlay {
                                    if theme.id == store.counters[index].themeID {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 28, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .shadow(color: .black.opacity(0.14), radius: 5, y: 2)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Text("The 16 gradient themes are ported from the original UIKit implementation.")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 22)
        }
    }

    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Options")
            RoundedSection {
                ToggleRow("Sound", isOn: binding.soundEnabled)
                Divider()
                ToggleRow("Vibration", isOn: binding.vibrationEnabled)
                Divider()
                ToggleRow("History", isOn: binding.historyEnabled)
                Divider()
                ToggleRow("Left-handed Layout", isOn: binding.leftHandedLayout)
            }
        }
    }

    private var viewsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Views")
            RoundedSection {
                ActionRow("Show all counters", color: CounterMetrics.blueAction) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { navigate(.allCounters) }
                }
                Divider()
                ActionRow("Show reports / history", color: CounterMetrics.blueAction) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { navigate(.reports) }
                }
                Divider()
                ActionRow("Remove Ads", color: CounterMetrics.blueAction) {}
            }
        }
    }

    private var resetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Reset")
            RoundedSection {
                ActionRow("Reset this counter", color: .red) { store.reset(index) }
                Divider()
                ActionRow("Reset all counters", color: .red) { store.resetAll() }
            }
        }
    }
}

struct ReportsView: View {
    @ObservedObject var store: CounterStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader("Summary")
                        RoundedSection {
                            ReportRow(systemName: "list.number", title: "All counters report", trailing: nil, showsChevron: true)
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader("History")
                        RoundedSection {
                            ForEach(store.counters.indices, id: \.self) { index in
                                ReportRow(
                                    systemName: "clock.arrow.circlepath",
                                    title: "\(store.counters[index].title) history",
                                    trailing: "\(store.counters[index].history.count)",
                                    showsChevron: true
                                )
                                if index != store.counters.indices.last { Divider().padding(.leading, 48) }
                            }
                        }
                        Text("History is recorded only when the History option is enabled.")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 22)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                .padding(.bottom, 34)
            }
            .background(CounterMetrics.sheetBackground.ignoresSafeArea())
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { DoneButton { dismiss() } }
        }
        .presentationBackground(CounterMetrics.sheetBackground)
    }
}

extension NumberFormatter {
    static let counterInteger: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        formatter.minimum = 0
        formatter.maximum = 999_999
        return formatter
    }()

    static let counterStep: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        formatter.minimum = 1
        formatter.maximum = 999
        return formatter
    }()
}

struct SectionHeader: View {
    let title: String
    init(_ title: String) { self.title = title }
    var body: some View {
        Text(title)
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundStyle(CounterMetrics.sectionHeader)
            .padding(.horizontal, 22)
    }
}

struct RoundedSection<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder let content: Content
    init(padding: CGFloat = 0, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    var body: some View {
        VStack(spacing: 0) { content }
            .padding(padding)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

struct SettingsRow<Accessory: View>: View {
    let title: String
    @ViewBuilder let accessory: Accessory
    var body: some View {
        HStack {
            Text(title).font(.system(size: 22, weight: .bold))
            Spacer()
            accessory.font(.system(size: 22)).foregroundStyle(.primary)
        }
        .frame(height: 62)
        .padding(.horizontal, 22)
    }
}

struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    init(_ title: String, isOn: Binding<Bool>) { self.title = title; self._isOn = isOn }
    var body: some View {
        Toggle(title, isOn: $isOn)
            .font(.system(size: 22))
            .tint(.green)
            .frame(height: 56)
            .padding(.horizontal, 22)
    }
}

struct ActionRow: View {
    let title: String
    let color: Color
    let action: () -> Void
    init(_ title: String, color: Color, action: @escaping () -> Void) {
        self.title = title
        self.color = color
        self.action = action
    }
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(size: 22)).foregroundStyle(color)
                Spacer()
            }
            .frame(height: 56)
            .padding(.horizontal, 22)
        }
        .buttonStyle(.plain)
    }
}

struct ReportRow: View {
    let systemName: String
    let title: String
    let trailing: String?
    let showsChevron: Bool

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: systemName)
                .font(.system(size: 25, weight: .regular))
                .foregroundStyle(CounterMetrics.blueAction)
                .frame(width: 28)
            Text(title).font(.system(size: 22))
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.system(size: 22))
                    .foregroundStyle(.secondary)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(height: 62)
        .padding(.horizontal, 22)
    }
}

struct DoneButton: ToolbarContent {
    let action: () -> Void
    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Done", action: action)
                .font(.system(size: 20))
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(.white)
                .foregroundStyle(.black)
                .shadow(color: .black.opacity(0.08), radius: 14, y: 8)
        }
    }
}

struct CircleIcon: View {
    let systemName: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(.white.opacity(0.86))
                .frame(width: 54, height: 54)
                .background(.black.opacity(0.22), in: Circle())
                .shadow(color: .black.opacity(0.14), radius: 10, y: 6)
        }
        .buttonStyle(.plain)
    }
}

struct GlassButton: View {
    var systemName: String? = nil
    var text: String? = nil
    let size: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemName {
                    Image(systemName: systemName)
                } else {
                    Text(text ?? "")
                }
            }
            .font(.system(size: size * 0.42, weight: .regular, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(.white.opacity(0.18), in: Circle())
            .overlay(Circle().stroke(.white.opacity(0.28), lineWidth: 1.5))
            .shadow(color: .black.opacity(0.10), radius: 12, y: 8)
        }
        .buttonStyle(.plain)
    }
}

#endif
