//
//  JewishDateFormatter.swift
//  KosherSwift
//
//  Created by Michael Berk on 3/11/26.
//

import Foundation

public extension JewishDate {
	/// A structure that creates a string representation of a Jewish date instance
	struct FormatStyle: Codable, Copyable {

		/// Options for formatting the day of the week
		public enum WeekdayStyle: Codable, Hashable, Sendable {
			/// Full weekday name (e.g. "ראשון", "שבת", "Sunday", "Shabbos"; or localized such as "יום ראשון")
			case wide
			/// Abbreviated weekday name (e.g. "א׳", "ש׳", "Sun", "Sha"; or localized such as "יום א׳")
			case abbreviated
		}

		enum DateItems: Codable, Hashable, Sendable {
			case day
			case month
			case year
		}
		private var dateItems: Set<DateItems> = []
		private var weekdayStyle: WeekdayStyle?

		///Determines if the output should be in Hebrew
		var inHebrew: Bool

		///Determines if the text of the string should be localized.
		var shouldLocalize: Bool


		/// Initializes the FormatStyle
		/// - Parameter hebrew: Determines if the output should be in Hebrew. Defaults to `false`.
		/// - Parameter localized: Determines if the text of the string should be localized.  See ``localize(_:)`` for more information.
		public init(hebrew: Bool = false, localized: Bool = false) {
			self.inHebrew = hebrew
			self.shouldLocalize = localized
		}

		/// FormatString for date components (day, month, year) to be given to the HebrewDateFormatter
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

		///FormatString to be given to the HebrewDateFormatter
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

		///Modifies the Jewish date format style to return the date in Hebrew
		public func hebrew(_ value: Bool = true) -> Self {
			var newFS = self
			newFS.inHebrew = value
			return newFS
		}

		///Modifies the Jewish date format style to localize the output. 
		/// 
		///For example, the 23rd of Adar in 5786 would return "כ״ג באדר תשפ״ו" if set to `true`, and "כ״ג אדר תשפ״ו" if set to `false`. 
		public func localize(_ value: Bool = true) -> Self {
			var newFS = self
			newFS.shouldLocalize = value
			return newFS
		}

		///Modifies the Jewish date format style to include the date
		public func day() -> Self {
			var newFS = self
			newFS.dateItems.insert(.day)
			return newFS
		}

		///Modifies the Jewish date format style to inlcude the month
		public func month()-> Self {
			var newFS = self
			newFS.dateItems.insert(.month)
			return newFS
		}

		///Modifies the Jewish date format style to include the year
		public func year()-> Self {
			var newFS = self
			newFS.dateItems.insert(.year)
			return newFS
		}

		///Modifies the Jewish date format style to include the day of the week
		/// - Parameter style: The weekday format style (`.wide` or `.abbreviated`). Defaults to `.wide`.
		public func weekday(_ style: WeekdayStyle = .wide) -> Self {
			var newFS = self
			newFS.weekdayStyle = style
			return newFS
		}
	}
}

extension JewishDate.FormatStyle: Foundation.FormatStyle {
	public func format(_ value: JewishDate) -> String {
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
				return (try? HebrewDateFormatter(hebrewFormat: true).formatHebrewNumber(number)) ?? ""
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
	func formatted() -> String {
		Self.FormatStyle().format(self)
	}

	func formatted<F:Foundation.FormatStyle>(_ style: F) -> F.FormatOutput where F.FormatInput == JewishDate {
		style.format(self)
	}
}
public extension FormatStyle where Self == JewishDate.FormatStyle {
	static var jewishDate: Self {
		.init(hebrew: false, localized: false)
	}
}
