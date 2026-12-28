//
//  JewishMonth.swift
//  YidKitiOS
//
//  Created by Daniel Smith on 12/19/23.
//

import Foundation

///A protocol for types that can represent a date on the Hebrew Calendar
public protocol JewishDateRepresentable {
    ///The gregorian date that the value occurs on 
    var gregDate: Date { get }
    ///The Jewish month
    var month: JewishMonth { get }
    ///The Jewish day of month
    var day: Int { get }
    ///The Jewish year
    var year: Int { get }
    ///The day of the week
    var dow: DayOfWeek { get }
    ///Value indicating if the year the calendar is set to is a Jewish leap year
    /// 
    /// Years 3, 6, 8, 11, 14, 17 and 19 in the 19-year cycle are leap years.
    var isJewishLeapYear: Bool {get}
    
    /// Calculate the number of days of the Jewish month in the year that the calendar is currently set to.
    /// - Parameter month: the month to calculate the days for
    func getDaysInJewishMonth(month: JewishMonth) -> Int 
}

///Internal protocol for types that wrap `JewishDate`s, such as ``JewishCalendar`` and ``MoladDate``
protocol JewishDateWrapper: JewishDateRepresentable {
    var jewishDate: JewishDate {get}
}
extension JewishDateWrapper {
    public var isJewishLeapYear: Bool {
        jewishDate.isJewishLeapYear
    }

    public var gregDate: Date {
        jewishDate.gregDate
    }

    public var month: JewishMonth {
        jewishDate.month
    }

    public var day: Int {
        jewishDate.day
    }

    public var year: Int {
        jewishDate.year
    }

    public var dow: DayOfWeek {
        jewishDate.dow
    }
}

public extension JewishDateRepresentable {
    func getDaysInJewishMonth(month: JewishMonth) -> Int { JewishDate.getDaysInJewishMonth(month: month, year: year) }
}

/// A structure representing a date on the Hebrew calendar.
/// 
/// Please note that the calendar does not currently support dates prior to 1/1/1 Gregorian. Also keep in mind that the Gregorian calendar started on October 15, 1582, so any calculations prior to that are suspect (at least from a Gregorian perspective). While 1/1/1 Gregorian and forward are technically supported, any calculations prior to Hillel II's (Hakatan's) calendar (4119 in the Jewish Calendar / 359 CE Julian as recorded by Rav Hai Gaon) would be just an approximation. See the [KosherJava Documentation](https://kosherjava.com/zmanim/docs/api/com/kosherjava/zmanim/hebrewcalendar/JewishDate.html) for more information
public struct JewishDate: Comparable, JewishDateRepresentable, Codable, Hashable, Sendable {

    public let gregDate: Date
    public let month: JewishMonth
    public let day: Int
    public let year: Int
    public let dow: DayOfWeek
    public let isJewishLeapYear: Bool
    
    /// Initalizes a JewishDate based on a given date on the secular calendar
    /// - Parameters:
    ///   - date: The Gregorian date to calculate the Jewish date for
    ///   - includeTime: Whether or not time should be stripped from the incoming date. Defaults to `false`.
    public init(date: Date, includeTime: Bool = false) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Calendar.current.timeZone
        let components = DateComponents(year: date.year, month: date.month, day: date.day, hour: includeTime ? date.hour : 0, minute: includeTime ? date.minute : 0, second: includeTime ? date.second : 0)
        self.gregDate = cal.date(from: components)!
                
        var hebCal = Calendar(identifier: .hebrew)
        hebCal.timeZone = Calendar.current.timeZone
        
        self.year = hebCal.component(.year, from: gregDate)
        self.isJewishLeapYear = JewishDate.isJewishLeapYear(year)
        self.month = JewishMonth.fromSwiftCalMonth(month: hebCal.component(.month, from: gregDate), isLeapYear: self.isJewishLeapYear)

