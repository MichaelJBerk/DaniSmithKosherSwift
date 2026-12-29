//
//  GematriaFormat.swift
//  KosherSwift
//
//  Created by Michael Berk on 5/20/26.
//

import Foundation

/// Options controlling how Hebrew numbers (gematria) are formatted.
public struct GematriaFormat: Codable, Equatable, Hashable, Sendable {
	/// Whether to include geresh (`׳`) for single-letter numbers and gershayim (`״`) for multi-letter numbers
	/// (e.g. `"א׳"` and `"תשפ״ד"` when `true`, or `"א"` and `"תשפד"` when `false`).
	public var gershGershayim: Bool

	/// Whether to use final-form letters (`מנצפ״ך`) for numbers ending in 20, 40, 50, 80, or 90
	/// (e.g. `"תש״ף"` when `true`, or `"תש״פ"` when `false`).
	public var finalFormLetters: Bool

	/// Whether to include the thousands digit when formatting Hebrew years
	/// (e.g. `"ה׳ תשפ״ד"` when `true`, or `"תשפ״ד"` when `false`).
	public var longHebrewYears: Bool
	
	/// Creates a gematria format configuration.
	/// - Parameters:
	///   - gershGershayim: Whether to include geresh (`׳`) and gershayim (`״`). Defaults to `true`.
	///   - finalFormLetters: Whether to use final-form letters (`מנצפ״ך`). Defaults to `true`.
	///   - longHebrewYears: Whether to include the thousands digit in Hebrew years. Defaults to `false`.
	public init(gershGershayim: Bool = true, finalFormLetters: Bool = true, longHebrewYears: Bool = false) {
		self.gershGershayim = gershGershayim
		self.finalFormLetters = finalFormLetters
		self.longHebrewYears = longHebrewYears
	}
}
