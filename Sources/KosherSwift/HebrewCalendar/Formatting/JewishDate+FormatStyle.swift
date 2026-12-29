//
//  JewishDate+FormatStyle.swift
//  KosherSwift
//
//  Created by Michael Berk on 3/11/26.
//

import Foundation

public extension JewishDate {
	/// A format style that converts a ``JewishDate`` into a localized or KosherJava-formatted string representation.
	///
	/// When no component modifiers (``day()``, ``month()``, ``year()``, or ``weekday(_:)``) are specified,
	/// the style formats the day, full month name, and year (for example, `"23 Adar 5786"` or `"כ״ה ניסן תשפ״ו"`).
	/// Specifying one or more component modifiers outputs only those components.
	///
	/// By default, dates are formatted using `DateFormatter` with the Hebrew calendar. Use ``kosherJava(_:)`` for
	/// KosherJava-compatible month spellings, Hebrew gematria, and English punctuation, or ``gematriaFormat(_:)`` to
	/// customize Hebrew number formatting (geresh/gershayim, final form letters, and long Hebrew years).
	///
	/// ## Examples
	/// ```swift
	/// let date = JewishDate(withJewishYear: 5784, andMonth: .tishrei, andDay: 1)
	/// date.formatted(.jewishDate)                                                       // "01 Tishrei 5784"
	/// date.formatted(.jewishDate.kosherJava())                                          // "1 Tishrei, 5784"
	/// date.formatted(.jewishDate.kosherJava().hebrew())                                 // "א׳ תשרי תשפ״ד"
	/// date.formatted(.jewishDate.kosherJava().hebrew().gematriaFormat(.init(gershGershayim: false))) // "א תשרי תשפד"
	/// date.formatted(.jewishDate.weekday())                                             // "Shabbos"
	/// date.formatted(.jewishDate.hebrew().weekday(.abbreviated))                        // "ש׳"
	/// date.formatted(.jewishDate.hebrew().localize().weekday())                         // "יום שבת"
	/// ```
	struct FormatStyle: Codable, Copyable {

		/// Options for formatting the day of the week.
		public enum WeekdayStyle: Codable, Hashable, Sendable {
			/// Full weekday name (e.g. `"ראשון"`, `"שבת"`, `"Sunday"`, `"Shabbos"`, or localized such as `"יום ראשון"`).
			case wide
			/// Abbreviated weekday name (e.g. `"א׳"`, `"ש׳"`, `"Sun"`, `"Sha"`, or localized such as `"יום א׳"`).
			case abbreviated
		}

		enum DateItems: Codable, Hashable, Sendable {
			case day
			case month
			case year
		}
		private var dateItems: Set<DateItems> = []
		private var weekdayStyle: WeekdayStyle?

		/// Determines if the output should be in Hebrew.
		var inHebrew: Bool

		/// Determines if the text of the string should be localized via `DateFormatter`.
		var shouldLocalize: Bool

		/// Determines if KosherJava formatting rules (month spellings, Hebrew gematria, and punctuation) should be used instead of `DateFormatter`.
		var useKosherJava: Bool

		/// Gematria options for formatting Hebrew numbers (geresh/gershayim, final form letters, and long Hebrew years).
		var gematriaFormat: GematriaFormat?


		/// Initializes the format style.
		/// - Parameters:
		///   - hebrew: Determines if the output should be in Hebrew. Defaults to `false`.
		///   - localized: Determines if the text of the string should be localized. See ``localize(_:)`` for more information. Defaults to `false`.
		///   - kosherJava: Determines if KosherJava formatting rules should be used instead of `DateFormatter`. See ``kosherJava(_:)`` for more information. Defaults to `false`.
		///   - gematriaFormat: Optional gematria formatting options for Hebrew numbers. See ``gematriaFormat(_:)`` for more information. Defaults to `nil`.
		public init(hebrew: Bool = false, localized: Bool = false, kosherJava: Bool = false, gematriaFormat: GematriaFormat? = nil) {
			self.inHebrew = hebrew
			self.shouldLocalize = localized
			self.useKosherJava = kosherJava
			self.gematriaFormat = gematriaFormat
		}

		/// Format string for date components (day, month, year) passed to `DateFormatter`.
		private var dateItemsFormatString: String {
			let useDefaultDateItems = dateItems.isEmpty && weekdayStyle == nil
			var strings: [String] = []
			if dateItems.contains(.day) || useDefaultDateItems {
				strings.append("dd")
			}
			if dateItems.contains(.month) || useDefaultDateItems {
				strings.append("MMMM")
			}
			if dateItems.contains(.year) || useDefaultDateItems {
				strings.append("yyyy")
			}
			return strings.joined(separator: " ")
		}

