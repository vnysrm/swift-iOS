//
//  CustomOperatorSubscripts.swift
//  SwiftLab
//
//

import Foundation
import Playgrounds

/*
 - Prefix: !value, ~value
 - Postfix: value!
 - Infix: left + right
 - Compound assignment: value += other
*/

//exponentiation operator
//infix operator **
infix operator **:ExponentiationPrecedence // ignore this and refer above commented statement; will comeback here

func **(base: Int, power: Int) -> Int {
    precondition(power >= 2)
    var result = base
    for _ in 2...power {
        result *= base
    }
    return result
}

infix operator **=
func **=(lhs: inout Int, rhs: Int) {
    lhs = lhs ** rhs
}

func **<T: BinaryInteger>(base: T, power: T) -> T {
    precondition(power >= 2)
    var result = base
    for _ in 2...Int(power) {
        result *= base
    }
    return result
}

/*
 Precedence and Associativity:
 -----------------------------
 Precidence controls how an expression is grouped.
    should multiplication be done before or after the exponentiation?
 Associativity controls how repeated uses of the same operator group.
    Should the consecutive exponentiations be done left to right or right to left
 */

precedencegroup ExponentiationPrecedence {
    associativity: right //none; force parenthesis
    higherThan: MultiplicationPrecedence
}

//infix operator **:ExponentiationPrecedence // refer LN: 19

/*
 Subscript:
 -----------
 gives a type bracket-based access syntax with a getter and optional setter. Think of them as overloading
    the `[]` operator to provide shortcuts for accessing elements of collection, class, struct, enum.
 */

struct Matrix {
    private var values: [Double]
    let rows: Int
    let columns: Int
    
    init(values: [Double], rows: Int, columns: Int) {
        self.values = values
        self.rows = rows
        self.columns = columns
    }
    
    subscript(row: Int, column: Int) -> Double {
        get { values[row * columns + column] }
        set { values[row * columns + column] = newValue }
    }
}


/// Static subscripts: are accessed through the type rather than an instance.
enum Environment {
    private static let values = ["BaseURL" :  "https://example.com"]
    
    static subscript(key: String) -> String? {
        values[key]
    }
}


/// Dynamic Member Lookup: Lets unresolved member syntax  be forwarded through a matching subscript. It's useful for wrappers, proxies, DSLs, and
/// adaptive dynamic data. It does not add real stored properties to the wrapper.
@dynamicMemberLookup
struct ModelProxy<Model> {
    var model: Model
    
    subscript<Value>(dynamicMember keyPath: KeyPath<Model, Value>) -> Value {
        model[keyPath: keyPath]
    }
}

struct User {
    var name: String
    var ageM: MyAgeMeter
}

struct MyAgeMeter {
    var age: Int
}

/* Key paths : is a typed, reusable description of how to reach a property from a root type.
    It can be stored, passed into functions, composed, and applied later.
    Type                                |   Capability
 KeyPath<Root, Value>                   |   Read-only access
 WritableKeyPath<Root, Value>           |   Read/write access through a value root
 ReferenceWritableKeyPath<Root, Value>  |   Read/write access through a reference root
*/
struct Profile {
    var displayName: String
}

struct User1 {
    var profile: Profile
}

extension Sequence {
    func values<Value>(at path: KeyPath<Element, Value>) -> [Value] {
        map { $0[keyPath: path] }
    }
}

#Playground {
    let base = 2
    let exponent = 4
    let result = base ** exponent //16
    
    var numer = 3
    numer **= exponent //81
    
    let base8: Int8 = 2
    let exponent8: Int8 = 5
    let result8 = base8 ** exponent8 //32
    
    let preced = 2 * 2 ** 3 * 4 //64
    
    let matx = Matrix(values: [2.1, 4.4, 6.1, 7.02, 9.66, 4.11], rows: 3, columns: 2)
    let mxtR = matx[2, 0] // 9.66
    
    let baseURL = Environment["BaseURL"] // "https://example.com"
    
    let proxy = ModelProxy(model: User(name: "Chhagan", ageM: MyAgeMeter(age: 101)))
    let name = proxy.name // it's translated into a dynamic-member subscript using \.name
    let age = proxy.ageM.age
    
    let path: KeyPath<User1, String> = \.profile.displayName
    let user1 = User1(profile: Profile(displayName: "Chhaggu"))
    let name1 = user1[keyPath: path]
    
    var mutableUser = user1
    let writable: WritableKeyPath<User1, String> = \.profile.displayName
    mutableUser[keyPath: writable] = "Bhujju"
    
    let profilePath: KeyPath<User1, Profile> = \.profile
    let namePath: KeyPath<Profile, String> = \.displayName
    let combined = profilePath.appending(path: namePath)
    
    let displayName = user1[keyPath: combined]
    
    let users = [user1, mutableUser]
    let names = users.values(at: \.profile.displayName)
}
