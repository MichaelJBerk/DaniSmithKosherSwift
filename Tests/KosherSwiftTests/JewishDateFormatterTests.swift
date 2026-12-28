//
//  JewishDateFormatterTests.swift
//  KosherSwift
//
//  Created by Michael Berk on 3/11/26.
//
import Testing 
import KosherSwift
import Foundation



struct JewishDateFormatterTests {

	@Test func testFormatDate() {

		#expect(JewishDate(date: .init(year: 2026, month: 3, day: 12)).formatted(.jewishDate) == "23 Adar 5786")
		let nisanDate = JewishDate(date: Date(year: 2026, month: 4, day: 12))
		#expect(nisanDate.formatted(.jewishDate.hebrew()) == "כ״ה ניסן תשפ״ו")
		#expect(nisanDate.formatted(.jewishDate.hebrew().localize()) == "כ״ה בניסן תשפ״ו")
		#expect(nisanDate.formatted(.jewishDate.hebrew().month()) == "ניסן")
		#expect(nisanDate.formatted(.jewishDate.hebrew().year()) == "תשפ״ו")
		#expect(nisanDate.formatted(.jewishDate.hebrew().day()) == "כ״ה")
		#expect(nisanDate.formatted(.jewishDate.hebrew().month().year()) == "ניסן תשפ״ו")
		#expect(nisanDate.formatted(.jewishDate.hebrew().day().month()) == "כ״ה ניסן")
		#expect(nisanDate.formatted(.jewishDate.hebrew().day().year()) == "כ״ה תשפ״ו")

		#expect(JewishDate(date: .init(year: 1955, month: 5, day: 30)).formatted(.jewishDate.year().hebrew()) == "תשט״ו")

		#expect(JewishDate(date: .init(year: 2022, month: 3, day: 15)).formatted(.jewishDate.month()) == "Adar II")

		#expect(JewishDate(withJewishYear: 5785, andMonth: .tishrei, andDay: 1).formatted(.jewishDate.localize()).contains("Tishrei"))
		
	}
	
	@Test func testHebrewFormatterMonth() {
		let dec11 = Date(year: 2026, month: 12, day: 11)
		let roshChodeshTevet = JewishDate(date: dec11)
		let hebDateFormatter = HebrewDateFormatter(hebrewFormat: true)
		let monthText = hebDateFormatter.formatMonth(roshChodeshTevet)
		#expect(monthText == "טבת")
		#expect(hebDateFormatter.formatMonth(JewishCalendar(date: dec11)) == monthText)
		#expect(hebDateFormatter.formatMonth(JewishCalendar(withJewishYear: 5787, andMonth: .teves, andDay: 1)) == monthText)
	}
	
	@Test func testOmerFormat() {
		#expect(1.formatted(.omer(style: .long(nusach: .ashkenaz))) == "הַיּוֹם יוֹם אֶחָד בָּעוֹמֶר: ")
		#expect(1.formatted(.omer(style: .short())) == "Omer 1")
		#expect(1.formatted(.omer(style: .short(hebrew: true))) == "א׳ בעומר")
		#expect(1.formatted(.omer(style: .short(hebrew: true, gematria: .init(gershGershayim: false)))) == "א בעומר")
		#expect(32.formatted(.omer(style: .short(hebrew: true, gematria: .init(gershGershayim: false)))) == "לב בעומר")
		#expect(32.formatted(.omer(style: .short(hebrew: true, gematria: .init(gershGershayim: true)))) == "ל״ב בעומר")
		#expect(33.formatted(.omer(style: .long(nusach: .ashkenaz))) ==  "הַיּוֹם שְׁלֹשָׁה וּשְׁלֹשִׁים יוֹם, שֶׁהֵם אַרְבָּעָה שָׁבוּעוֹת וַחֲמִשָּׁה יָמִים בָּעוֹמֶר: ")
		#expect(33.formatted(.omer(style: .long(nusach: .sefard))) ==  "הַיּוֹם שְׁלֹשָׁה וּשְׁלֹשִׁים יוֹם, שֶׁהֵם אַרְבָּעָה שָׁבוּעוֹת וַחֲמִשָּׁה יָמִים לָעוֹמֶר: ")
		#expect(33.formatted(.omer(style: .long(nusach: .mizrach))) == "הַיּוֹם שְׁלֹשָׁה וּשְׁלֹשִׁים יוֹם לָעֹמֶר, שֶׁהֵם אַרְבָּעָה שָׁבוּעוֹת וַחֲמִשָּׁה יָמִים:")
		#expect(33.formatted(.omer(style: .kabbalah(includeHTML: true))) == "<b>נהל</b> הוד שבהוד <b>אֱלֹהִים</b> ו")
		#expect(33.formatted(.omer(style: .kabbalah())) == "נהל הוד שבהוד אֱלֹהִים ו")
	}

}
