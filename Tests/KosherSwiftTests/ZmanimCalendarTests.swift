//
//  ZmanimCalendarTests.swift
//  KosherSwift
//
//  Created by Michael Berk on 1/13/26
//
import Testing
import KosherSwift
import Foundation

struct ZmanimCalendarTests {
	let nycLocation = GeoLocation(lat: 40.7580, lng: -73.9855, timezone: .init(identifier: "America/New_York")!)
	let chicagoLocation = GeoLocation(lat: 41.8818, lng: -87.6232, timezone: .init(identifier: "America/Chicago")!)


	typealias NextHavdalaArguments = (startDate: Date, expectedDate: Date, inIsrael: Bool)
	@Test(arguments: [
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 1, day: 11),
			expectedDate: Date(year: 2026, month: 1, day: 17),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 3, day: 31),
			expectedDate: Date(year: 2026, month: 4, day: 4),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 5, day: 21),
			expectedDate: Date(year: 2026, month: 5, day: 23),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 11),
			expectedDate: Date(year: 2026, month: 9, day: 13),
			inIsrael: false	
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 11),
			expectedDate: Date(year: 2025, month: 4, day: 14),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 1, day: 11),
			expectedDate: Date(year: 2026, month: 1, day: 17),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 3, day: 31),
			expectedDate: Date(year: 2026, month: 4, day: 2),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 5, day: 21),
			expectedDate: Date(year: 2026, month: 5, day: 23),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 11),
			expectedDate: Date(year: 2026, month: 9, day: 13),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 11),
			expectedDate: Date(year: 2025, month: 4, day: 13),
			inIsrael: true
		),
	])
	func testNextHavdala(arguments: NextHavdalaArguments) {
		var actualDate = arguments.startDate
		while (actualDate != arguments.expectedDate) {
			let actualHavdala = ZmanimCalendar(location: nycLocation, date: actualDate).nextHavdala(inIsreal: arguments.inIsrael)
			let expectedHavdala = ZmanimCalendar(location: nycLocation, date: arguments.expectedDate).havdalah()
			#expect(actualHavdala == expectedHavdala)	
			actualDate = Calendar.current.date(byAdding: .day, value: 1, to: actualDate)!
		}
	}

	@Test(arguments: [
		NextHavdalaArguments(
			startDate: Date(year:2026, month: 12, day: 22), 
			expectedDate: Date(year:2026, month: 12, day: 22), 
			inIsrael: false),
		NextHavdalaArguments(
			startDate: Date(year: 2028, month: 12, day: 11),
			expectedDate: Date(year: 2028, month: 12, day: 15),
			inIsrael: false
		),
		//Make sure erev rosh chodesh doesn't count
		NextHavdalaArguments(
			startDate: Date(year:2026, month: 11, day: 9), 
			expectedDate: Date(year:2026, month: 11, day: 13), 
			inIsrael: false),
		//Make sure Erev Chanukah doesn't count
		NextHavdalaArguments(
			startDate: Date(year:2026, month: 12, day: 1), 
			expectedDate: Date(year:2026, month: 12, day: 4), 
			inIsrael: false),
		
		//The following test cases are adapted from the havdala cases

		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 1, day: 11),
			expectedDate: Date(year: 2026, month: 1, day: 16),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 4, day: 2),
			expectedDate: Date(year: 2026, month: 4, day: 2),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 5, day: 22),
			expectedDate: Date(year: 2026, month: 5, day: 22),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 12),
			expectedDate: Date(year: 2026, month: 9, day: 12),
			inIsrael: false	
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 11),
			expectedDate: Date(year: 2026, month: 9, day: 11),
			inIsrael: false
		),
		//Test Erev Yom Tov on Shabbos outside Israel
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 11),
			expectedDate: Date(year: 2025, month: 4, day: 11),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 12),
			expectedDate: Date(year: 2025, month: 4, day: 12),
			inIsrael: false
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 13),
			expectedDate: Date(year: 2025, month: 4, day: 13),
			inIsrael: false
		),


		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 1, day: 11),
			expectedDate: Date(year: 2026, month: 1, day: 16),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 3, day: 31),
			expectedDate: Date(year: 2026, month: 4, day: 1),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 4, day: 2),
			expectedDate: Date(year: 2026, month: 4, day: 3),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 5, day: 22),
			expectedDate: Date(year: 2026, month: 5, day: 22),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 11),
			expectedDate: Date(year: 2026, month: 9, day: 11),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2026, month: 9, day: 12),
			expectedDate: Date(year: 2026, month: 9, day: 12),
			inIsrael: true
		),

		//Test Erev Yom Tov on Shabbos in Israel
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 11),
			expectedDate: Date(year: 2025, month: 4, day: 11),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 12),
			expectedDate: Date(year: 2025, month: 4, day: 12),
			inIsrael: true
		),
		NextHavdalaArguments(
			startDate: Date(year: 2025, month: 4, day: 13),
			expectedDate: Date(year: 2025, month: 4, day: 18),
			inIsrael: true
		),


	])
	func testNextCandleLightingDate(arguments: NextHavdalaArguments) {
		var testDate = arguments.startDate
		while (testDate != arguments.expectedDate) {
			let actualCandleLighting = ZmanimCalendar(location: nycLocation, date: testDate).nextCandleLighting(timeOffset: nil, inIsrael: arguments.inIsrael)
			let expectedCandleLighting = ZmanimCalendar(location: nycLocation, date: arguments.expectedDate).nextCandleLighting(timeOffset: nil, inIsrael: arguments.inIsrael)
			#expect(actualCandleLighting == expectedCandleLighting)
			testDate = Calendar.current.date(byAdding: .day, value: 1, to: testDate)!
		}
	}

	@Test
	func testCandleLightingChicago() {
		let testDate = Date(year: 2026, month: 12, day: 22)
		// let expectedDate = Date(year: 2026, month: 12, day: 25)

		let actualDate = ZmanimCalendar(location: chicagoLocation, date: testDate).nextCandleLighting()!
		let comps = Calendar.current.dateComponents([.year, .month, .day], from: actualDate)
		#expect(comps.year == 2026)
		#expect(comps.month == 12)
		#expect(comps.day == 25)
	}

	@Test
	func testHavdalaChicago() {
		let testDate = Date(year: 2026, month: 12, day: 22)

		let actualDate = ZmanimCalendar(location: chicagoLocation, date: testDate).nextHavdala(inIsreal: false)!
		let comps = Calendar.current.dateComponents([.year, .month, .day], from: actualDate)
		#expect(comps.year == 2026)
		#expect(comps.month == 12)
		#expect(comps.day == 26)
	}


}