        self.day = hebCal.component(.day, from: gregDate)
        self.dow = DayOfWeek(rawValue: Calendar.current.dateComponents([.weekday], from: gregDate).weekday!)!
    }
    
    public init(withJewishYear year: Int, andMonth month: JewishMonth, andDay day: Int) {
        var hebCal = Calendar(identifier: .hebrew)
        hebCal.timeZone = Calendar.current.timeZone
        
        let gregDate = hebCal.date(from: DateComponents(year: year, month: month.toSwiftCalMonth(JewishDate.isJewishLeapYear(year)), day: day))!
        self.init(date: gregDate)
    }
    
    public static func == (lhs: JewishDate, rhs: JewishDate) -> Bool {
        return lhs.gregDate == rhs.gregDate
    }
    
    public static func < (lhs: JewishDate, rhs: JewishDate) -> Bool {
        return lhs.gregDate < rhs.gregDate
    }

    //Keep the methods to add/subtract years separate to make the documentation simpler

    /// Create a clone of the struct, adding a number of years
    /// 
    /// - Parameters:
    ///     - years: The number of years to be added to the date
    ///     - useAdarAlephForLeapYear: Determine which Adar the new date will occur on if the resulting year is a leap year. This will be ignored if the month is not set to Adar.
    /// 
    /// If the current month is Adar on a non-leap year, and the year after the addition will be a leap year, passing `true` to the `useAdarAlephForLeapYear` parameter will set the month to Adar I, and passing `false` will forward it to Adar II. The `useAdarAlephForLeapYear` parameter will be ignored if the current month is not Adar. If the current year is a leap year and it is currently Adar I or Adar II and the year it is being increased to is also a leap year, the same Adar will be used. If it is being increased to a non-leap year, the month will be set to Adar. 
    /// 
    ///> Note:It is important to keep in mind when calculating *yahrzits* that are on the 30th and the target year only has 29 days, that the date will be set to the 29th, something that may nt be desirable.
    public func addYears(_ years: Int, useAdarAlephForLeapYear: Bool) -> JewishDate {
        precondition(years >= 1, "The number of years to add has to be greater than zero. Use minusYears to subtract years.")
        return addingYears(years, useAdarAlephForLeapYear: useAdarAlephForLeapYear)
    }
     
    /// Create a clone of the struct, subtracting a number of years
    /// 
    /// - Parameters:
    ///     - years: The number of years to be subtracted from the date
    ///     - useAdarAlephForLeapYear: Determine which Adar the new date will occur on if the resulting year is a leap year. This will be ignored if the month is not set to Adar.
    /// 
    /// If the current month is Adar on a non-leap year, and the year after the subtraction will be a leap year, passing `true` to the `useAdarAlephForLeapYear` parameter will set the month to Adar I, and passing `false` will set it to Adar II. The `useAdarAlephForLeapYear` parameter will be ignored if the current month is not Adar on a non leap-year. If the current year is a leap year and it is currently Adar I or Adar II and the year it is being decreased to is also a leap year, the same Adar will be used. If it is being decreased to a non-leap year, the month will be set to Adar. 
    public func subtractYears(_ years: Int, useAdarAlephForLeapYear: Bool) -> JewishDate {
        precondition(years >= 1, "The number of years to subtract has to be greater than zero.")
        return addingYears(-years, useAdarAlephForLeapYear: useAdarAlephForLeapYear)
    }

    private func addingYears(_ years: Int, useAdarAlephForLeapYear: Bool) -> JewishDate {
        let targetYear = year + years
        let targetIsLeap = JewishDate.isJewishLeapYear(targetYear)
        let targetMonth: JewishMonth
        if month == .adar && !isJewishLeapYear && targetIsLeap {
            targetMonth = useAdarAlephForLeapYear ? .adar : .adar2
        } else {
            // Adar II clamps to Adar in a non-leap year
            let lastMonth: JewishMonth = targetIsLeap ? .adar2 : .adar
            targetMonth = month.rawValue > lastMonth.rawValue ? lastMonth : month
        }
        let targetDay = min(day, JewishDate.getDaysInJewishMonth(month: targetMonth, year: targetYear))
        return JewishDate(withJewishYear: targetYear, andMonth: targetMonth, andDay: targetDay)
    }
}

extension JewishDate {
    static func moladToAbsDate(chalakim: Double) -> Int {
      return Int((chalakim / Double(chalakimPerDay)) + Double(jewishEpoch))
    }

