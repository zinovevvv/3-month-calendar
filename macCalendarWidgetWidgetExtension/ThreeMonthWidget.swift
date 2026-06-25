import WidgetKit
import SwiftUI

// MARK: - Timeline

struct CalendarEntry: TimelineEntry {
    let date: Date
}

struct CalendarProvider: TimelineProvider {
    func placeholder(in context: Context) -> CalendarEntry { CalendarEntry(date: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (CalendarEntry) -> Void) {
        completion(CalendarEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CalendarEntry>) -> Void) {
        let cal = Calendar.current
        let tomorrow = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: Date())!)
        completion(Timeline(entries: [CalendarEntry(date: Date())], policy: .after(tomorrow)))
    }
}

// MARK: - Widget

@main
struct macCalendarWidgetBundle: WidgetBundle {
    var body: some Widget { ThreeMonthCalendarWidget() }
}

struct ThreeMonthCalendarWidget: Widget {
    let kind = "ThreeMonthCalendarWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CalendarProvider()) { entry in
            ThreeMonthCalendarView(entry: entry)
                .containerBackground(.background, for: .widget)
                .widgetURL(URL(string: "macCalendarWidget://openCalendar")!)
        }
        .configurationDisplayName("Three Month Calendar")
        .description("Previous, current, and next month. Tap to open Calendar.")
        .supportedFamilies([.systemMedium])
    }
}

// MARK: - Root view

struct ThreeMonthCalendarView: View {
    let entry: CalendarEntry

    var body: some View {
        GeometryReader { geo in
            let hPad: CGFloat = 3
            let divArea: CGFloat = (8 + 1 + 8) * 2   // 2 dividers × (padding+line+padding)
            let avail = geo.size.width - hPad * 2 - divArea
            // Center column gets 40%, each side gets 30%
            let sideW  = (avail * 0.30).rounded()
            let centerW = avail - sideW * 2

            HStack(alignment: .top, spacing: 0) {
                MonthView(offset: -1, today: entry.date)
                    .frame(width: sideW)
                Divider()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                MonthView(offset: 0, today: entry.date)
                    .frame(width: centerW)
                Divider()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                MonthView(offset: 1, today: entry.date)
                    .frame(width: sideW)
            }
            .padding(.horizontal, hPad)
            .padding(.vertical, 5)
        }
    }
}

// MARK: - Month column

struct MonthView: View {
    let offset: Int
    let today: Date

    private let cal = Calendar.current
    private var isCurrent: Bool { offset == 0 }

    private var target: Date {
        cal.date(byAdding: .month, value: offset, to: today) ?? today
    }

    private var headerText: String {
        // All three columns show only the month name — no year — so they
        // render at the same visual size without minimumScaleFactor kicking in.
        // Add short year suffix only when the month crosses a year boundary.
        let crossesYear = cal.component(.year, from: target) != cal.component(.year, from: today)
        let fmt = DateFormatter()
        fmt.dateFormat = crossesYear ? "MMM yy" : "MMMM"
        return fmt.string(from: target).uppercased()
    }


    // Weekday symbols in locale-correct order, with weekend flag.
    // veryShortWeekdaySymbols: index 0 = Sunday, 6 = Saturday (Gregorian).
    private var weekdayHeaders: [(label: String, isWeekend: Bool)] {
        let syms = cal.veryShortWeekdaySymbols
        let firstIdx = cal.firstWeekday - 1
        let indices = Array(firstIdx..<7) + Array(0..<firstIdx)
        return indices.map { i in (label: syms[i], isWeekend: i == 0 || i == 6) }
    }

    // Always 6 rows × 7 columns = 42 cells
    private var weeks: [[Date?]] {
        guard
            let start = cal.date(from: cal.dateComponents([.year, .month], from: target)),
            let count = cal.range(of: .day, in: .month, for: target)?.count
        else { return Array(repeating: Array(repeating: nil, count: 7), count: 6) }

        let lead = (cal.component(.weekday, from: start) - cal.firstWeekday + 7) % 7
        var flat: [Date?] = Array(repeating: nil, count: lead)
        for d in 0..<count { flat.append(cal.date(byAdding: .day, value: d, to: start)) }
        while flat.count < 42 { flat.append(nil) }
        return stride(from: 0, to: 42, by: 7).map { Array(flat[$0..<$0 + 7]) }
    }

    private var cellHeight: CGFloat { 15 }
    private var rowSpacing: CGFloat { 3 }

    var body: some View {
        VStack(alignment: .center, spacing: 0) {

            // ── Month name ──────────────────────────────────────
            Text(headerText)
                .font(.system(size: 11, weight: isCurrent ? .bold : .regular, design: .rounded))
                .foregroundStyle(isCurrent ? Color.accentColor : Color.secondary.opacity(0.80))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer().frame(height: 5)

            // ── Weekday letter headers ──────────────────────────
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    let h = weekdayHeaders[i]
                    Text(h.label)
                        .font(.system(size: 7.5, weight: .medium))
                        .foregroundStyle(
                            h.isWeekend
                                ? Color.red.opacity(isCurrent ? 0.80 : 0.60)
                                : Color.secondary.opacity(isCurrent ? 0.70 : 0.55)
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 10)
                }
            }

            Spacer().frame(height: 4)

            // ── Date rows ───────────────────────────────────────
            VStack(spacing: rowSpacing) {
                ForEach(0..<6, id: \.self) { wi in
                    HStack(spacing: 0) {
                        ForEach(0..<7, id: \.self) { di in
                            if let date = weeks[wi][di] {
                                DayCell(date: date, today: today, isCurrent: isCurrent,
                                        cellHeight: cellHeight)
                            } else {
                                Color.clear
                                    .frame(maxWidth: .infinity)
                                    .frame(height: cellHeight)
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Day cell

struct DayCell: View {
    let date: Date
    let today: Date
    let isCurrent: Bool
    let cellHeight: CGFloat
    private let cal = Calendar.current

    private var isToday: Bool { cal.isDate(date, inSameDayAs: today) }
    private var label: String { "\(cal.component(.day, from: date))" }
    private var isWeekend: Bool {
        let wd = cal.component(.weekday, from: date)
        return wd == 1 || wd == 7
    }

    var body: some View {
        ZStack {
            if isToday {
                // Explicit fixed size so the circle is always large enough
                // for 2-digit text. SwiftUI doesn't clip HStack children,
                // so a slight horizontal overflow between cells is invisible.
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 17, height: 17)
            }
            Text(label)
                .font(.system(
                    size: isCurrent ? 9 : 8,
                    weight: isToday ? .semibold : .regular,
                    design: .rounded
                ))
                .foregroundStyle(
                    isToday                   ? Color.white
                    : !isCurrent && isWeekend ? Color.red.opacity(0.45)
                    : !isCurrent              ? Color.secondary.opacity(0.65)
                    : isWeekend               ? Color.red.opacity(0.75)
                    :                           Color.primary
                )
        }
        .frame(maxWidth: .infinity)
        .frame(height: cellHeight)
    }
}

// MARK: - Preview

#Preview(as: .systemMedium) {
    ThreeMonthCalendarWidget()
} timeline: {
    CalendarEntry(date: .now)
}
