//
//  MockPass.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
import PassKit
@testable import WalletProvisioningKit

/// A mock implementation of a secure element pass for testing without hardware.
struct MockPass: SecureElementPassProtocol {
	var primaryAccountNumberSuffix: String
	var passActivationState: PKSecureElementPass.PassActivationState
	var primaryAccountIdentifier: String
}
