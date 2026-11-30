package org.example.poketmaister

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.encodeToJsonElement
import kotlinx.serialization.json.jsonObject
import org.junit.Assert.assertEquals
import org.junit.Test

class CoachOutputTest {
    @Test
    fun routesLessonDamasAndEachHomeEditShape() {
        assertEquals(CoachOutputShape.LESSON, coachOutputShape(setOf("reply", "move", "practice")))
        assertEquals(CoachOutputShape.DAMAS, coachOutputShape(setOf("move")))
        val editable = listOf("name", "tiles", "live")
        for (mask in 0 until (1 shl editable.size)) {
            val selected = editable.filterIndexed { index, _ -> mask and (1 shl index) != 0 }
            assertEquals(
                CoachOutputShape.HOME,
                coachOutputShape(setOf("reply") + selected),
            )
        }
    }

    @Test
    fun routesLessonVisualAndHighlightShapes() {
        val base = setOf("reply", "move", "practice")
        for (extra in listOf(setOf("visual"), setOf("highlight"), setOf("visual", "highlight"))) {
            assertEquals("VISUAL_LESSON", coachOutputShape(base + extra).name)
        }
    }

    @Test
    fun routesAuthoredExerciseShapes() {
        assertEquals(CoachOutputShape.QUIZ, coachOutputShape(setOf("skill", "instruction", "prompt", "options", "correctIndices", "optionFeedback")))
        assertEquals(CoachOutputShape.COMPACT_QUIZ, coachOutputShape(setOf("prompt", "correctAnswer", "wrongAnswer", "explanation")))
        assertEquals(CoachOutputShape.SENTENCE, coachOutputShape(setOf("skill", "instruction", "subject", "verb", "object", "time")))
        assertEquals(CoachOutputShape.CHOICE, coachOutputShape(setOf("choice")))
        assertEquals(CoachOutputShape.PATTERN, coachOutputShape(setOf("skill", "instruction", "terms", "options", "step")))
        assertEquals(CoachOutputShape.MATH, coachOutputShape(setOf("skill", "instruction", "operation", "left", "right")))
        assertEquals(CoachOutputShape.BOARD, coachOutputShape(setOf("skill", "instruction", "moves", "targetMove")))
    }

    @Test
    fun serializesSimplifiedExercises() {
        val quiz = AuthoredQuiz("grammar", "Choose", "Which?", listOf("a", "b", "c"), listOf(1), listOf("no", "yes", "no"))
        assertEquals(
            Json.parseToJsonElement("""{"skill":"grammar","instruction":"Choose","prompt":"Which?","options":["a","b","c"],"correctIndices":[1],"optionFeedback":["no","yes","no"]}"""),
            Json.parseToJsonElement(Json.encodeToString(quiz)),
        )
        val sentence = AuthoredSentence("grammar", "Order", "baker", "bake", "bread", "every_morning")
        assertEquals(
            Json.parseToJsonElement("""{"skill":"grammar","instruction":"Order","subject":"baker","verb":"bake","object":"bread","time":"every_morning"}"""),
            Json.parseToJsonElement(coachOutputJson(Json.encodeToJsonElement(sentence).jsonObject, setOf("skill", "instruction", "subject", "verb", "object", "time"))),
        )
    }

    @Test
    fun serializesSingleChoice() {
        val choice = PracticeChoice("candidate_12")
        assertEquals(
            Json.parseToJsonElement("""{"choice":"candidate_12"}"""),
            Json.parseToJsonElement(coachOutputJson(Json.encodeToJsonElement(choice).jsonObject, setOf("choice"))),
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsChoiceWithUnexpectedFields() {
        coachOutputShape(setOf("choice", "scenario"))
    }

    @Test
    fun serializesCompactQuiz() {
        val quiz = CompactQuiz("Which?", "Yes", "No", "Because.")
        assertEquals(
            Json.parseToJsonElement("""{"prompt":"Which?","correctAnswer":"Yes","wrongAnswer":"No","explanation":"Because."}"""),
            Json.parseToJsonElement(Json.encodeToString(quiz)),
        )
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsAnUnsupportedResponseBeforeInference() {
        coachOutputShape(setOf("reply", "account"))
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsUnknownVisualLessonFields() {
        coachOutputShape(setOf("reply", "move", "practice", "visual", "account"))
    }

    @Test
    fun filtersUnrequestedVisualLessonFields() {
        val visual = VisualLessonCoachOutput("Look.", "", "none", "forces", "leftForce")
        val output = Json.encodeToJsonElement(visual).jsonObject
        assertEquals(
            Json.parseToJsonElement("""{"reply":"Look.","move":"","practice":"none","visual":"forces"}"""),
            Json.parseToJsonElement(coachOutputJson(output, setOf("reply", "move", "practice", "visual"))),
        )
    }

    @Test
    fun passesTypedRepliesToFlutterWithOnlySuppliedFields() {
        assertEquals(
            Json.parseToJsonElement("""{"reply":"Use the center.","move":"d2d4","practice":"show"}"""),
            Json.parseToJsonElement(Json.encodeToString(LessonCoachOutput("Use the center.", "d2d4", "show"))),
        )
        assertEquals(
            Json.parseToJsonElement("""{"move":"c4-e6"}"""),
            Json.parseToJsonElement(Json.encodeToString(DamasCoachOutput("c4-e6"))),
        )
        val home = HomeCoachOutput(
            reply = "Done.", tiles = listOf(HomeCardOutput("moves", "first", "")),
        )
        assertEquals(
            Json.parseToJsonElement("""{"reply":"Done.","tiles":[{"tile":"moves","action":"first","anchor":""}]}"""),
            Json.parseToJsonElement(Json.encodeToString(home)),
        )
    }

    @Test
    fun returnsOnlyRequestedFieldsFromTheSharedHomeSchema() {
        val home = HomeCoachOutput(
            reply = "Done.", name = "Casey", tiles = emptyList(), live = false,
        )
        val output = Json.encodeToJsonElement(home).jsonObject
        val nameOnly = coachOutputJson(output, setOf("reply", "name"))
        assertEquals(
            Json.parseToJsonElement("""{"reply":"Done.","name":"Casey"}"""),
            Json.parseToJsonElement(nameOnly),
        )
        val tilesOnly = coachOutputJson(output, setOf("reply", "tiles"))
        assertEquals(
            Json.parseToJsonElement("""{"reply":"Done.","tiles":[]}"""),
            Json.parseToJsonElement(tilesOnly),
        )
    }
}
