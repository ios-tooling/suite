//
//  NSColor.swift
//  
//
//  Created by ben on 5/3/20.
//

import Foundation

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit


public extension NSColor {
	convenience init?(hex hexString: String?) {
		guard let values = hexString?.extractedHexValues else { return nil }
		self.init(red: CGFloat(values[0]), green: CGFloat(values[1]), blue: CGFloat(values[2]), alpha: CGFloat(values.count > 3 ? values[3] : 1.0))
	}
	
	/// Creates a color from 0–255 integer channels (values outside that range are clamped).
	convenience init(r: Int, g: Int, b: Int, a: Double = 1.0) {
		self.init(red: CGFloat(r.capped(0...255)) / 255.0, green: CGFloat(g.capped(0...255)) / 255.0, blue: CGFloat(b.capped(0...255)) / 255.0, alpha: CGFloat(a))
	}

	// Unavailable rather than deprecated: a deprecated (even disfavored) overload still wins
	// overload resolution for all-integer-literal calls such as `(red: 0x26 / 255, …)`,
	// silently turning the caller's Double division into an integer one.
	@available(*, unavailable, renamed: "init(r:g:b:a:)", message: "These labels collide with AppKit's floating-point init(red:green:blue:alpha:); use the 0–255 init(r:g:b:a:) instead.")
	convenience init(red: Int, green: Int, blue: Int, alpha: Double = 1.0) {
		self.init(r: red, g: green, b: blue, a: alpha)
	}
	
	convenience init(hex: Int, alpha: Double = 1.0) {
		self.init(r: (hex >> 16) & 0xFF, g: (hex >> 8) & 0xFF, b: hex & 0xFF, a: alpha)
	}
	
	var hexString: String {
		var red: CGFloat = 0
		var green: CGFloat = 0
		var blue: CGFloat = 0
		var alpha: CGFloat = 0
		
		self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
		
		let r = Int(255.0 * red)
		let g = Int(255.0 * green)
		let b = Int(255.0 * blue)
		
		return String(format: "%02x%02x%02x", arguments: [r, g, b])
	}

	var hex: Int {
		var red: CGFloat = 0
		var green: CGFloat = 0
		var blue: CGFloat = 0
		var alpha: CGFloat = 0
		
		self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
		
		let r = Int(255.0 * red)
		let g = Int(255.0 * green)
		let b = Int(255.0 * blue)
		
		return (r << 16) + (g << 8) + b
	}
	
	var brightness: Double {
		var r: CGFloat = 0.0
		var g: CGFloat = 0.0
		var b: CGFloat = 0.0
		var a: CGFloat = 0.0
		var brightness: CGFloat = 0.0
		
		guard let rgb = usingColorSpace(.sRGB) else { return 0.5 }
		rgb.getRed(&r, green: &g, blue: &b, alpha: &a)
		
		// algorithm from: http://www.w3.org/WAI/ER/WD-AERT/#color-contrast
		brightness = ((r * 299) + (g * 587) + (b * 114)) / 1000;
		return brightness
	}
	
	var luminosity: Double {
		var r: CGFloat = 0.0
		var g: CGFloat = 0.0
		var b: CGFloat = 0.0
		var a: CGFloat = 0.0
		self.getRed(&r, green: &g, blue: &b, alpha: &a)
		return 0.2126 * r + g * 0.7152 + 0.0722 * b
	}

}

#endif
