import Flutter
import UIKit
import XCTest

@testable import screen_helper

class RunnerTests: XCTestCase {
  func testIPadMini6UsesAn8Point3InchDiagonal() throws {
    for model in ["iPad14,1", "iPad14,2"] {
      let size = try XCTUnwrap(ScreenSizeHelper.sizeInInches(
        modelIdentifier: model, resolution: CGSize(width: 1488, height: 2266)))
      let width = try XCTUnwrap(size["width"])
      let height = try XCTUnwrap(size["height"])
      XCTAssertEqual(sqrt(width * width + height * height), 8.3, accuracy: 0.0001)
    }
    XCTAssertEqual(UIScreen.diagonalInInches(for: "iPad11,1"), 7.9)
  }

  func testUnknownModelsHaveNoPhysicalDimensions() {
    XCTAssertNil(ScreenSizeHelper.sizeInInches(
      modelIdentifier: "unknown-model", resolution: CGSize(width: 900, height: 1200)))
  }

  func testUnknownIPhonesEstimateTheirSizeFromTheTypicalPixelDensity() throws {
    // A future iPhone that reuses the 6.3-inch iPhone 17 Pro panel.
    let resolution = CGSize(width: 1206, height: 2622)
    let size = try XCTUnwrap(ScreenSizeHelper.sizeInInches(
      modelIdentifier: "iPhone99,1", resolution: resolution))
    let width = try XCTUnwrap(size["width"])
    let height = try XCTUnwrap(size["height"])
    XCTAssertEqual(width, 1206 / 460, accuracy: 0.0001)
    XCTAssertEqual(height, 2622 / 460, accuracy: 0.0001)
    // Within 1% of the 6.3-inch diagonal listed for the same panel.
    XCTAssertEqual(sqrt(width * width + height * height), 6.3, accuracy: 0.063)
  }

  func testListedIPhonesKeepTheirListedDiagonal() {
    let resolution = CGSize(width: 1206, height: 2622)
    XCTAssertEqual(UIScreen.diagonalInInches(for: "iPhone19,2", nativeSize: resolution), 6.3)
    XCTAssertEqual(UIScreen.diagonalInInches(for: "iPhone12,8", nativeSize: resolution), 4.7)
  }

  func testIPhoneDuoPicksTheDiagonalOfTheDisplayInUse() {
    XCTAssertEqual(
      UIScreen.diagonalInInches(for: "iPhone19,4", nativeSize: CGSize(width: 1398, height: 2034)),
      5.4)
    XCTAssertEqual(
      UIScreen.diagonalInInches(for: "iPhone19,4", nativeSize: CGSize(width: 1878, height: 2670)),
      7.6)
  }

  func testUnknownIPadsAndOtherDevicesStayUnavailable() {
    let resolution = CGSize(width: 1488, height: 2266)
    for model in ["iPad99,1", "arm64", "x86_64", "unknown-model"] {
      XCTAssertNil(UIScreen.diagonalInInches(for: model, nativeSize: resolution), model)
    }
  }

  func testUnknownIPhonesWithAnInvalidResolutionStayUnavailable() {
    for width in [CGFloat.zero, -1, .infinity, .nan] {
      XCTAssertNil(ScreenSizeHelper.sizeInInches(
        modelIdentifier: "iPhone99,1", resolution: CGSize(width: width, height: 2622)))
    }
  }

  func testInvalidResolutionHasNoPhysicalDimensions() {
    for width in [CGFloat.zero, -1, .infinity, .nan] {
      XCTAssertNil(ScreenSizeHelper.sizeInInches(
        modelIdentifier: "iPad14,1", resolution: CGSize(width: width, height: 2266)))
    }
  }

  func testResolutionMethodReturnsPositiveDimensions() {
    let plugin = ScreenHelperPlugin()
    let completed = expectation(description: "screen resolution")
    plugin.handle(FlutterMethodCall(methodName: "getScreenResolution", arguments: nil)) { result in
      guard let resolution = result as? [String: CGFloat],
        let width = resolution["width"], let height = resolution["height"]
      else {
        XCTFail("Expected native screen dimensions")
        completed.fulfill()
        return
      }
      XCTAssertGreaterThan(width, 0)
      XCTAssertGreaterThan(height, 0)
      completed.fulfill()
    }
    waitForExpectations(timeout: 1)
  }
}
