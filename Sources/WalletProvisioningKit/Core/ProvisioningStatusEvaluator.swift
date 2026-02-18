//
//  ProvisioningStatusEvaluator.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
public import PassKit

/// A evaluator class responsible for determining the provisioning status of payment cards.
/// This logic dictates whether the "Add to Wallet" button should be displayed for the iPhone or Apple Watch.
public final class ProvisioningStatusEvaluator {
	private let passLibrary: PassLibraryProtocol

	/// Initializes the evaluator with a specific pass library dependency.
	/// - Parameter passLibrary: The library to use for checking pass status. Defaults to `StandardPassLibrary`.
	public init(passLibrary: PassLibraryProtocol = StandardPassLibrary()) {
		self.passLibrary = passLibrary
	}

	/// Evaluates the provisioning status for a given list of card suffixes.
	/// - Parameters:
	///   - lastDigits: An array of strings representing the last digits of the cards to be provisioned.
	///   - requiresAuthentication: A boolean indicating if the issuer requires additional authentication.
	/// - Returns: A `PKIssuerProvisioningExtensionStatus` object configured with the availability flags.
	public func evaluateStatus(for lastDigits: [String], requiresAuthentication: Bool) -> PKIssuerProvisioningExtensionStatus {

		let status = PKIssuerProvisioningExtensionStatus()
		status.requiresAuthentication = requiresAuthentication
		status.passEntriesAvailable = false
		status.remotePassEntriesAvailable = false

		let secureElementPasses = passLibrary.fetchSecureElementPasses()

		for suffix in lastDigits {
			// Optimization: Break early if both device and remote are already flagged as available
			if status.passEntriesAvailable && status.remotePassEntriesAvailable { break }

			if let pass = secureElementPasses.first(where: { $0.primaryAccountNumberSuffix == suffix }) {
				if pass.passActivationState != .deactivated {
					// Card is active on the device. Check if we can add it to the Apple Watch.
					if passLibrary.canAddSecureElementPass(primaryAccountIdentifier: pass.primaryAccountIdentifier) {
						status.remotePassEntriesAvailable = true
					}
				} else {
					// Card is deactivated on the device, meaning it can be provisioned again.
					status.passEntriesAvailable = true
				}
			} else {
				// No match found. The card is entirely new to this device.
				status.passEntriesAvailable = true
			}
		}
		return status
	}
}
