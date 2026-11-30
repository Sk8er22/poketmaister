Pocketmaister
=============

.. image:: assets/images/poketmaister_professor.png
   :alt: The Pocketmaister professor
   :width: 96

A child moves a chess piece and asks, “Why was that a mistake?” Pocketmaister gives
the tutor the new position. In physics, the same child can ask which force pushes
left and see that arrow light up. The question, the explanation and the thing
being explained stay together.

Pocketmaister is a free Flutter learning app for children aged 4–12, built for
families with limited access to individual tutoring. Seven professors guide
practice in chess, draughts, maths, English, logic, geography and physics.

**Try it in Chrome at** https://pocketmaister.com/

`Run locally <docs/DEVELOPMENT.rst>`_ · `Apache 2.0 <LICENSE>`_ · `Third-party acknowledgements <NOTICE>`_

Try a lesson
------------

1. Open the app in desktop Chrome and sign in. Choose a starting level when prompted.
2. Open **Everyday Physics**. Ask “Show me the left force arrow.” Open the
   offered force lab if prompted. Switch between Practice and Conversation and
   look for the same highlighted arrow.
3. Try **Chess**. Play a legal move, then ask what the opponent threatens. The
   board engine supplies the position and legal moves that ground the tutor's reply.
4. Open **My star trail** to see completed skills and the next step for each
   subject. On a device without a ready model, you can still play, answer
   questions and earn progress through built-in activities.

How a tutoring turn works
-------------------------

**One session owns both views.** A tap, move or quiz answer updates the subject's
session. Flutter can show the activity as a main card or an interactive card in
Conversation. Switching views keeps the same board or exercise. The session
supplies the tutor with the current facts, such as a selected answer or a board
position. Subject-specific notes and a bounded conversation history provide
context. `Session controller <lib/presentation/studio/subject_tutor.dart>`_ ·
`Lesson state <lib/presentation/lesson_practice/lesson_session.dart>`_

**The tutor explains and points.** Pocketmaister's generative UI (GenUI, also
called Gen2UI here) combines words for the learner with a structured visual
choice. A physics reply can contain these fields::

    {
      "reply": "The left arrow shows the push to the left.",
      "visual": "forces",
      "highlight": "leftForce"
    }

**A2UI renders the choice.** Dart checks that the visual belongs to the active
subject and that the highlight belongs to that visual. It maps the example to
``ForceLab``, creates an A2UI v1.0 surface and sends a component update selecting
the arrow. The Flutter catalog supplies the actual widget and its interactions.
App code calculates the forces, checks legal moves, grades answers and awards
progress.
`Tutor reply parsing <lib/data/coach/local_coach.dart>`_ ·
`Visual vocabulary <lib/data/coach/coach_visual.dart>`_ ·
`A2UI surface and catalog <lib/presentation/studio/chat_practice_surface.dart>`_

Where the AI runs
-----------------

Pocketmaister uses the **on-device mode of the Firebase AI Logic hybrid SDK**.
The learning demo runs model-generated replies locally. Cloud inference and
automatic cloud fallback are unavailable in this edition. When the local model
cannot run, built-in lessons, rules and feedback keep practice available.

* **Chrome** uses the browser's built-in Gemini Nano model. The adapter checks
  browser availability, prepares the model, requests schema-constrained output
  with ``ONLY_ON_DEVICE``, and verifies that the SDK reports ``ON_DEVICE`` before
  accepting a response. The browser manages the model version and download.
  `Web SDK calls <tool/web_ai/adapter_core.js>`_
* **Android** includes a Flutter platform channel using Firebase AI Logic's
  on-device preview. **iOS** includes a bridge to the Apple Foundation Models
  system model through Firebase AI Logic. Chrome is the hosted judging path.
  `Android bridge <android/app/src/main/kotlin/org/example/poketmaister/OnDeviceAiChannel.kt>`_ ·
  `iOS bridge <ios/Runner/OnDeviceAIBridge.swift>`_
* **Network and storage** have distinct roles. Firebase Authentication signs
  learners in and App Check attests the app. A first visit and model download
  need connectivity. After online setup, the web build caches its assets.
  Practice progress and saved subject conversations belong to the signed-in
  account on this device. `Local storage <lib/data/studio/studio_preferences.dart>`_ ·
  `Offline build and setup <docs/DEVELOPMENT.rst>`_

What we built for the hackathon
-------------------------------

We started from the `L+R Flutter template <https://github.com/Sk8er22/flutter-template-taller>`_.
Pocketmaister adds the seven learning paths, interactive subject activities,
current-activity tutoring, local inference bridges, A2UI practice surfaces and
the per-subject star trail. The same Flutter UI serves the web and native
targets. Upstream code and assets retain their licenses.

To inspect the behavior, start with the `web adapter tests <tool/web_ai/adapter.test.js>`_,
the `interactive chat tests <test/studio/chat_practice_surface_test.dart>`_
and the `learning path tests <test/studio/learning_path_test.dart>`_.
