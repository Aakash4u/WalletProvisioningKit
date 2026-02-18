//
//  StandardPassLibrary.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
import PassKit

/// The default production implementation of the pass library interface.
/// This acts as a wrapper around Apple's native `PKPassLibrary`.
public final class StandardPassLibrary: PassLibraryProtocol {
	private let library = PKPassLibrary()

	public init() {}

	public func fetchSecureElementPasses() -> [SecureElementPassProtocol] {
		library.passes(of: .secureElement).compactMap { $0.secureElementPass }
	}

	public func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool {
		library.canAddSecureElementPass(primaryAccountIdentifier: primaryAccountIdentifier)
	}
}
