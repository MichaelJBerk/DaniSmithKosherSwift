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

	@Test func testFormatWeekday() {
		// 2026-04-12 is Sunday (25 Nissan 5786) through 2026-04-18 Saturday (1 Iyar 5786)
		let week = (12...18).map { JewishDate(date: Date(year: 2026, month: 4, day: $0)) }

		// English (non-localized, KosherJava strings)
		#expect(week.map { $0.formatted(.jewishDate.weekday()) } == [
			"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Shabbos"
		])
		#expect(week.map { $0.formatted(.jewishDate.weekday(.wide)) } == [
			"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Shabbos"
		])
		#expect(week.map { $0.formatted(.jewishDate.weekday(.abbreviated)) } == [
			"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sha"
		])

		// Hebrew (non-localized, KosherJava strings)
		#expect(week.map { $0.formatted(.jewishDate.hebrew().weekday()) } == [
			"ראשון", "שני", "שלישי", "רביעי", "חמישי", "ששי", "שבת"
		])
		#expect(week.map { $0.formatted(.jewishDate.weekday(.wide).hebrew()) } == [
			"ראשון", "שני", "שלישי", "רביעי", "חמישי", "ששי", "שבת"
		])
		#expect(week.map { $0.formatted(.jewishDate.hebrew().weekday(.abbreviated)) } == [
			"א׳", "ב׳", "ג׳", "ד׳", "ה׳", "ו׳", "ש׳"
		])

		// Overriding weekday style keeps only the last specified style
		#expect(week[0].formatted(.jewishDate.hebrew().weekday(.wide).weekday(.abbreviated)) == "א׳")
		#expect(week[6].formatted(.jewishDate.weekday(.abbreviated).weekday(.wide)) == "Shabbos")

		// Combined with day, month, year (non-localized)
		let sunday = week[0] // 25 Nisan 5786
		#expect(sunday.formatted(.jewishDate.weekday().day().month().year()) == "Sunday 25 Nisan 5786")
		#expect(sunday.formatted(.jewishDate.weekday(.abbreviated).day().month()) == "Sun 25 Nisan")
		#expect(sunday.formatted(.jewishDate.hebrew().weekday().day().month().year()) == "ראשון כ״ה ניסן תשפ״ו")
		#expect(sunday.formatted(.jewishDate.hebrew().weekday(.abbreviated).day().month()) == "א׳ כ״ה ניסן")
		#expect(sunday.formatted(.jewishDate.hebrew().hebrew(false).weekday()) == "Sunday")

		// Localized Hebrew (uses DateFormatter's localized weekday)
		#expect(sunday.formatted(.jewishDate.hebrew().localize().weekday()) == "יום ראשון")
		#expect(sunday.formatted(.jewishDate.hebrew().localize().weekday(.abbreviated)) == "יום א׳")
		#expect(week[6].formatted(.jewishDate.hebrew().localize().weekday()) == "יום שבת")
		let localizedHebrewFull = sunday.formatted(.jewishDate.hebrew().localize().weekday().day().month().year())
		#expect(localizedHebrewFull.contains("יום ראשון"))
		#expect(localizedHebrewFull.contains("בניסן"))

		// Localized non-Hebrew (uses DateFormatter's localized weekday)
		let localizedShabbos = week[6].formatted(.jewishDate.localize().weekday())
		#expect(localizedShabbos != "Shabbos")
		#expect(!localizedShabbos.isEmpty)
	}

	@Test func testFormatKosherJavaAndGematria() {
		let roshHashana5784 = JewishDate(withJewishYear: 5784, andMonth: .tishrei, andDay: 1)
		let adar1 = JewishDate(withJewishYear: 5784, andMonth: .adar, andDay: 1)
		let nisan = JewishDate(withJewishYear: 5784, andMonth: .nissan, andDay: 15)
		let year5780 = JewishDate(withJewishYear: 5780, andMonth: .tishrei, andDay: 1)

		// English KosherJava format
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava()) == "1 Tishrei, 5784")
		#expect(adar1.formatted(.jewishDate.kosherJava()) == "1 Adar I, 5784")
		#expect(nisan.formatted(.jewishDate.kosherJava()) == "15 Nissan, 5784")
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().day().month()) == "1 Tishrei")
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().month().year()) == "Tishrei, 5784")
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().weekday().day().month().year()) == "Shabbos 1 Tishrei, 5784")

		// Hebrew KosherJava format & GematriaFormat options
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().hebrew()) == "א׳ תשרי תשפ״ד")
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().hebrew().gematriaFormat(.init(gershGershayim: false))) == "א תשרי תשפד")
		#expect(roshHashana5784.formatted(.jewishDate.hebrew().gematriaFormat(.init(gershGershayim: false))) == "א תשרי תשפד")
		#expect(adar1.formatted(.jewishDate.kosherJava().hebrew()) == "א׳ אדר א׳ תשפ״ד")
		#expect(adar1.formatted(.jewishDate.kosherJava().hebrew().gematriaFormat(.init(gershGershayim: false))) == "א אדר א תשפד")
		#expect(roshHashana5784.formatted(.jewishDate.kosherJava().hebrew().gematriaFormat(.init(longHebrewYears: true))) == "א׳ תשרי ה׳ תשפ״ד")
		#expect(year5780.formatted(.jewishDate.kosherJava().hebrew().year()) == "תש״פ")
		#expect(year5780.formatted(.jewishDate.kosherJava().hebrew().gematriaFormat(.init(finalFormLetters: true)).year()) == "תש״ף")
		#expect(roshHashana5784.formatted(.jewishDate.hebrew().gematriaFormat(.init(gershGershayim: false)).weekday(.abbreviated)) == "ש")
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