		/// Format string including weekday and date components passed to `DateFormatter`.
		fileprivate var formatStringForFormatter: String {
			var strings: [String] = []
			if let weekdayStyle {
				strings.append(weekdayStyle == .wide ? "EEEE" : "EEE")
			}
			let dateString = dateItemsFormatString
			if !dateString.isEmpty {
				strings.append(dateString)
			}
			return strings.joined(separator: " ")
		}

		/// Modifies the Jewish date format style to return the date in Hebrew.
		/// - Parameter value: Whether to format in Hebrew. Defaults to `true`.
		public func hebrew(_ value: Bool = true) -> Self {
			var newFS = self
			newFS.inHebrew = value
			return newFS
		}

		/// Modifies the Jewish date format style to localize the output using `DateFormatter`.
		///
		/// For example, the 23rd of Adar in 5786 returns `"כ״ג באדר תשפ״ו"` when `true`, and `"כ״ג אדר תשפ״ו"` when `false`.
		/// When combined with ``weekday(_:)``, localized mode uses system weekday names (such as `"יום ראשון"` or `"Saturday"`)
		/// instead of KosherJava's weekday names (such as `"ראשון"` or `"Shabbos"`).
		///
		/// > Note: Localization takes precedence over ``kosherJava(_:)`` and ``gematriaFormat(_:)``.
		/// - Parameter value: Whether to localize the output. Defaults to `true`.
		public func localize(_ value: Bool = true) -> Self {
			var newFS = self
			newFS.shouldLocalize = value
			return newFS
		}

		/// Modifies the Jewish date format style to include the day of the month.
		public func day() -> Self {
			var newFS = self
			newFS.dateItems.insert(.day)
			return newFS
		}

		/// Modifies the Jewish date format style to include the month.
		public func month()-> Self {
			var newFS = self
			newFS.dateItems.insert(.month)
			return newFS
		}

		/// Modifies the Jewish date format style to include the year.
		public func year()-> Self {
			var newFS = self
			newFS.dateItems.insert(.year)
			return newFS
		}

		/// Modifies the Jewish date format style to include the day of the week.
		///
		/// When ``localize(_:)`` is `false` (the default), KosherJava weekday names are used:
		/// - English: `"Sunday"`–`"Friday"`, `"Shabbos"` (`.wide`), or `"Sun"`–`"Fri"`, `"Sha"` (`.abbreviated`).
		/// - Hebrew: `"ראשון"`–`"ששי"`, `"שבת"` (`.wide`), or `"א׳"`–`"ו׳"`, `"ש׳"` (`.abbreviated`, respecting ``gematriaFormat(_:)``).
		///
		/// When ``localize(_:)`` is `true`, `DateFormatter`'s localized weekday format (`EEEE` / `EEE`) is used instead.
		///
		/// If no other components (``day()``, ``month()``, or ``year()``) are specified, only the weekday is returned.
		/// - Parameter style: The weekday format style (`.wide` or `.abbreviated`). Defaults to `.wide`.
		public func weekday(_ style: WeekdayStyle = .wide) -> Self {
			var newFS = self
			newFS.weekdayStyle = style
			return newFS
		}

		/// Modifies the Jewish date format style to use KosherJava formatting rules instead of `DateFormatter`.
		///
		/// When enabled (and ``localize(_:)`` is `false`), uses KosherJava's month spellings (e.g. `"Nissan"`, `"Teves"`, `"חשון"`, `"סיון"`),
		/// Hebrew gematria numbers, and `"d MMMM, yyyy"` English punctuation (e.g. `"1 Tishrei, 5784"` or `"א׳ תשרי תשפ״ד"`).
		/// - Parameter value: Whether to use KosherJava formatting rules. Defaults to `true`.
		public func kosherJava(_ value: Bool = true) -> Self {
			var newFS = self
			newFS.useKosherJava = value
			return newFS
		}

		/// Modifies the gematria formatting options used for Hebrew numbers (geresh/gershayim, final form letters, and long Hebrew years).
		///
		/// Applies when ``hebrew(_:)`` is `true` and ``localize(_:)`` is `false` (for days, years, and abbreviated Hebrew weekdays).
		/// - Parameter value: The ``GematriaFormat`` configuration to apply.
		public func gematriaFormat(_ value: GematriaFormat) -> Self {
			var newFS = self
			newFS.gematriaFormat = value
			return newFS
		}
	}
}

