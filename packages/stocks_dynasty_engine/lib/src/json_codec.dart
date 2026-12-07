/// Exact JSON parsing and canonical JSON encoding for the engine.
///
/// Why not `dart:convert`? Two reasons, both about the determinism
/// rule:
///
/// 1. Swift's JSONEncoder writes `UInt64` fields (the random state, a
///    game's seed) as unsigned decimal integers, routinely larger
///    than Int64.max. `jsonDecode` reads such a literal as a `double`
///    and loses the low bits — the save would silently restore the
///    wrong generator state. The parser below reads every integer
///    literal exactly: an `int` when it fits in signed 64 bits, a
///    `BigInt` when it does not.
/// 2. Save bytes must be identical for identical states on every
///    platform (the Swift suite asserts byte-identical encoded saves
///    under a sorted-keys encoder). The canonical encoder below sorts
///    object keys recursively and renders integers exactly, so the
///    Dart encoding of a state is a fixed byte string, comparable
///    against the golden files' canonical form.
///
/// Parsed values use the ordinary Dart shapes: `null`, `bool`,
/// `String`, `int`, `BigInt` (out-of-range integers only), `double`
/// (non-integer numbers only; the engine's formats contain none),
/// `List<Object?>`, and `Map<String, Object?>`.
library;

import 'uint64_bits.dart';

/// A UInt64 value on its way to JSON text. Model `toJson` methods wrap
/// UInt64 fields (random state, game seed) in this class so the
/// canonical encoder renders the unsigned decimal value, exactly as
/// Swift's JSONEncoder does.
class UnsignedInt64 {
  /// The two's-complement bit pattern of the unsigned value.
  final int bits;

  const UnsignedInt64(this.bits);

  @override
  bool operator ==(Object other) =>
      other is UnsignedInt64 && other.bits == bits;

  @override
  int get hashCode => bits.hashCode;

  @override
  String toString() => unsignedDecimal(bits);
}

/// Parses JSON text with exact integer handling. Throws
/// [FormatException] on malformed input.
Object? parseJson(String text) => _JsonParser(text).parse();

class _JsonParser {
  final String text;
  int _pos = 0;

  _JsonParser(this.text);

  Object? parse() {
    final value = _parseValue();
    _skipWhitespace();
    if (_pos != text.length) {
      throw FormatException('Trailing characters after JSON value', text, _pos);
    }
    return value;
  }

