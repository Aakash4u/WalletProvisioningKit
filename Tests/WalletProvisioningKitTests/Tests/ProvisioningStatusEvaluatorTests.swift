//
//  ProvisioningStatusEvaluatorTests.swift
//  WalletProvisioningKit
//
//  Created by Aakash Brahmbhatt on 16-02-2026.
//

import XCTest
import PassKit
@testable import WalletProvisioningKit

final class ProvisioningStatusEvaluatorTests: XCTestCase {
	private var evaluator: ProvisioningStatusEvaluator!
	private var mockLibrary: MockPassLibrary!

	override func setUp() {
		super.setUp()
		mockLibrary = MockPassLibrary()
		// Injecting the mock library using the internal initializer
		evaluator = ProvisioningStatusEvaluator(passLibrary: mockLibrary)
	}

	override func tearDown() {
		evaluator = nil
		mockLibrary = nil
		super.tearDown()
	}

	// MARK: - Logic Tests

	/// Scenario 1: No match is found for the given lastDigits.
	/// Verifies that if no cards exist on the device, the framework flags the phone as available for provisioning.
	/// Scenario: The user's card is not currently in the device's Secure Element.
	/// Expected: The Wallet app should allow provisioning on the primary device (iPhone).
	func testEvaluateStatus_NoMatchFound_DeviceAvailable() {
		// Arrange
		mockLibrary.mockedPasses = []
		let cyanCardList = ["1234"] // Required constraint variable name

		// Act
		let status = evaluator.evaluateStatus(for: cyanCardList, requiresAuthentication: true)

		// Assert
		XCTAssertTrue(status.passEntriesAvailable, "Card is new; should be available for phone.")
		XCTAssertFalse(status.remotePassEntriesAvailable, "Card not on phone; cannot add to watch yet.")
		XCTAssertTrue(status.requiresAuthentication, "Authentication flag should pass through.")
	}

	/// Scenario 2: Match found, but card is deactivated.
	/// Verifies that a deactivated card triggers availability on the phone, allowing re-provisioning.
	/// Scenario: The card exists on the device, but the user previously deactivated/removed it.
	/// Expected: The Wallet app should allow re-provisioning on the primary device.
	func testEvaluateStatus_MatchFoundButDeactivated_DeviceAvailable() {
		// Arrange
		mockLibrary.mockedPasses = [
			MockPass(primaryAccountNumberSuffix: "5678", passActivationState: .deactivated, primaryAccountIdentifier: "id_1")
		]
		let cyanCardList = ["5678"]

		// Act
		let status = evaluator.evaluateStatus(for: cyanCardList, requiresAuthentication: false)

		// Assert
		XCTAssertTrue(status.passEntriesAvailable, "Deactivated card should be available to re-add to phone.")
		XCTAssertFalse(status.remotePassEntriesAvailable, "Deactivated card cannot be pushed to watch.")
		XCTAssertFalse(status.requiresAuthentication)
	}

	/// Scenario 3: Match found, active, and Watch is eligible.
	/// Verifies that an active card already on the phone checks watch eligibility.
	/// Scenario: The card is currently active on the iPhone, and the watch supports it.
	/// Expected: The Wallet app should only show the option to add to the Apple Watch.
	func testEvaluateStatus_MatchFoundAndActive_WatchAvailable() {
		// Arrange
		mockLibrary.mockedPasses = [
			MockPass(primaryAccountNumberSuffix: "9012", passActivationState: .activated, primaryAccountIdentifier: "id_2")
		]
		mockLibrary.canAddToWatch = true
		let cyanCardList = ["9012"]

		// Act
		let status = evaluator.evaluateStatus(for: cyanCardList, requiresAuthentication: true)

		// Assert
		XCTAssertFalse(status.passEntriesAvailable, "Card is already active on phone; should not show phone option.")
		XCTAssertTrue(status.remotePassEntriesAvailable, "Watch is eligible; should show watch option.")
	}

	// MARK: - Performance Tests

	/// Performance Constraint: Status function must respond in < 100ms
	/// Performance test to ensure the evaluation logic completes well within the 100ms constraint.
	/// Constraint: The evaluation must complete in under 100 milliseconds to avoid blocking the Wallet UI.
	func testEvaluateStatus_PerformanceConstraint_CompletesUnder100ms() {
		// Arrange: Create a massive list to stress-test the `break` optimization.
		let massivePassList = (0...500).map {
			MockPass(primaryAccountNumberSuffix: "\($0)", passActivationState: .activated, primaryAccountIdentifier: "id_\($0)")
		}
		mockLibrary.mockedPasses = massivePassList
		mockLibrary.canAddToWatch = false

		// We evaluate an array of 200 incoming cards
		let cyanCardList = (400...600).map { "\($0)" }

		// Act: Measure execution time manually
		let startTime = CFAbsoluteTimeGetCurrent()
		_ = evaluator.evaluateStatus(for: cyanCardList, requiresAuthentication: true)
		let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime

		// Assert: Ensure duration is less than 0.1 seconds (100ms)
		XCTAssertLessThan(timeElapsed, 0.100, "The evaluation logic exceeded the strict 100ms constraint.")
	}
}