    static func getLastDayOfGregorianMonth(month: Int, year: Int) -> Int {
        switch (month) {
          case 2:
            if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
              return 29;
            } else {
              return 28;
            }
          case 4, 6, 9, 11:
            return 30;
          default:
            return 31;
        }
      }

    private static func jewishDateToAbsDate(jewishDate: JewishDate) -> Int{
        let elapsed = getDaysSinceStartOfJewishYear(jewishDate: jewishDate)
        // add elapsed days this year + Days in prior years + Days elapsed before absolute year 1
        let jewCalElapsed = getJewishCalendarElapsedDays(year: jewishDate.year)
        let ret = elapsed + jewCalElapsed + jewishEpoch;
        return ret
      }
    
    static func gregorianDateToAbsDate(year: Int, month: Int, day: Int) -> Int {
       var absDate = day
        for m in stride(from: month - 1, to: 0, by: -1) {
            absDate += getLastDayOfGregorianMonth(month: m, year: year)
        }
        
       let ret = absDate // days this year
           +
       365 * (year - 1) // days in previous years ignoring leap days
           +
           ((year - 1) ~/ 4) // Julian leap days before this year
           -
           ((year - 1) ~/ 100) // minus prior century years
           +
          ((year - 1) ~/ 400) // plus prior years divisible by 400
        
        return ret
     }
    
     static func gregorianDateToAbsDate(date: Date) -> Int {
        let comp = Calendar.current.dateComponents([.year, .month, .day], from: date)
        
         return gregorianDateToAbsDate(year: comp.year!, month: comp.month!, day: comp.day!)
      }
    
    static func absDateToDate(absDate: Int) -> Date {
        let (year, month, day) = absDateToGregorian(absDate: absDate)
        return Date(year: year, month: month, day: day)
    }
    
    static func absDateToGregorian(absDate: Int) -> (year: Int, month: Int, day: Int) {
        var year = absDate ~/ 366 // Search forward year by year from approximate year
        while absDate >= gregorianDateToAbsDate(year: year + 1, month: 1, day: 1) {
          year += 1
        }

        var month = 1 // Search forward month by month from January
        while absDate > gregorianDateToAbsDate(year: year, month: month, day: getLastDayOfGregorianMonth(month: month, year: year)) {
          month += 1
        }

//        let dayOfMonth = absDate - gregorianDateToAbsDate(date: Calendar.current.date(from: DateComponents(year: year, month: month, day: 1))!) + 1
        let toSub = gregorianDateToAbsDate(year: year, month: month, day: 1)
        let day = absDate - toSub + 1
        return (year, month, day)
      }
    
    static func isJewishLeapYear(_ year: Int) -> Bool {
        ((7 * year) + 1) % 19 < 7
    }

    
    private static func getLastMonthOfJewishYear(_ year: Int) -> JewishMonth {
        isJewishLeapYear(year) ? .adar2 : .adar
    }
    
    var lastMonthOfJewishYear: JewishMonth { JewishDate.getLastMonthOfJewishYear(year) }


    private static func getDaysInJewishYear(_ year: Int) -> Int {
        getJewishCalendarElapsedDays(year: year + 1) -
        getJewishCalendarElapsedDays(year: year);
    }
    
    var daysInJewishYear: Int { JewishDate.getDaysInJewishYear(year) }

    private static func isCheshvanLong(year: Int) -> Bool {
        return getDaysInJewishYear(year) % 10 == 5
    }
    
    var isCheshvanLong: Bool { JewishDate.isCheshvanLong(year: year) }
    
    private static func isKislevShort(year: Int) -> Bool {
        return getDaysInJewishYear(year) % 10 == 3
    }
    
    var isKislevShort: Bool { JewishDate.isKislevShort(year: year) }

    private static func getJewishCalendarElapsedDays(year: Int) -> Int {
        let chalakimSince = getChalakimSinceMoladTohu(year: year, month: .tishrei);
        let moladDay = chalakimSince ~/ chalakimPerDay
        let moladParts = Int(chalakimSince - Double(moladDay) * Double(chalakimPerDay))
        return addDechiyos(year: year, moladDay: moladDay, moladParts: moladParts);
    }
    
    var jewishCalendarElapsedDays: Int { JewishDate.getJewishCalendarElapsedDays(year: year) }
    
    private static func addDechiyos(year: Int, moladDay: Int, moladParts: Int) -> Int {
        var roshHashanaDay = moladDay // if no dechiyos
        // delay Rosh Hashana for the dechiyos of the Molad - new moon 1 - Molad Zaken, 2- GaTRaD 3- BeTuTaKFoT
        if moladParts >= 19440 || ((moladDay % 7) == 2 && moladParts >= 9924 && !isJewishLeapYear(year)) || ((moladDay % 7) == 1 && moladParts >= 16789 && isJewishLeapYear(year - 1)) {
            // in a year following a leap year - end Dechiya of BeTuTaKFoT
            roshHashanaDay += 1 // Then postpone Rosh HaShanah one day
        }
        // start 4th Dechiya - Lo ADU Rosh - Rosh Hashana can't occur on A- sunday, D- Wednesday, U - Friday
        if (roshHashanaDay % 7) == 0 || (roshHashanaDay % 7) == 3 || (roshHashanaDay % 7) == 5 {
            // or Friday - end 4th Dechiya - Lo ADU Rosh
            roshHashanaDay = roshHashanaDay + 1 // Then postpone it one (more) day
        }
        return roshHashanaDay
    }

    private static func getJewishMonthOfYear(year: Int, month: JewishMonth) -> Int {
        let isLeapYear = isJewishLeapYear(year);
        return (month.rawValue + (isLeapYear ? 6 : 5)) % (isLeapYear ? 13 : 12) + 1
      }
    
    static func getChalakimSinceMoladTohu(year: Int, month: JewishMonth) -> Double {
        // Jewish lunar month = 29 days, 12 hours and 793 chalakim
        // chalakim since Molad Tohu BeHaRaD - 1 day, 5 hours and 204 chalakim
        let monthOfYear = getJewishMonthOfYear(year: year, month: month)
        let monthsElapsed = (
            (235 * ((year - 1) ~/ 19)) // Months in complete 19 year lunar (Metonic) cycles so far
            +
            (12 * ((year - 1) % 19)) // Regular months in this cycle
            +
            ((7 * ((year - 1) % 19) + 1) ~/ 19) // Leap months this cycle
            +
            (monthOfYear -
                1)) // add elapsed months till the start of the molad of the month
        // return chalakim prior to BeHaRaD + number of chalakim since
        return Double(chalakimMoladTohu) + (chalakimPerMonth * Double(monthsElapsed))
      }
    
    private static func getDaysSinceStartOfJewishYear(jewishDate: JewishDateRepresentable) -> Int {
        var elapsedDays = jewishDate.day
        
        // Before Tishrei (from Nissan to Tishrei), add days in prior months
        if jewishDate.month.rawValue < JewishMonth.tishrei.rawValue {
            // this year before and after Nisan.
            
            for m in JewishMonth.tishrei.rawValue...getLastMonthOfJewishYear(jewishDate.year).rawValue {
                elapsedDays += JewishDate.getDaysInJewishMonth(month: JewishMonth(rawValue: m)!, year: jewishDate.year)
            }
            for m in JewishMonth.nissan.rawValue..<jewishDate.month.rawValue {
                elapsedDays += JewishDate.getDaysInJewishMonth(month: JewishMonth(rawValue: m)!, year: jewishDate.year)
            }
        } else {
            // Add days in prior months this year
            for m in JewishMonth.tishrei.rawValue..<jewishDate.month.rawValue {
                elapsedDays += JewishDate.getDaysInJewishMonth(month: JewishMonth(rawValue: m)!, year: jewishDate.year)
            }
        }
        
        return elapsedDays
    }
    
    var daysSinceStartOfJewishYear: Int { Self.getDaysSinceStartOfJewishYear(jewishDate: self) }

    static func getDaysInJewishMonth(month: JewishMonth, year: Int) -> Int {
        let is29 = [.iyar, .tammuz, .elul, .teves, .adar2].contains(month)
            || (month == .cheshvan && !JewishDate.isCheshvanLong(year: year))
            || (month == .kislev && JewishDate.isKislevShort(year: year))
            || (month == .adar && !JewishDate.isJewishLeapYear(year))
        
        return is29 ? 29 : 30
      }
    
    /// Returns the number of days of a Jewish month for a given month and year.
    ///
    /// - Returns: the number of days for a given Jewish month
    public func getDaysInJewishMonth(month: JewishMonth) -> Int { JewishDate.getDaysInJewishMonth(month: month, year: year) }
}
