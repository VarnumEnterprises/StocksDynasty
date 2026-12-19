/// Character models for the head broker and the assistant.
///
/// Customization is not era-locked: every look is available in every
/// era, including 1926. These are data models only. All visual
/// presentation waits for mockup approval from Gregory before any
/// interface build-out proceeds.
///
/// Port of `Characters.swift`; the Swift source is the specification.
library;

import 'json_codec.dart';

enum CharacterRole {
  headBroker('headBroker'),
  assistant('assistant');

  final String rawValue;
  const CharacterRole(this.rawValue);

  static CharacterRole fromJson(Object? json) {
    final raw = asString(json, 'CharacterRole');
    for (final value in CharacterRole.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown CharacterRole: $raw');
  }

  String toJson() => rawValue;
}

enum GenderOption {
  woman('woman'),
  man('man'),
  nonBinary('nonBinary');

  final String rawValue;
  const GenderOption(this.rawValue);

  static GenderOption fromJson(Object? json) {
    final raw = asString(json, 'GenderOption');
    for (final value in GenderOption.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown GenderOption: $raw');
  }

  String toJson() => rawValue;
}

/// Player-chosen appearance and identity fields for one character.
/// Background and style fields are open strings so the option lists can
/// grow without a save format change; the interface layer owns the
/// curated lists.
class CharacterCustomization {
  String displayName;
  GenderOption gender;

  /// Player-selected ethnic background, from the curated list the
  /// interface presents. The list is designed for diverse options.
  String ethnicBackground;
  String hairStyle;
  String hairColor;
  int ageYears;
  String outfit;

  CharacterCustomization({
    required this.displayName,
    required this.gender,
    required this.ethnicBackground,
    required this.hairStyle,
    required this.hairColor,
    required this.ageYears,
    required this.outfit,
  });

  factory CharacterCustomization.fromJson(Object? json) {
    final map = asObject(json, 'CharacterCustomization');
    return CharacterCustomization(
      displayName: asString(map['displayName'], 'displayName'),
      gender: GenderOption.fromJson(map['gender']),
      ethnicBackground: asString(map['ethnicBackground'], 'ethnicBackground'),
      hairStyle: asString(map['hairStyle'], 'hairStyle'),
      hairColor: asString(map['hairColor'], 'hairColor'),
      ageYears: asInt(map['ageYears'], 'ageYears'),
      outfit: asString(map['outfit'], 'outfit'),
    );
  }

  Map<String, Object?> toJson() => {
        'ageYears': ageYears,
        'displayName': displayName,
        'ethnicBackground': ethnicBackground,
        'gender': gender.toJson(),
        'hairColor': hairColor,
        'hairStyle': hairStyle,
        'outfit': outfit,
      };

  @override
  bool operator ==(Object other) =>
      other is CharacterCustomization &&
      other.displayName == displayName &&
      other.gender == gender &&
      other.ethnicBackground == ethnicBackground &&
      other.hairStyle == hairStyle &&
      other.hairColor == hairColor &&
      other.ageYears == ageYears &&
      other.outfit == outfit;

  @override
  int get hashCode => Object.hash(displayName, gender, ethnicBackground,
      hairStyle, hairColor, ageYears, outfit);
}

/// One person in the office: the current head broker or the assistant.
class OfficeCharacter {
  final CharacterRole role;
  CharacterCustomization customization;

  /// The game year in which this person took the role. A dynasty lasts
  /// a century, so people hand over to a new generation over time.
  int tenureStartYear;

  OfficeCharacter({
    required this.role,
    required this.customization,
    required this.tenureStartYear,
  });

  factory OfficeCharacter.fromJson(Object? json) {
    final map = asObject(json, 'OfficeCharacter');
    return OfficeCharacter(
      role: CharacterRole.fromJson(map['role']),
      customization: CharacterCustomization.fromJson(map['customization']),
      tenureStartYear: asInt(map['tenureStartYear'], 'tenureStartYear'),
    );
  }

  Map<String, Object?> toJson() => {
        'customization': customization.toJson(),
        'role': role.toJson(),
        'tenureStartYear': tenureStartYear,
      };

  @override
  bool operator ==(Object other) =>
      other is OfficeCharacter &&
      other.role == role &&
      other.customization == customization &&
      other.tenureStartYear == tenureStartYear;

