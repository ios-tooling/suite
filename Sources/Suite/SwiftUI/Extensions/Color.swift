//
//  Color.swift
//  
//
//  Created by Ben Gottlieb on 3/5/20.
//

#if canImport(Combine)

import SwiftUI

@available(OSX 10.15, iOS 13.0, tvOS 13, watchOS 6, *)
public extension View {
    func backgroundColor(_ color: Color) -> some View {
        self.background(color)
    }
}

@available(OSX 10.15, iOS 15.0, tvOS 13, watchOS 6, *)
public extension Color {
	init?(hex: String?) {
		guard let values = hex?.extractedHexValues else { return nil }

		self.init(red: values[0], green: values[1], blue: values[2], opacity: values.count > 3 ? values[3] : 1.0)
	}
	
	
	/// Creates a color from 0–255 integer channels (values outside that range are clamped).
	init(r: Int, g: Int, b: Int, a: Double = 1.0) {
		self.init(red: Double(r.capped(0...255)) / 255.0, green: Double(g.capped(0...255)) / 255.0, blue: Double(b.capped(0...255)) / 255.0, opacity: a)
	}

	// Unavailable rather than deprecated: a deprecated (even disfavored) overload still wins
	// overload resolution for all-integer-literal calls such as `(red: 0x26 / 255, …)`,
	// silently turning the caller's Double division into an integer one.
	@available(*, unavailable, renamed: "init(r:g:b:a:)", message: "These labels collide with SwiftUI's floating-point init(red:green:blue:); use the 0–255 init(r:g:b:a:) instead.")
	init(red: Int, green: Int, blue: Int, alpha: Double = 1.0) {
		self.init(r: red, g: green, b: blue, a: alpha)
	}

    init(hex: Int, alpha: Double = 1.0) {
        self.init(r: (hex >> 16) & 0xFF, g: (hex >> 8) & 0xFF, b: hex & 0xFF, a: alpha)
    }

	/// Creates a color that adapts between light and dark appearances.
	/// `light` and `dark` are 24-bit RGB hex values (e.g. `0xFF5733`).
	@available(iOS 15, macOS 12, tvOS 14, watchOS 7, *)
	init(light: Int, dark: Int, opacity: Double = 1.0) {
		#if os(macOS)
		self.init(nsColor: NSColor(name: nil) { appearance in
			let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
			return NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
			               green: CGFloat((hex >> 8) & 0xFF) / 255,
			               blue: CGFloat(hex & 0xFF) / 255,
			               alpha: CGFloat(opacity))
		})
		#elseif os(iOS) || os(visionOS) || os(tvOS)
		self.init(uiColor: UIColor { traits in
			let hex = traits.userInterfaceStyle == .dark ? dark : light
			return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
			               green: CGFloat((hex >> 8) & 0xFF) / 255,
			               blue: CGFloat(hex & 0xFF) / 255,
			               alpha: CGFloat(opacity))
		})
		#else
		self.init(hex: light, alpha: opacity)
		#endif
	}

	static var random: Color {
		Color(r: Int.random(in: 0...255), g: Int.random(in: 0...255), b: Int.random(in: 0...255))
	}

	#if os(iOS) || os(macOS) || os(visionOS)
		static func random(using rng: inout SeededRandomNumberGenerator) -> Color {
			Color(r: Int.random(in: 0...255, using: &rng), g: Int.random(in: 0...255, using: &rng), b: Int.random(in: 0...255, using: &rng))
		}
	#endif
	
	static var randomGray: Color {
		Color(white: Double.random(in: 0...1.0))
	}
	
	@available(iOS 15.0, macOS 12.0, watchOS 8.0, tvOS 15, *)
	static let rainbow: [Color] = [.red, .orange, .yellow, .green, .blue, .indigo, .purple]
	
	#if os(iOS)
		@available(iOS 15.0, watchOS 8.0, visionOS 2.0, *)
		var withFullOpacity: Color {
			let uic = UIColor(self)
			guard let components = uic.cgColor.components, components.count >= 3 else {
				return self
			}
			let r = Float(components[0])
			let g = Float(components[1])
			let b = Float(components[2])

			return Color(r: Int(r * 255), g: Int(g * 255), b: Int(b * 255), a: 1)
		}
	#endif
	
	#if os(macOS)
		@available(iOS 14.0, macOS 12, watchOS 8.0, visionOS 2.0, *)
		var withFullOpacity: Color {
			let uic = NSColor(self)
			guard let components = uic.cgColor.components, components.count >= 3 else {
				return self
			}
			let r = Float(components[0])
			let g = Float(components[1])
			let b = Float(components[2])

			return Color(r: Int(r * 255), g: Int(g * 255), b: Int(b * 255), a: 1)
		}
	#endif

}

@available(OSX 11, iOS 14.0, tvOS 15, watchOS 7, *)
public extension Color {
	var brightness: Double {
		#if os(macOS)
				NSColor(self).brightness
		#else
				UIColor(self).brightness
		#endif
	}
	
	var luminosity: Double {
		#if os(macOS)
				NSColor(self).luminosity
		#else
				UIColor(self).luminosity
		#endif
	}
	
	var textColor: Color {
		luminosity <= 0.50 ? .white : .black
	}
}

#if os(macOS) && !targetEnvironment(macCatalyst)
	import AppKit

	@available(OSX 10.15, iOS 13.0, tvOS 13, watchOS 6, *)
	public extension Color {
		static var systemBackground: Color { Color(NSColor.windowBackgroundColor) }
		static var systemLabel: Color { Color(NSColor.labelColor) }
		static var tertiaryText: Color { Color(NSColor.tertiaryLabelColor) }
	}

	@available(OSX 11, *)
		public extension Color {
			var hex: String? {
				let uic = NSColor(self)
				guard let components = uic.cgColor.components, components.count >= 3 else {
					return nil
				}
				let r = Float(components[0])
				let g = Float(components[1])
				let b = Float(components[2])
				var a = Float(1.0)
				
				if components.count >= 4 {
					a = Float(components[3])
				}
				
				if a != Float(1.0) {
					return String(format: "%02lX%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255), lroundf(a * 255))
				} else {
					return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
				}
			}
		}

#endif

#if os(iOS) || os(visionOS)
	import UIKit

	@available(OSX 10.15, iOS 13.0, tvOS 13, watchOS 6, *)
	extension Color {
		public static var systemBackground: Color { Color(UIColor.systemBackground) }
		public static var systemLabel: Color { Color(UIColor.label) }
		public static var tertiaryText: Color { Color(UIColor.tertiaryLabel) }
	}
#endif

#if os(tvOS)
	import UIKit

	extension Color {
		public static var systemBackground: Color { Color(UIColor.black) }
		public static var systemLabel: Color { Color(UIColor.label) }
		public static var tertiaryText: Color { Color(UIColor.tertiaryLabel) }
	}
#endif

#if os(iOS) || os(watchOS) || os(visionOS) || os(tvOS)
	@available(iOS 14.0, tvOS 14, watchOS 7, *)
	public extension Color {
		var hex: String? {
			let uic = UIColor(self)
			guard let components = uic.cgColor.components, components.count >= 3 else {
				return nil
			}
			let r = Float(components[0])
			let g = Float(components[1])
			let b = Float(components[2])
			var a = Float(1.0)
			
			if components.count >= 4 {
				a = Float(components[3])
			}
			
			if a != Float(1.0) {
				return String(format: "%02lX%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255), lroundf(a * 255))
			} else {
				return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
			}
		}
	}
#endif
#endif
