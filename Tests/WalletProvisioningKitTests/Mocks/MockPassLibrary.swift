//
//  MockPassLibrary.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
@testable import WalletProvisioningKit

/// A mock library to simulate Apple Wallet states and bypass entitlement requirements.
final class MockPassLibrary: PassLibraryProtocol {
	var mockedPasses: [MockPass] = []
	var canAddToWatch: Bool = false
	
	func fetchSecureElementPasses() -> [SecureElementPassProtocol] {
		mockedPasses
	}

	func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool {
		canAddToWatch
	}
}