  @override
  int get hashCode => Object.hash(role, customization, tenureStartYear);
}

/// The job title the assistant holds in a given year. The role evolves
/// with the era, from office clerk to analyst to AI-era assistant.
/// Era 2's keying stands ruled by Decision 111 (Dec 13, 2026): Office
/// Clerk through 1941, Office Secretary through the war years, and
/// Secretary and Analyst from 1946 to 1949. Era 3's keying stands
/// ruled by Decision 114 (Dec 14, 2026): Secretary and Analyst carried
/// forward through 1954, Executive Secretary and Analyst through
/// 1959, and Secretary and Research Analyst from 1960 to 1962; the
/// standing title resumes in 1963, and later eras settle their own
/// titles in their own studies. Era 4's keying stands ruled by
/// Decision 123 (Dec 14, 2026): Secretary and Research Analyst
/// carried forward from 1963 through 1966, Administrative Assistant
/// and Research Analyst from 1967 through 1970, and Research Analyst
/// standing alone from 1971 through 1974; the standing later titles
/// resume from 1975 exactly as they stood. Era 5's keying stands
/// ruled by Decision 130 (Dec 14, 2026), and Era 6's by Decision 139
/// (Dec 16, 2026): the Computer Coordinator title carried forward
/// through 1992, Network Coordinator from 1993 through 1995, and
/// Online Coordinator from 1996 through 1999. Era 7's keying stands
/// ruled by Decision 148 (Dec 17, 2026): the Online Coordinator
/// title carried forward through 2002, Internet Research
/// Coordinator from 2003 through 2006, and Digital Coordinator
/// from 2007 through 2008; the standing title resumes in 2009.
/// Era 8's keying stands ruled by Decision 158 (Dec 18, 2026):
/// the Digital Coordinator title carried forward through 2012,
/// Mobile Coordinator from 2013 through 2016, and Applications
/// Coordinator from 2017 through 2019; the standing title
/// resumes in 2020. Era 9's keying stands ruled by Decision 171
/// (Dec 18, 2026): the Applications Coordinator title carried
/// forward through 2022, Machine Research Coordinator from
/// 2023 through 2024, and Machine Coordinator from 2025
/// through 2026 — the last title the game's assistants will
/// carry; the keying ends at December 2026.
String assistantRoleTitle({required int forYear}) {
  if (forYear < 1942) return 'Office Clerk';
  if (forYear < 1946) return 'Office Secretary';
  if (forYear < 1955) return 'Secretary and Analyst';
  if (forYear < 1960) return 'Executive Secretary and Analyst';
  if (forYear < 1967) return 'Secretary and Research Analyst';
  if (forYear < 1971) return 'Administrative Assistant and Research Analyst';
  if (forYear < 1975) return 'Research Analyst';
  // Era 5's keying (Decision 130): the senior word joins at
  // the decade's turn, and the machine's word in 1984.
  if (forYear < 1980) return 'Research Analyst';
  if (forYear < 1984) return 'Senior Research Analyst';
  // Era 6's keying (Decision 139): the Era 5 title carried
  // forward through 1992, the network's word from 1993
  // through 1995, and the wire's word from 1996 through
  // 1999; the standing title resumes in 2000.
  if (forYear < 1993) {
    return 'Senior Research Analyst and Computer Coordinator';
  }
  if (forYear < 1996) {
    return 'Senior Research Analyst and Network Coordinator';
  }
  if (forYear < 2003) {
    return 'Senior Research Analyst and Online Coordinator';
  }
  // Era 7's keying (Decision 148): the wire's word deepens to
  // the internet's in 2003, and the digital word closes the
  // era from 2007 through 2008; the standing title resumes
  // in 2009.
  if (forYear < 2007) {
    return 'Senior Research Analyst and Internet Research Coordinator';
  }
  if (forYear < 2009) {
    return 'Senior Research Analyst and Digital Coordinator';
  }
  // Era 8's keying (Decision 158): the digital word carried
  // forward through 2012, the mobile word from 2013 through
  // 2016, and the applications word from 2017 through 2019;
  // the standing title resumes in 2020.
  if (forYear < 2013) {
    return 'Senior Research Analyst and Digital Coordinator';
  }
  if (forYear < 2017) {
    return 'Senior Research Analyst and Mobile Coordinator';
  }
  if (forYear < 2020) {
    return 'Senior Research Analyst and Applications Coordinator';
  }
  // Era 9's keying (Decision 171): the applications word
  // carried forward through 2022, the machine research word
  // from 2023 through 2024, and the machine word from 2025
  // through 2026 — the last title the game's assistants will
  // carry; the keying ends at December 2026.
  if (forYear < 2023) {
    return 'Senior Research Analyst and Applications Coordinator';
  }
  if (forYear < 2025) {
    return 'Senior Research Analyst and Machine Research Coordinator';
  }
  return 'Senior Research Analyst and Machine Coordinator';
}

/// How proactive the assistant is as a tutor, by difficulty. Classroom
/// gets the most guidance and Hardcore the least, per the design brief.
enum AssistantGuidanceLevel {
  full('full'),
  standard('standard'),
  minimal('minimal');

  final String rawValue;
  const AssistantGuidanceLevel(this.rawValue);

  static AssistantGuidanceLevel fromJson(Object? json) {
    final raw = asString(json, 'AssistantGuidanceLevel');
    for (final value in AssistantGuidanceLevel.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown AssistantGuidanceLevel: $raw');
  }

  String toJson() => rawValue;
}
