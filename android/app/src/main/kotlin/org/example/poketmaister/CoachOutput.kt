package org.example.poketmaister

import com.google.firebase.ai.GenerativeModel
import com.google.firebase.ai.InferenceSource
import com.google.firebase.ai.annotations.Generable
import com.google.firebase.ai.annotations.Guide
import com.google.firebase.ai.type.JsonSchema
import com.google.firebase.ai.type.PublicPreviewAPI
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.encodeToJsonElement
import kotlinx.serialization.json.jsonObject

@Serializable
@Generable(description = "A coach reply for the current lesson or position")
data class LessonCoachOutput(
    val reply: String,
    @Guide(description = "Copy one allowed move exactly, or use an empty string")
    val move: String,
    @Guide(enumValues = ["none", "show"])
    val practice: String,
) {
    companion object
}

@Serializable
@Generable(description = "A lesson coach reply with an app-owned visual and highlight")
data class VisualLessonCoachOutput(
    val reply: String,
    val move: String,
    @Guide(enumValues = ["none", "show"]) val practice: String,
    @Guide(enumValues = ["none", "motion", "forces", "heatFlow", "mapScale", "latitude", "sentence", "pattern", "numberLine"])
    val visual: String,
    @Guide(enumValues = ["none", "leftForce", "rightForce", "netForce", "leftHeatBlock", "rightHeatBlock", "heatTransfer", "equator", "latitudeMarker"])
    val highlight: String,
) { companion object }

@Serializable
@Generable(description = "One legal Damas path for the current turn")
data class DamasCoachOutput(val move: String) {
    companion object
}

@Serializable
@Generable(description = "One requested Home card operation")
data class HomeCardOutput(
    @Guide(enumValues = ["board", "coach", "moves"])
    val tile: String,
    @Guide(enumValues = ["show", "hide", "first", "last", "before", "after"])
    val action: String,
    @Guide(enumValues = ["", "board", "coach", "moves"])
    val anchor: String,
) {
    companion object
}

@Serializable
@Generable(description = "A Home reply with only the requested editable settings")
data class HomeCoachOutput(
    val reply: String,
    val name: String? = null,
    @Guide(description = "Requested card edits, or an empty list", maxItems = 6)
    val tiles: List<HomeCardOutput>? = null,
    val live: Boolean? = null,
) {
    companion object
}

@Serializable
@Generable(description = "One original multiple-choice question")
data class AuthoredQuiz(
    val skill: String,
    val instruction: String,
    val prompt: String,
    @Guide(maxItems = 3) val options: List<String>,
    @Guide(maxItems = 3) val correctIndices: List<Int>,
    @Guide(maxItems = 3) val optionFeedback: List<String>,
) { companion object }
@Serializable
@Generable(description = "One concise multiple-choice question")
data class CompactQuiz(
    val prompt: String,
    val correctAnswer: String,
    val wrongAnswer: String,
    val explanation: String,
) { companion object }
@Serializable
@Generable(description = "An English sentence ordering exercise")
data class AuthoredSentence(
    val skill: String,
    val instruction: String,
    val subject: String,
    val verb: String,
    val objectText: String,
    val time: String,
) { companion object }
@Serializable
@Generable(description = "One candidate code selected from the supplied choices")
data class PracticeChoice(val choice: String) { companion object }
@Serializable
@Generable(description = "An arithmetic pattern exercise")
data class AuthoredPattern(val skill: String, val instruction: String, val terms: List<Int>, val options: List<Int>, val step: Int) { companion object }
@Serializable
@Generable(description = "A whole-number arithmetic exercise")
data class AuthoredMath(val skill: String, val instruction: String, val operation: String, val left: Int, val right: Int) { companion object }
@Serializable
@Generable(description = "A playable board position as legal moves")
data class AuthoredBoard(val skill: String, val instruction: String, val moves: List<String>, val targetMove: String) { companion object }

internal enum class CoachOutputShape { LESSON, VISUAL_LESSON, DAMAS, HOME, QUIZ, COMPACT_QUIZ, SENTENCE, CHOICE, PATTERN, MATH, BOARD }

