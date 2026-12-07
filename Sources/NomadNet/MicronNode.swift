//===----------------------------------------------------------------------===//
// Copyright (c) 2026 NomadNetSwift contributors.
//
// Licensed under the GNU General Public License, version 3 (GPL-3.0). See
// LICENSE in the repository root for the full license text, and NOTICE for
// attribution of the upstream project this file is derived from.
//
// SPDX-License-Identifier: GPL-3.0-only
//===----------------------------------------------------------------------===//

/// AST node types produced by `MicronParser`.
///
/// The Micron markup language is used by NomadNet pages (`.mu` files).
/// Each node corresponds to a logical element in the rendered document.

// MARK: - Color

/// A Micron color value.
///
/// Colors are specified in one of three formats matching the Python parser:
/// - `.default`—inherit / terminal default
/// - `.rgb3(r,g,b)`—3-nibble hex (each component 0–F)
/// - `.rgb6(...)`—6-digit hex (for example, "ff8800")
/// - `.grey(percent)`—greyscale, "g" + 2-digit decimal percentage (0–99)
public enum MicronColor: Equatable, Sendable {
  /// Terminal / inherited default color.
  case `default`
  /// Three-nibble RGB hex color (one hex digit per channel, 0–F).
  case rgb3(r: UInt8, g: UInt8, b: UInt8)
  /// Six-digit full RGB hex color (two hex digits per channel, 00–FF).
  case rgb6(r: UInt8, g: UInt8, b: UInt8)
  /// Greyscale expressed as an integer percentage (0–99), prefixed by "g" in Micron.
  case grey(percent: UInt8)
}

// MARK: - Alignment

/// Horizontal alignment of a line or element.
public enum MicronAlignment: Equatable, Sendable {
  case left
  case center
  case right
}

// MARK: - Style

/// The rendering style active at a point in the document.
///
/// Mirrors the Python `state` dict keys that influence text appearance.
public struct MicronStyle: Equatable, Sendable {
  /// Whether the text is bold.
  public var bold: Bool
  /// Whether the text is underlined.
  public var underline: Bool
  /// Whether the text is italic.
  public var italic: Bool
  /// Whether the text is struck through.
  public var strikethrough: Bool
  /// Whether the text blinks.
  public var blink: Bool
  /// Foreground color.
  public var fgColor: MicronColor
  /// Background color.
  public var bgColor: MicronColor
  /// Horizontal alignment.
  public var alignment: MicronAlignment

  /// Style applied where the markup sets none.
  public static let `default` = MicronStyle(
    bold: false,
    underline: false,
    italic: false,
    strikethrough: false,
    blink: false,
    fgColor: .default,
    bgColor: .default,
    alignment: .left
  )

  /// Creates a style from its attributes.
  public init(
    bold: Bool = false,
    underline: Bool = false,
    italic: Bool = false,
    strikethrough: Bool = false,
    blink: Bool = false,
    fgColor: MicronColor = .default,
    bgColor: MicronColor = .default,
    alignment: MicronAlignment = .left
  ) {
    self.bold = bold
    self.underline = underline
    self.italic = italic
    self.strikethrough = strikethrough
    self.blink = blink
    self.fgColor = fgColor
    self.bgColor = bgColor
    self.alignment = alignment
  }
}

// MARK: - Form field types

/// The type of an interactive form field embedded in a Micron page.
public enum MicronFieldType: Equatable, Sendable {
  /// Single-line or multi-line text input.
  case text
  /// Password-masked text input.
  case masked
  /// Boolean checkbox.
  case checkbox
  /// Single-selection radio button (grouped by name).
  case radio
}

/// An interactive form field embedded inside a line.
public struct MicronField: Equatable, Sendable {
  /// Kind of input this field renders.
  public var fieldType: MicronFieldType
  /// Name the field is submitted under.
  public var name: String
  /// Pre-filled / default text for a text field; selected value for checkbox/radio.
  public var value: String
  /// Display label for checkbox and radio buttons.
  public var label: String
  /// Preferred display width (columns) for text fields.
  public var width: Int
  /// Rows of a multi-line text field, from a `WxR` width flag (NomadNet 1.3.0).
  public var rows: Int
  /// Whether a checkbox/radio is pre-checked.
  public var prechecked: Bool
  /// Style the field is rendered with.
  public var style: MicronStyle

  /// Creates a field from its attributes.
  public init(
    fieldType: MicronFieldType,
    name: String,
    value: String = "",
    label: String = "",
    width: Int = 24,
    rows: Int = 1,
    prechecked: Bool = false,
    style: MicronStyle = .default
  ) {
    self.fieldType = fieldType
    self.name = name
    self.value = value
    self.label = label
    self.width = width
    self.rows = rows
    self.prechecked = prechecked
    self.style = style
  }
}

