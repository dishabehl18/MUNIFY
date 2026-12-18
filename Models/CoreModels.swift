//
//  CoreModels.swift
//  MUNIFY
//
//  Roles, enums, country directory, rubric types and app screens.
//

import SwiftUI

// MARK: - MODELS

enum UserRole: String, CaseIterable, Identifiable {
    case delegate = "Delegate"
    case eb = "Executive Board"
    case secretary = "Secretary"

    var id: String { rawValue }
}

enum EBRole: String, CaseIterable, Identifiable {
    case chair = "Chairperson"
    case viceChair = "Vice Chairperson"
    case rapporteur = "Rapporteur"
    case expert = "Committee Expert"

    var id: String { rawValue }
}

/// "Select Present, Present & Voting" step of the delegate flow.
enum AttendanceMode: String, CaseIterable, Identifiable {
    case present = "Present"
    case presentAndVoting = "Present & Voting"

    var id: String { rawValue }
}

enum DiscoverSort: String, CaseIterable, Identifiable {
    case recommended = "Recommended"
    case fee = "Lowest fee"
    case institution = "Institution"
    case capacity = "Most seats"

    var id: String { rawValue }
}

enum ChatMode: String, CaseIterable, Identifiable {
    case message = "Message"
    case chit = "Chit (POI)"

    var id: String { rawValue }
}

struct Country: Identifiable, Hashable {
    let name: String
    let flag: String
    var id: String { name }

    static let all: [Country] = [
        Country(name: "Afghanistan", flag: "🇦🇫"), Country(name: "Argentina", flag: "🇦🇷"),
        Country(name: "Australia", flag: "🇦🇺"), Country(name: "Bangladesh", flag: "🇧🇩"),
        Country(name: "Brazil", flag: "🇧🇷"), Country(name: "Canada", flag: "🇨🇦"),
        Country(name: "China", flag: "🇨🇳"), Country(name: "Cuba", flag: "🇨🇺"),
        Country(name: "Egypt", flag: "🇪🇬"), Country(name: "Ethiopia", flag: "🇪🇹"),
        Country(name: "France", flag: "🇫🇷"), Country(name: "Germany", flag: "🇩🇪"),
        Country(name: "India", flag: "🇮🇳"), Country(name: "Indonesia", flag: "🇮🇩"),
        Country(name: "Iran", flag: "🇮🇷"), Country(name: "Israel", flag: "🇮🇱"),
        Country(name: "Italy", flag: "🇮🇹"), Country(name: "Japan", flag: "🇯🇵"),
        Country(name: "Kenya", flag: "🇰🇪"), Country(name: "Mexico", flag: "🇲🇽"),
        Country(name: "Netherlands", flag: "🇳🇱"), Country(name: "Nigeria", flag: "🇳🇬"),
        Country(name: "Pakistan", flag: "🇵🇰"), Country(name: "Palestine", flag: "🇵🇸"),
        Country(name: "Poland", flag: "🇵🇱"), Country(name: "Russia", flag: "🇷🇺"),
        Country(name: "Saudi Arabia", flag: "🇸🇦"), Country(name: "Singapore", flag: "🇸🇬"),
        Country(name: "South Africa", flag: "🇿🇦"), Country(name: "South Korea", flag: "🇰🇷"),
        Country(name: "Spain", flag: "🇪🇸"), Country(name: "Sweden", flag: "🇸🇪"),
        Country(name: "Switzerland", flag: "🇨🇭"), Country(name: "Thailand", flag: "🇹🇭"),
        Country(name: "Turkey", flag: "🇹🇷"), Country(name: "UAE", flag: "🇦🇪"),
        Country(name: "Ukraine", flag: "🇺🇦"), Country(name: "United Kingdom", flag: "🇬🇧"),
        Country(name: "United States", flag: "🇺🇸"), Country(name: "Vietnam", flag: "🇻🇳")
    ]

    static func named(_ name: String) -> Country? {
        all.first { $0.name == name }
    }

    /// Anything not in the list, e.g. "Observer Delegation".
    static func custom(_ name: String) -> Country {
        Country(name: name, flag: "🏳️")
    }
}

/// Full world directory used for the Secretary's portfolio matrix.
enum CountryDirectory {
    static let codes = "AF AL DZ AD AO AG AR AM AU AT AZ BS BH BD BB BY BE BZ BJ BT BO BA BW BR BN BG BF BI CV KH CM CA CF TD CL CN CO KM CG CR CI HR CU CY CZ KP CD DK DJ DM DO EC EG SV GQ ER EE SZ ET FJ FI FR GA GM GE DE GH GR GD GT GN GW GY HT HN HU IS IN ID IR IQ IE IL IT JM JP JO KZ KE KI KW KG LA LV LB LS LR LY LI LT LU MG MW MY MV ML MT MH MR MU MX FM MD MC MN ME MA MZ MM NA NR NP NL NZ NI NE NG MK NO OM PK PW PA PG PY PE PH PL PT QA RO RU RW KN LC VC WS SM ST SA SN RS SC SL SG SK SI SB SO ZA KR SS ES LK SD SR SE CH SY TJ TZ TH TL TG TO TT TN TR TM TV UG UA AE GB US UY UZ VU VE VN YE ZM ZW VA PS"
        .split(separator: " ").map(String.init)

    static var all: [String] {
        let locale = Locale(identifier: Locale.current.identifier)
        let names = codes.map { code -> String in
            locale.localizedString(forRegionCode: code) ?? code
        }
        return names.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }
}

struct RubricItem: Identifiable {
    let key: String
    let title: String
    let max: Double
    var id: String { key }
}

struct RubricSection: Identifiable {
    let title: String
    let items: [RubricItem]
    var id: String { title }
}

enum AppScreen {
    case onboarding
    case verification // student ID + manual review
    case roleSelect   // Delegate / Executive Board / Secretary
    case dashboard
    case preJoin      // camera & mic access, then join
    case waiting
    case delegateRoom
    case ebRoom
    case secretaryRoom
}