extension JewishDate.FormatStyle: Foundation.FormatStyle {
	private var effectiveGematria: GematriaFormat {
		gematriaFormat ?? GematriaFormat(gershGershayim: true, finalFormLetters: false, longHebrewYears: false)
	}

	public func format(_ value: JewishDate) -> String {
		if !shouldLocalize, useKosherJava || (inHebrew && gematriaFormat != nil) {
			return formatWithKosherJava(value)
		}
		if !shouldLocalize, let weekdayStyle {
			let weekdayString = formatWeekday(for: value, style: weekdayStyle)
			let dateFormat = dateItemsFormatString
			guard !dateFormat.isEmpty else {
				return weekdayString
			}
			let dateString = formatWithDateFormatter(value, formatString: dateFormat)
			return "\(weekdayString) \(dateString)"
		}
		return formatWithDateFormatter(value, formatString: formatStringForFormatter)
	}

	private func formatWithKosherJava(_ value: JewishDate) -> String {
		let gematria = effectiveGematria
		let formatter = HebrewDateFormatter(
			hebrewFormat: inHebrew,
			useLongHebrewYears: gematria.longHebrewYears,
			useGershGershayim: gematria.gershGershayim,
			useFinalFormLetters: gematria.finalFormLetters
		)
		let useDefaultDateItems = dateItems.isEmpty && weekdayStyle == nil
		let includeDay = dateItems.contains(.day) || useDefaultDateItems
		let includeMonth = dateItems.contains(.month) || useDefaultDateItems
		let includeYear = dateItems.contains(.year) || useDefaultDateItems

		var parts: [String] = []
		if let weekdayStyle {
			parts.append(formatWeekday(for: value, style: weekdayStyle))
		}
		if includeDay {
			let dayString = inHebrew
				? ((try? formatter.formatHebrewNumber(value.day)) ?? "\(value.day)")
				: "\(value.day)"
			parts.append(dayString)
		}
		if includeMonth {
			let monthString = formatter.formatMonth(value)
			if !inHebrew && includeYear {
				parts.append("\(monthString),")
			} else {
				parts.append(monthString)
			}
		}
		if includeYear {
			let yearString = inHebrew
				? ((try? formatter.formatHebrewNumber(value.year)) ?? "\(value.year)")
				: "\(value.year)"
			parts.append(yearString)
		}
		return parts.joined(separator: " ")
	}

	private func formatWithDateFormatter(_ value: JewishDate, formatString: String) -> String {
		let formatter = DateFormatter()
		formatter.calendar = .init(identifier: .hebrew)
		//Use autoupdatingCurrent when not hebrew so AM/PM doesn't appear when localized, etc
		formatter.locale = inHebrew ? .init(identifier: "he") : .autoupdatingCurrent
		formatter.dateStyle = .short
		formatter.timeStyle = .none
		if shouldLocalize {
			formatter.setLocalizedDateFormatFromTemplate(formatString)
		} else {
			formatter.dateFormat = formatString
		}
		return HebrewDateFormatter().formatDate(value, formatter: formatter)
	}

	private func formatWeekday(for value: JewishDate, style: WeekdayStyle) -> String {
		let dayOfWeek = value.dow.rawValue
		if inHebrew {
			switch style {
			case .wide:
				return HebrewDateFormatter._hebrewDaysOfWeek[dayOfWeek - 1]
			case .abbreviated:
				let number = dayOfWeek == 7 ? 300 : dayOfWeek
				let formatter = HebrewDateFormatter(hebrewFormat: true, useGershGershayim: effectiveGematria.gershGershayim)
				return (try? formatter.formatHebrewNumber(number)) ?? ""
			}
		}
		let names = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Shabbos"]
		let name = names[dayOfWeek - 1]
		switch style {
		case .wide:
			return name
		case .abbreviated:
			return String(name.prefix(3))
		}
	}
}
public extension JewishDate {
	/// Formats this Jewish date using the default ``FormatStyle`` (`"dd MMMM yyyy"` in English).
	func formatted() -> String {
		Self.FormatStyle().format(self)
	}

	/// Formats this Jewish date using the specified `FormatStyle`.
	/// - Parameter style: The format style to apply.
	func formatted<F:Foundation.FormatStyle>(_ style: F) -> F.FormatOutput where F.FormatInput == JewishDate {
		style.format(self)
	}
}
public extension FormatStyle where Self == JewishDate.FormatStyle {
	/// The default format style for formatting a ``JewishDate``.
	static var jewishDate: Self {
		.init(hebrew: false, localized: false)
	}
}