  void _skipWhitespace() {
    while (_pos < text.length) {
      final c = text.codeUnitAt(_pos);
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D) {
        _pos++;
      } else {
        break;
      }
    }
  }

  int get _peek {
    if (_pos >= text.length) {
      throw FormatException('Unexpected end of JSON', text, _pos);
    }
    return text.codeUnitAt(_pos);
  }

  Object? _parseValue() {
    _skipWhitespace();
    final c = _peek;
    switch (c) {
      case 0x7B: // {
        return _parseObject();
      case 0x5B: // [
        return _parseArray();
      case 0x22: // "
        return _parseString();
      case 0x74: // t
        _expectLiteral('true');
        return true;
      case 0x66: // f
        _expectLiteral('false');
        return false;
      case 0x6E: // n
        _expectLiteral('null');
        return null;
      default:
        return _parseNumber();
    }
  }

  void _expectLiteral(String literal) {
    if (!text.startsWith(literal, _pos)) {
      throw FormatException('Invalid literal', text, _pos);
    }
    _pos += literal.length;
  }

  Map<String, Object?> _parseObject() {
    final result = <String, Object?>{};
    _pos++; // {
    _skipWhitespace();
    if (_peek == 0x7D) {
      _pos++;
      return result;
    }
    while (true) {
      _skipWhitespace();
      final key = _parseString();
      _skipWhitespace();
      if (_peek != 0x3A) {
        throw FormatException('Expected ":" in object', text, _pos);
      }
      _pos++;
      result[key] = _parseValue();
      _skipWhitespace();
      final c = _peek;
      if (c == 0x2C) {
        _pos++;
      } else if (c == 0x7D) {
        _pos++;
        return result;
      } else {
        throw FormatException('Expected "," or "}" in object', text, _pos);
      }
    }
  }

  List<Object?> _parseArray() {
    final result = <Object?>[];
    _pos++; // [
    _skipWhitespace();
    if (_peek == 0x5D) {
      _pos++;
      return result;
    }
    while (true) {
      result.add(_parseValue());
      _skipWhitespace();
      final c = _peek;
      if (c == 0x2C) {
        _pos++;
      } else if (c == 0x5D) {
        _pos++;
        return result;
      } else {
        throw FormatException('Expected "," or "]" in array', text, _pos);
      }
    }
  }

  String _parseString() {
    if (_peek != 0x22) {
      throw FormatException('Expected string', text, _pos);
    }
    _pos++;
    final buffer = StringBuffer();
    while (true) {
      if (_pos >= text.length) {
        throw FormatException('Unterminated string', text, _pos);
      }
      final c = text.codeUnitAt(_pos);
      if (c == 0x22) {
        _pos++;
        return buffer.toString();
      }
      if (c == 0x5C) {
        _pos++;
        if (_pos >= text.length) {
          throw FormatException('Unterminated escape', text, _pos);
        }
        final escape = text.codeUnitAt(_pos);
        _pos++;
        switch (escape) {
          case 0x22:
            buffer.write('"');
          case 0x5C:
            buffer.write(r'\');
          case 0x2F:
            buffer.write('/');
          case 0x62:
            buffer.write('\b');
          case 0x66:
            buffer.write('\f');
          case 0x6E:
            buffer.write('\n');
          case 0x72:
            buffer.write('\r');
          case 0x74:
            buffer.write('\t');
          case 0x75:
            final first = _parseHex4();
            if (first >= 0xD800 && first <= 0xDBFF) {
              // A high surrogate: a low surrogate must follow.
              if (_pos + 1 < text.length &&
                  text.codeUnitAt(_pos) == 0x5C &&
                  text.codeUnitAt(_pos + 1) == 0x75) {
                _pos += 2;
                final second = _parseHex4();
                if (second < 0xDC00 || second > 0xDFFF) {
                  throw FormatException('Invalid low surrogate', text, _pos);
                }
                buffer.writeCharCode(
                    0x10000 + ((first - 0xD800) << 10) + (second - 0xDC00));
              } else {
                throw FormatException('Unpaired surrogate', text, _pos);
              }
            } else if (first >= 0xDC00 && first <= 0xDFFF) {
              throw FormatException('Unpaired low surrogate', text, _pos);
            } else {
              buffer.writeCharCode(first);
            }
          default:
            throw FormatException('Invalid escape', text, _pos);
        }
      } else {
        buffer.writeCharCode(c);
        _pos++;
      }
    }
  }

  int _parseHex4() {
    if (_pos + 4 > text.length) {
      throw FormatException('Truncated \\u escape', text, _pos);
    }
    var value = 0;
    for (var i = 0; i < 4; i++) {
      final c = text.codeUnitAt(_pos + i);
      final int digit;
      if (c >= 0x30 && c <= 0x39) {
        digit = c - 0x30;
      } else if (c >= 0x61 && c <= 0x66) {
        digit = c - 0x61 + 10;
      } else if (c >= 0x41 && c <= 0x46) {
        digit = c - 0x41 + 10;
      } else {
        throw FormatException('Invalid hex digit', text, _pos + i);
      }
      value = value * 16 + digit;
    }
    _pos += 4;
    return value;
  }

  Object _parseNumber() {
    final start = _pos;
    if (_peek == 0x2D) _pos++; // -
    while (_pos < text.length) {
      final c = text.codeUnitAt(_pos);
      if ((c >= 0x30 && c <= 0x39) ||
          c == 0x2E || // .
          c == 0x65 || // e
          c == 0x45 || // E
          c == 0x2B || // +
          c == 0x2D) {
        // -
        _pos++;
      } else {
        break;
      }
    }
    if (_pos == start) {
      throw FormatException('Invalid JSON value', text, start);
    }
    final literal = text.substring(start, _pos);
    final isInteger = !literal.contains('.') &&
        !literal.contains('e') &&
        !literal.contains('E');
    if (isInteger) {
      try {
        return int.parse(literal);
      } on FormatException {
        // Out of signed 64-bit range: keep the exact value.
        return BigInt.parse(literal);
      }
    }
    return double.parse(literal);
  }
}

