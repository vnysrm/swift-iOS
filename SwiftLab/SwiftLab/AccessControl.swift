//
//  AccessControl.swift
//  MyApp
//
//

/*
Access control:
 ───────────────────
 Expose stable behavior.
 Hide state and implementation
 
 Access control protects invariants(hidden internal state): rules that must always remain true inside a type.
 Ex: a bank account should not let outside code assign any balance it wants.
 Outside code should use operations such as deposit and withdraw so the type can protect it's rules.
*/

struct BasicAccount {
    private(set) var balance: Double = 0
    
    mutating func deposit(_ amount: Double) {
        guard amount > 0 else { return }
        balance += amount
    }
}

/*
 Access levels:
 ───────────────────
 private ->  fileprivate ->  internal    ->  package ->  public  -> open
  type        file            module          package     clients    client+ subclass/override
 
 private    |   defining  declaration, nested types, and    |   Tightest protection
            |   same-file extensions of that declaration    |
            |                                               |
 fileprivate|   Anywhere in the same swift source file      |   shared file-level implementation
            |                                               |
 internal   |   anywhere in the same module/target          |   swift default
            |                                               |
 package    |   Targets in the same swift package           |   Package-internal collaboration
            |                                               |
 public     |   Code that imports the module                |   Public API, but not  an external subclassing point
            |                                               |
 open       |   Other modules can use, subclass, and        |   Deliberate framework extension point
            |   override eligible class members             |
 
 Ex: In an iOS app, a view controller should request behavior from a view model or use case rather than directly
    changing repository/cache/network state.
 */

/*
 Extension:
 ───────────────────
    adds behavior or conformation to an existing type. It does not create a new runtime type or
    a separate instance state. Good extension boundaries make navigation and ownership obvious.
    Bad boundraries scatter tightly coupled logic across many files.
    Use extension for cohesion, not as a fake privacy boundary.
 */

/*
 Availability:
 ───────────────────
    @availability: describes when code may be used; #available chooses a runtime path
 
     if #available(iOS 17, *) {
        useNewAPI()
     } else {
        useFallback()
     }
 
     if #unavailable(iOS 17) {
        useNewAPI()
     } else {
        useFallback()
     }
 */
class SavingAccount: Account {
    var interestRate: Double
    private let pin: Int
    
    @available(*, deprecated, message: "Use init(pin:interestRate:)")
    init(interestRate: Double, pin: Int) {
        self.interestRate = interestRate
        self.pin = pin
    }
    
    init(pin: Int, interestRate: () -> Double) {
        self.pin = pin
        self.interestRate = interestRate()
    }
}

/*
 Opaque return type:
 ───────────────────
    Imagine a banking library with a public createAccount() function. It should hide concrete types like
    BasicAccount, CheckingAccount, or SavingAccount and return an instance conforming to the Account protocol.
 
    Use `some` when the implementation should stay hidden but the compiler should preserve the concrete type's
    performance and type information.
 
    An opaque return type guarantees a single concrete return type for the function, even though that type is hidden
    from callers. This provides abstraction without sacrificing static type checking.
 */

public protocol Account {
    var interestRate: Double { get }
}

public func createAccount() -> some Account {
    SavingAccount(pin: 1234, interestRate: { 4.3 })
}

/*
 Conclusion
 ──────────
 I use access control to protect invariants, encapsulate  implementation details, and keep the public API small.

 I default to internal, use private for implementation state, and expose public APIs only when other modules need them.

 I reserve open for intentional subclassing and overriding extension points.

 I use extensions to organize cohesive behavior and protocol conformance, while relying on access control to protect
 implementation boundaries.

 When stronger isolation is needed, I use separate Swift modules or package targets rather than relying on file
 organization alone.
 */
