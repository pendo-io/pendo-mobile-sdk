import SwiftUI

struct EventLogView: View {
    @EnvironmentObject private var pendo: PendoService
    @State private var filter: PendoLogEntry.Kind?
    @State private var search = ""

    private var entries: [PendoLogEntry] {
        pendo.log.filter { entry in
            (filter == nil || entry.kind == filter) &&
            (search.isEmpty || entry.title.localizedCaseInsensitiveContains(search) ||
             (entry.detail?.localizedCaseInsensitiveContains(search) ?? false))
        }
    }

    private var exportText: String {
        let formatter = ISO8601DateFormatter()
        return entries.map { "\(formatter.string(from: $0.date)) [\($0.kind.rawValue)] \($0.title) \($0.detail ?? "")" }
            .joined(separator: "\n")
    }

    var body: some View {
        List {
            Section {
                Picker("Type", selection: $filter) {
                    Text("All").tag(PendoLogEntry.Kind?.none)
                    ForEach([PendoLogEntry.Kind.sdk, .track, .info, .warning, .error], id: \.self) { kind in
                        Text(kind.rawValue).tag(Optional(kind))
                    }
                }
                .pickerStyle(.segmented)
            }
            if entries.isEmpty {
                Text("No matching entries.").foregroundStyle(.secondary)
            }
            ForEach(entries) { LogRow(entry: $0) }
        }
        .navigationTitle("Activity log")
        .searchable(text: $search)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                ShareLink(item: exportText) { Image(systemName: "square.and.arrow.up") }
                    .disabled(entries.isEmpty)
                Button(role: .destructive) { pendo.clearLog() } label: { Image(systemName: "trash") }
                    .accessibilityLabel("Clear log")
            }
        }
    }
}

struct LogRow: View {
    let entry: PendoLogEntry

    private var color: Color {
        switch entry.kind {
        case .sdk: return .blue
        case .track: return .purple
        case .info: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Text(entry.kind.rawValue)
                    .font(.caption2.monospaced().bold())
                    .foregroundStyle(color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
                Text(entry.title).font(.subheadline.weight(.medium)).lineLimit(1)
                Spacer()
                Text(entry.date, style: .time).font(.caption2).foregroundStyle(.secondary)
            }
            if let detail = entry.detail {
                Text(detail).font(.caption.monospaced()).foregroundStyle(.secondary).lineLimit(3)
            }
        }
        .padding(.vertical, 2)
    }
}