/// Encodes a parsed-JSON-shaped value in canonical form: object keys
/// sorted recursively, no insignificant whitespace, integers exact,
/// [UnsignedInt64] rendered as its unsigned decimal value. Two equal
/// states encode to identical byte strings, on every platform.
String canonicalJsonEncode(Object? value) {
  final buffer = StringBuffer();
  _encodeCanonical(value, buffer);
  return buffer.toString();
}

void _encodeCanonical(Object? value, StringBuffer out) {
  if (value == null) {
    out.write('null');
  } else if (value is bool) {
    out.write(value ? 'true' : 'false');
  } else if (value is UnsignedInt64) {
    out.write(unsignedDecimal(value.bits));
  } else if (value is int) {
    out.write(value);
  } else if (value is BigInt) {
    out.write(value);
  } else if (value is double) {
    if (value.isFinite && value == value.truncateToDouble()) {
      out.write(BigInt.from(value));
    } else {
      out.write(value);
    }
  } else if (value is String) {
    _encodeString(value, out);
  } else if (value is List) {
    out.write('[');
    for (var i = 0; i < value.length; i++) {
      if (i > 0) out.write(',');
      _encodeCanonical(value[i], out);
    }
    out.write(']');
  } else if (value is Map) {
    final keys = [for (final key in value.keys) key as String]..sort();
    out.write('{');
    var first = true;
    for (final key in keys) {
      if (!first) out.write(',');
      first = false;
      _encodeString(key, out);
      out.write(':');
      _encodeCanonical(value[key], out);
    }
    out.write('}');
  } else {
    throw ArgumentError('Value is not JSON-shaped: ${value.runtimeType}');
  }
}

void _encodeString(String value, StringBuffer out) {
  out.write('"');
  for (var i = 0; i < value.length; i++) {
    final c = value.codeUnitAt(i);
    switch (c) {
      case 0x22:
        out.write(r'\"');
      case 0x5C:
        out.write(r'\\');
      case 0x08:
        out.write(r'\b');
      case 0x0C:
        out.write(r'\f');
      case 0x0A:
        out.write(r'\n');
      case 0x0D:
        out.write(r'\r');
      case 0x09:
        out.write(r'\t');
      default:
        if (c < 0x20) {
          out.write('\\u${c.toRadixString(16).padLeft(4, '0')}');
        } else {
          out.writeCharCode(c);
        }
    }
  }
  out.write('"');
}

// MARK: - Field decoding helpers for model fromJson methods
//
// These mirror Swift's Codable decoding failures: a missing or
// wrongly-typed required field is a decoding error (FormatException
// here), never a silent default.

Map<String, Object?> asObject(Object? value, String field) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('Expected a JSON object for "$field"');
}

List<Object?> asArray(Object? value, String field) {
  if (value is List<Object?>) return value;
  throw FormatException('Expected a JSON array for "$field"');
}

String asString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException('Expected a JSON string for "$field"');
}

/// Reads a signed 64-bit integer field. A literal outside the signed
/// 64-bit range is a decoding failure, exactly as Swift's `Int64`
/// decoding fails on it.
int asInt(Object? value, String field) {
  if (value is int) return value;
  if (value is BigInt) {
    if (value.isValidInt) return value.toInt();
    throw FormatException('Integer out of Int64 range for "$field"');
  }
  throw FormatException('Expected a JSON integer for "$field"');
}

/// Reads a UInt64 field as its two's-complement bit pattern. Accepts
/// the exact forms the parser produces: an `int` (the value, or its
/// bit pattern when negative literals appear) or a `BigInt` for
/// unsigned values above Int64.max, which Swift writes routinely for
/// random states.
int asUInt64Bits(Object? value, String field) {
  if (value is int) return value;
  if (value is BigInt) return value.toSigned(64).toInt();
  if (value is UnsignedInt64) return value.bits;
  throw FormatException('Expected a JSON unsigned integer for "$field"');
}

int? asIntOrNull(Object? value, String field) =>
    value == null ? null : asInt(value, field);

String? asStringOrNull(Object? value, String field) =>
    value == null ? null : asString(value, field);
