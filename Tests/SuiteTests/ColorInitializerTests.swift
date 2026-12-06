//
//  ColorInitializerTests.swift
//  Suite
//

import Testing
import SwiftUI
import Suite

/// Suite's 0–255 integer initializers must never capture calls meant for the system's
/// floating-point `init(red:green:blue:)`. All-integer-literal arithmetic such as
/// `0x26 / 255` has to stay a `Double` division, not become an integer one (which is 0).
struct ColorInitializerCollisionTests {
	@Test func integerLiteralDivisionUsesSwiftUIDoubleInitializer() {
		guard #available(macOS 14, iOS 17, tvOS 17, watchOS 10, *) else { return }

		let color = Color(red: 0x26 / 255, green: 0x21 / 255, blue: 0x5C / 255)
		let resolved = color.resolve(in: EnvironmentValues())

		#expect(abs(Double(resolved.red) - 0x26 / 255.0) < 0.002)
		#expect(abs(Double(resolved.green) - 0x21 / 255.0) < 0.002)
		#expect(abs(Double(resolved.blue) - 0x5C / 255.0) < 0.002)
	}

	#if canImport(AppKit) && !targetEnvironment(macCatalyst)
		@Test func integerLiteralDivisionUsesAppKitFloatInitializer() throws {
			let color = NSColor(red: 0x26 / 255, green: 0x21 / 255, blue: 0x5C / 255, alpha: 1)
			let rgb = try #require(color.usingColorSpace(.sRGB))

			#expect(abs(rgb.redComponent - 0x26 / 255.0) < 0.002)
			#expect(abs(rgb.greenComponent - 0x21 / 255.0) < 0.002)
			#expect(abs(rgb.blueComponent - 0x5C / 255.0) < 0.002)
		}
	#endif
}

struct ColorIntegerChannelTests {
	@Test func colorFrom255Channels() {
		guard #available(macOS 14, iOS 17, tvOS 17, watchOS 10, *) else { return }

		let resolved = Color(r: 255, g: 128, b: 0, a: 0.5).resolve(in: EnvironmentValues())

		#expect(abs(Double(resolved.red) - 1.0) < 0.002)
		#expect(abs(Double(resolved.green) - 128.0 / 255.0) < 0.002)
		#expect(abs(Double(resolved.blue) - 0.0) < 0.002)
		#expect(abs(Double(resolved.opacity) - 0.5) < 0.002)
	}

	@Test func colorClampsOutOfRangeChannels() {
		guard #available(macOS 14, iOS 17, tvOS 17, watchOS 10, *) else { return }

		let resolved = Color(r: 300, g: -20, b: 255).resolve(in: EnvironmentValues())

		#expect(abs(Double(resolved.red) - 1.0) < 0.002)
		#expect(abs(Double(resolved.green) - 0.0) < 0.002)
		#expect(abs(Double(resolved.blue) - 1.0) < 0.002)
		#expect(abs(Double(resolved.opacity) - 1.0) < 0.002)
	}

	@Test func colorFromHexInt() {
		guard #available(macOS 14, iOS 17, tvOS 17, watchOS 10, *) else { return }

		let resolved = Color(hex: 0x26215C, alpha: 0.25).resolve(in: EnvironmentValues())

		#expect(abs(Double(resolved.red) - 0x26 / 255.0) < 0.002)
		#expect(abs(Double(resolved.green) - 0x21 / 255.0) < 0.002)
		#expect(abs(Double(resolved.blue) - 0x5C / 255.0) < 0.002)
		#expect(abs(Double(resolved.opacity) - 0.25) < 0.002)
	}

	#if canImport(AppKit) && !targetEnvironment(macCatalyst)
		@Test func nsColorFrom255Channels() throws {
			let rgb = try #require(NSColor(r: 255, g: 128, b: 0, a: 0.5).usingColorSpace(.sRGB))

			#expect(abs(rgb.redComponent - 1.0) < 0.002)
			#expect(abs(rgb.greenComponent - 128.0 / 255.0) < 0.002)
			#expect(abs(rgb.blueComponent - 0.0) < 0.002)
			#expect(abs(rgb.alphaComponent - 0.5) < 0.002)
		}

		@Test func nsColorClampsOutOfRangeChannels() throws {
			let rgb = try #require(NSColor(r: 300, g: -20, b: 255).usingColorSpace(.sRGB))

			#expect(abs(rgb.redComponent - 1.0) < 0.002)
			#expect(abs(rgb.greenComponent - 0.0) < 0.002)
			#expect(abs(rgb.blueComponent - 1.0) < 0.002)
			#expect(abs(rgb.alphaComponent - 1.0) < 0.002)
		}

		@Test func nsColorFromHexInt() throws {
			let rgb = try #require(NSColor(hex: 0x26215C, alpha: 0.25).usingColorSpace(.sRGB))

			#expect(abs(rgb.redComponent - 0x26 / 255.0) < 0.002)
			#expect(abs(rgb.greenComponent - 0x21 / 255.0) < 0.002)
			#expect(abs(rgb.blueComponent - 0x5C / 255.0) < 0.002)
			#expect(abs(rgb.alphaComponent - 0.25) < 0.002)
		}
	#endif

	#if canImport(UIKit)
		@Test func uiColorFrom255Channels() {
			let channels = UIColor(r: 255, g: 128, b: 0, a: 0.5).rgbaChannels

			#expect(abs(channels.red - 1.0) < 0.002)
			#expect(abs(channels.green - 128.0 / 255.0) < 0.002)
			#expect(abs(channels.blue - 0.0) < 0.002)
			#expect(abs(channels.alpha - 0.5) < 0.002)
		}

		@Test func uiColorClampsOutOfRangeChannels() {
			let channels = UIColor(r: 300, g: -20, b: 255).rgbaChannels

			#expect(abs(channels.red - 1.0) < 0.002)
			#expect(abs(channels.green - 0.0) < 0.002)
			#expect(abs(channels.blue - 1.0) < 0.002)
			#expect(abs(channels.alpha - 1.0) < 0.002)
		}

		@Test func uiColorFromHexInt() {
			let channels = UIColor(hex: 0x26215C, alpha: 0.25).rgbaChannels

			#expect(abs(channels.red - 0x26 / 255.0) < 0.002)
			#expect(abs(channels.green - 0x21 / 255.0) < 0.002)
			#expect(abs(channels.blue - 0x5C / 255.0) < 0.002)
			#expect(abs(channels.alpha - 0.25) < 0.002)
		}

		/// The system's floating-point initializer must stay reachable with integer-literal arithmetic.
		@Test func integerLiteralDivisionUsesUIKitFloatInitializer() {
			let channels = UIColor(red: 0x26 / 255, green: 0x21 / 255, blue: 0x5C / 255, alpha: 1).rgbaChannels

			#expect(abs(channels.red - 0x26 / 255.0) < 0.002)
			#expect(abs(channels.green - 0x21 / 255.0) < 0.002)
			#expect(abs(channels.blue - 0x5C / 255.0) < 0.002)
		}
	#endif
}

#if canImport(UIKit)
	private extension UIColor {
		var rgbaChannels: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
			var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
			getRed(&red, green: &green, blue: &blue, alpha: &alpha)
			return (red, green, blue, alpha)
		}
	}
#endif
