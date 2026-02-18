# WalletProvisioningKit

A lightweight, isolated Swift framework designed to help banks and card issuers implement the complex logic required for Apple Pay In-App Provisioning Extensions.

This framework handles the `PKPassLibrary` evaluation to determine if a user's payment cards can be provisioned to their local iOS device (iPhone/iPad) or a paired Apple Watch, ensuring responses meet Apple's strict 100ms performance constraints.



## Features
* **Status Evaluation Engine:** Automatically compares backend card data against the device's Secure Element.
* **Smart Watch Detection:** Determines if a card active on the iPhone is eligible to be pushed to a paired Apple Watch.
* **Deactivated Pass Handling:** Correctly identifies suspended or deactivated passes that are eligible for re-provisioning.
* **Testable Architecture:** Built using Dependency Injection for safe, CI/CD-friendly unit testing without physical devices.

## Requirements
* iOS 16.0+
* macOS 13.0+ (For Xcode compilation)
* Swift 5.9+

## Installation

### Swift Package Manager (SPM)
To integrate `WalletProvisioningKit` into your Xcode project using SPM:

1. Open your project in Xcode.
2. Go to **File** > **Add Package Dependencies...**
3. Paste the repository URL (or select the local package folder).
4. Assign the `WalletProvisioningKit` library to your App Extension Target.

---

## Integration Guide

### ⚠️ Important Prerequisite
To use this framework in a production environment, your Xcode project **must** have an App Extension Target equipped with Apple's private `com.apple.developer.payment-pass-provisioning` entitlement. 

### Usage

This framework provides the logic engine (`ProvisioningStatusHelper`), but **you must provide the extension handler**. 

Inside your App Extension target, subclass `PKIssuerProvisioningExtensionHandler` and utilize the helper within the `status(completion:)` function:

```swift
import PassKit
import WalletProvisioningKit

class SampleBankExtensionHandler: PKIssuerProvisioningExtensionHandler {
    
    /// Called by the Apple Wallet app to determine if cards are available to add.
    override func status(completion: @escaping (PKIssuerProvisioningExtensionStatus) -> Void) {
        
        // 1. Fetch the eligible cards for the current user from your bank's backend.
        // (Represented here as an array of the last 4 digits)
        let eligibleCardSuffixes = ["1234", "5678", "9999"]
        
        // 2. Decide if you want to force biometric auth before provisioning
        let requiresAuth = true 
        
        // 3. Initialize the framework's helper
        let evaluator = ProvisioningStatusEvaluator()
        
        // 4. Evaluate the status using the PassKit logic engine
        let calculatedStatus = evaluator.evaluateStatus(
            for: eligibleCardSuffixes,
            requiresAuthentication: requiresAuth
        )
        
        // 5. Return the calculated status back to Apple Wallet
        completion(calculatedStatus)
    }
    
    // MARK: - Additional Required Overrides
    
    override func passEntries(completion: @escaping ([PKIssuerProvisioningExtensionPassEntry]) -> Void) {
        // Return your PKIssuerProvisioningExtensionPassEntry objects here
        completion([])
    }
    
    override func remotePassEntries(completion: @escaping ([PKIssuerProvisioningExtensionPassEntry]) -> Void) {
        // Return your PKIssuerProvisioningExtensionPassEntry objects for Apple Watch here
        completion([])
    }
    
    override func generateAddPaymentPassRequestForPassEntryWithIdentifier(
        _ identifier: String,
        configuration: PKAddPaymentPassRequestConfiguration,
        certificateChain certificates: [Data],
        nonce: Data,
        nonceSignature: Data,
        completionHandler completion: @escaping (PKAddPaymentPassRequest?) -> Void
    ) {
        // Handle payload encryption and return the PKAddPaymentPassRequest here
        completion(nil)
    }
}
