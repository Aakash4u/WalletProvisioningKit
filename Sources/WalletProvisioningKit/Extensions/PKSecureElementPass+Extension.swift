//
//  PKSecureElementPass+Extension.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import Foundation
import PassKit

/// Extends Apple's native PKSecureElementPass to conform to our testing protocol.
extension PKSecureElementPass: SecureElementPassProtocol {}