internal fun coachOutputShape(keys: Set<String>): CoachOutputShape {
    return when {
        keys == setOf("skill", "instruction", "prompt", "options", "correctIndices", "optionFeedback") -> CoachOutputShape.QUIZ
        keys == setOf("prompt", "correctAnswer", "wrongAnswer", "explanation") -> CoachOutputShape.COMPACT_QUIZ
        keys == setOf("skill", "instruction", "subject", "verb", "object", "time") -> CoachOutputShape.SENTENCE
        keys == setOf("choice") -> CoachOutputShape.CHOICE
        keys == setOf("skill", "instruction", "terms", "options", "step") -> CoachOutputShape.PATTERN
        keys == setOf("skill", "instruction", "operation", "left", "right") -> CoachOutputShape.MATH
        keys == setOf("skill", "instruction", "moves", "targetMove") -> CoachOutputShape.BOARD
        keys == setOf("reply", "move", "practice") -> CoachOutputShape.LESSON
        keys.containsAll(setOf("reply", "move", "practice")) &&
            setOf("reply", "move", "practice", "visual", "highlight").containsAll(keys) -> CoachOutputShape.VISUAL_LESSON
        keys == setOf("move") -> CoachOutputShape.DAMAS
        "reply" in keys &&
            setOf("reply", "name", "tiles", "live").containsAll(keys) -> CoachOutputShape.HOME
        else -> throw IllegalArgumentException("Unsupported coach response schema")
    }
}

@OptIn(PublicPreviewAPI::class)
internal suspend fun generateCoachOutput(
    model: GenerativeModel,
    prompt: String,
    requestSchema: String,
): String {
    val properties = Json.parseToJsonElement(requestSchema).jsonObject["properties"] as? JsonObject
        ?: throw IllegalArgumentException("Expected a coach response object schema")
    // Generated schemas constrain the output type. Allowed moves and editable cards vary per request.
    val shape = coachOutputShape(properties.keys)
    val alias = if (shape == CoachOutputShape.SENTENCE) "\nThe objectText field corresponds to object in the response rules." else ""
    val request = "$prompt\n\nRequest-specific response rules: $requestSchema$alias"
    val output = when (shape) {
        CoachOutputShape.LESSON -> model.generateCoachObject(request, LessonCoachOutput.firebaseAISchema())
        CoachOutputShape.VISUAL_LESSON -> model.generateCoachObject(request, VisualLessonCoachOutput.firebaseAISchema())
        CoachOutputShape.DAMAS -> model.generateCoachObject(request, DamasCoachOutput.firebaseAISchema())
        CoachOutputShape.QUIZ -> model.generateCoachObject(request, AuthoredQuiz.firebaseAISchema())
        CoachOutputShape.COMPACT_QUIZ -> model.generateCoachObject(request, CompactQuiz.firebaseAISchema())
        CoachOutputShape.SENTENCE -> model.generateCoachObject(request, AuthoredSentence.firebaseAISchema())
        CoachOutputShape.CHOICE -> model.generateCoachObject(request, PracticeChoice.firebaseAISchema())
        CoachOutputShape.PATTERN -> model.generateCoachObject(request, AuthoredPattern.firebaseAISchema())
        CoachOutputShape.MATH -> model.generateCoachObject(request, AuthoredMath.firebaseAISchema())
        CoachOutputShape.BOARD -> model.generateCoachObject(request, AuthoredBoard.firebaseAISchema())
        CoachOutputShape.HOME -> model.generateCoachObject(request, HomeCoachOutput.firebaseAISchema())
    }
    return coachOutputJson(output, properties.keys)
}

internal fun coachOutputJson(output: JsonObject, requestedFields: Set<String>): String {
    val normalized = if ("object" in requestedFields && "objectText" in output) {
        (output - "objectText") + ("object" to output.getValue("objectText"))
    } else output
    return JsonObject(normalized.filterKeys { it in requestedFields }).toString()
}

@OptIn(PublicPreviewAPI::class)
private suspend inline fun <reified T : Any> GenerativeModel.generateCoachObject(
    prompt: String,
    schema: JsonSchema<T>,
): JsonObject {
    val output = generateObject(schema, prompt)
    check(output.response.inferenceSource == InferenceSource.ON_DEVICE) {
        "The response was not generated on the device"
    }
    return Json.encodeToJsonElement(checkNotNull(output.getObject())).jsonObject
}