// MARK: - Link

/// A navigable link embedded in a line.
public struct MicronLink: Equatable, Sendable {
  /// Display text.
  ///
  /// If empty in markup the URL is used as label.
  public var label: String
  /// Navigation target (NomadNet node hash + path, or a relative path).
  public var url: String
  /// Optional form field values to attach to the request.
  public var fields: [String]
  /// Style the link is rendered with.
  public var style: MicronStyle

  /// Creates a link from its label, target and fields.
  public init(label: String, url: String, fields: [String] = [], style: MicronStyle = .default) {
    self.label = label
    self.url = url
    self.fields = fields
    self.style = style
  }
}

// MARK: - Partial

/// A partial (transclusion / embedded sub-page).
///
/// In the Python implementation these are loaded asynchronously and rendered in place.
public struct MicronPartial: Equatable, Sendable {
  /// Target the partial is loaded from.
  public var url: String
  /// Seconds between reloads, or `nil` to load once.
  public var refreshInterval: Double?
  /// Names of the fields submitted with the request.
  public var fields: [String]

  /// Creates a partial loaded from `url`.
  public init(url: String, refreshInterval: Double? = nil, fields: [String] = []) {
    self.url = url
    self.refreshInterval = refreshInterval
    self.fields = fields
  }
}

// MARK: - Inline span

/// A span of text or interactive element within a line, carrying its own style.
public enum MicronSpan: Equatable, Sendable {
  /// Plain text with a style applied.
  case text(String, style: MicronStyle)
  /// A navigable link.
  case link(MicronLink)
  /// An interactive form field.
  case field(MicronField)
}

// MARK: - Top-level nodes

/// A top-level AST node emitted by `MicronParser`.
public enum MicronNode: Equatable, Sendable {
  /// An empty line (renders as a blank row).
  case emptyLine

  /// A line of inline spans at normal (depth-0) or indented (depth > 0) nesting.
  ///
  /// - Parameters:
  ///   - spans: Inline content.
  ///   - depth: Section nesting depth (0 = no indent).
  ///   - alignment: Horizontal alignment.
  case line([MicronSpan], depth: Int, alignment: MicronAlignment)

  /// A heading line (produced by one or more leading `>` characters).
  ///
  /// - Parameters:
  ///   - level: Heading level (1, 2, or 3+).
  ///   - spans: Inline content after the `>` prefix(es).
  ///   - depth: Section nesting depth when the heading was encountered.
  ///   - slug: URL-friendly anchor slug derived from the heading text.
  case heading(level: Int, spans: [MicronSpan], depth: Int, slug: String)

  /// A horizontal divider (produced by a line starting with `-`).
  ///
  /// - Parameter character: The fill character (default `─` U+2500).
  case horizontalRule(character: Character)

  /// A table rendered from pipe-separated rows buffered between `` `t `` markers.
  ///
  /// After the Python implementation delegates actual table layout to
  /// `MarkdownToMicron.format_table_raw`, each formatted row is re-parsed;
  /// here the raw row strings are stored for downstream renderers.
  case table(rows: [[String]], alignment: MicronAlignment?, maxWidth: Int?)

  /// A transclusion / embedded sub-page.
  case partial(MicronPartial)

  /// An anchor declaration (`` `:<name> ``)—zero-width position marker.
  case anchor(name: String)

  /// An inline image line (`` `(alt`props`url) ``), indented by section `depth`.
  case image(MicronImage, depth: Int)
}

/// An image line, NomadNet 1.4.0 (`MicronParser.py` `parse_image`).
///
/// The page names the image; fetching and drawing it is the renderer's job.
public struct MicronImage: Equatable, Sendable {
  /// Alternative text, shown when the image can't load.
  public var altText: String
  /// Image location, resolved like a link URL, or empty when the markup gave none.
  public var url: String
  /// The `w=` property as written; Python uses it as columns when it is all digits.
  public var width: String?
  /// The `h=` property as written; Python uses it as rows when it is all digits.
  public var height: String?
  /// The `a=` property: `c`, `l`, `r`, or the full word.
  public var alignment: MicronAlignment?

  /// Creates an image line from its markup fields.
  public init(
    altText: String, url: String, width: String? = nil, height: String? = nil,
    alignment: MicronAlignment? = nil
  ) {
    self.altText = altText
    self.url = url
    self.width = width
    self.height = height
    self.alignment = alignment
  }
}
