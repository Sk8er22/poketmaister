import FirebaseAILogic
import Foundation
import FoundationModels

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "A coach reply for the current lesson or position")
private struct LessonCoachOutput: Encodable {
  var reply: String
  @Guide(description: "Copy one allowed move exactly, or leave this empty")
  var move: String
  @Guide(.anyOf(["none", "show"]))
  var practice: String
}

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "A lesson coach reply with an app-owned visual and highlight")
private struct VisualLessonCoachOutput: Encodable {
  var reply: String
  @Guide(description: "Copy one allowed move exactly, or leave this empty")
  var move: String
  @Guide(.anyOf(["none", "show"])) var practice: String
  @Guide(.anyOf(["none", "motion", "forces", "heatFlow", "mapScale", "latitude", "sentence", "pattern", "numberLine"]))
  var visual: String
  @Guide(.anyOf(["none", "leftForce", "rightForce", "netForce", "leftHeatBlock", "rightHeatBlock", "heatTransfer", "equator", "latitudeMarker"]))
  var highlight: String
}

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "One legal Damas path for the current turn")
private struct DamasCoachOutput: Encodable {
  var move: String
}

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "One requested Home card operation")
private struct HomeCardOutput: Encodable {
  @Guide(.anyOf(["board", "coach", "moves"]))
  var tile: String
  @Guide(.anyOf(["show", "hide", "first", "last", "before", "after"]))
  var action: String
  @Guide(description: "A reference card for before or after. Otherwise an empty string.")
  var anchor: String
}

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "A Home reply with the requested editable settings")
private struct HomeCoachOutput: Encodable {
  var reply: String
  var name: String?
  @Guide(description: "Requested card operations, or an empty list", .maximumCount(6))
  var tiles: [HomeCardOutput]
  var live: Bool?
}

@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "One original multiple-choice question")
private struct AuthoredQuiz: Encodable {
  var skill: String
  var instruction: String
  var prompt: String
  @Guide(.maximumCount(3)) var options: [String]
  @Guide(.maximumCount(3)) var correctIndices: [Int]
  @Guide(.maximumCount(3)) var optionFeedback: [String]
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "One concise multiple-choice question")
private struct CompactQuiz: Encodable {
  var prompt: String
  var correctAnswer: String
  var wrongAnswer: String
  var explanation: String
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "An English sentence ordering exercise")
private struct AuthoredSentence: Encodable {
  var skill: String
  var instruction: String
  var subject: String
  var verb: String
  var object: String
  var time: String
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "An arithmetic pattern exercise")
private struct AuthoredPattern: Encodable {
  var skill: String
  var instruction: String
  var terms: [Int]
  var options: [Int]
  var step: Int
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "A whole-number arithmetic exercise")
private struct AuthoredMath: Encodable {
  var skill: String
  var instruction: String
  var operation: String
  var left: Int
  var right: Int
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "One candidate code selected from the supplied choices")
private struct PracticeChoice: Encodable {
  var choice: String
}
@available(iOS 26.0, macOS 26.0, *)
@Generable(description: "A playable board position as legal moves")
private struct AuthoredBoard: Encodable {
  var skill: String
  var instruction: String
  var moves: [String]
  var targetMove: String
}

@available(iOS 26.0, macOS 26.0, *)
enum AppleCoachOutput {
  private enum OutputError: Error {
    case unsupportedSchema
    case invalidOutput
  }

  static func generate(
    using session: GenerativeModelSession,
    prompt: String,
    schema: String
  ) async throws -> String {
    guard let object = try JSONSerialization.jsonObject(with: Data(schema.utf8)) as? [String: Any],
          let properties = object["properties"] as? [String: Any] else {
      throw OutputError.unsupportedSchema
    }
    let fields = Set(properties.keys)
    let request = "\(prompt)\n\nRequest-specific response rules: \(schema)"
    let encoder = JSONEncoder()
    let encoded: Data
    if fields == ["skill", "instruction", "prompt", "options", "correctIndices", "optionFeedback"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: AuthoredQuiz.self).content)
    } else if fields == ["prompt", "correctAnswer", "wrongAnswer", "explanation"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: CompactQuiz.self).content)
    } else if fields == ["skill", "instruction", "subject", "verb", "object", "time"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: AuthoredSentence.self).content)
    } else if fields == ["choice"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: PracticeChoice.self).content)
    } else if fields == ["skill", "instruction", "terms", "options", "step"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: AuthoredPattern.self).content)
    } else if fields == ["skill", "instruction", "operation", "left", "right"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: AuthoredMath.self).content)
    } else if fields == ["skill", "instruction", "moves", "targetMove"] {
      encoded = try encoder.encode(try await session.respond(to: request, generating: AuthoredBoard.self).content)
    } else if fields == ["reply", "move", "practice"] {
      let response = try await session.respond(to: request, generating: LessonCoachOutput.self)
      encoded = try encoder.encode(response.content)
    } else if fields.isSuperset(of: ["reply", "move", "practice"]),
              fields.isSubset(of: ["reply", "move", "practice", "visual", "highlight"]) {
      let response = try await session.respond(to: request, generating: VisualLessonCoachOutput.self)
      encoded = try encoder.encode(response.content)
    } else if fields == ["move"] {
      let response = try await session.respond(to: request, generating: DamasCoachOutput.self)
      encoded = try encoder.encode(response.content)
    } else if fields.contains("reply"),
              fields.isSubset(of: ["reply", "name", "tiles", "live"]) {
      let response = try await session.respond(to: request, generating: HomeCoachOutput.self)
      encoded = try encoder.encode(response.content)
    } else {
      throw OutputError.unsupportedSchema
    }

    guard let output = try JSONSerialization.jsonObject(with: encoded) as? [String: Any] else {
      throw OutputError.invalidOutput
    }
    let requestedOutput = output.filter { fields.contains($0.key) }
    let json = try JSONSerialization.data(withJSONObject: requestedOutput)
    return String(decoding: json, as: UTF8.self)
  }
}
