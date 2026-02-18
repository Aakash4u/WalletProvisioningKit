//
//  PassLibraryProtocol.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation

/// A protocol defining the required interactions with the PassKit library.
/// Conforming types provide access to device passes and watch availability.
public protocol PassLibraryProtocol {
	/// Retrieves all secure element passes currently residing on the device.
	/// - Returns: An array of types conforming to `SecureElementPassProtocol`.
	func fetchSecureElementPasses() -> [SecureElementPassProtocol]

	/// Checks if a specific pass can be securely added to a paired Apple Watch.
	/// - Parameter primaryAccountIdentifier: The unique identifier of the account.
	/// - Returns: A boolean indicating if the pass can be added to the remote device.
	func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool
}
