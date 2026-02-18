//
//  SecureElementPassProtocol.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
import PassKit

/// A protocol abstracting the properties of a secure element pass.
/// This allows for mocking PassKit hardware dependencies during unit testing.
public protocol SecureElementPassProtocol {
	/// The last few digits of the primary account number (e.g., "1234").
	var primaryAccountNumberSuffix: String { get }

	/// The current activation state of the pass on the device.
	var passActivationState: PKSecureElementPass.PassActivationState { get }

	/// The unique identifier for the primary account associated with the pass.
	var primaryAccountIdentifier: String { get }
}
