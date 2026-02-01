# How the Game Works

This is a "Case of the Golden Idol" style puzzle game built in Godot 4.5. Players explore pixel art scenes, find hidden words by clicking on glowing sparkles, and then use those words to fill in sentences on a separate solving screen. This document explains every component in detail.

---

## High-Level Structure

The game has two interfaces that the player switches between using a button in the top-right corner:

1. **Exploration Interface** -- The player clicks around pixel art backgrounds. They can navigate between different areas (e.g. an outdoor village and the inside of a cottage) by clicking small animated arrows. Glowing sparkles on the scene either unlock words directly or open detail windows (close-up views of objects) that contain their own sparkles.

2. **Solving Interface** -- A dark parchment-coloured screen where the player sees sentences with missing words. Words they have collected appear in a word bank at the bottom. They drag words from the bank into the blanks. When every blank is filled correctly, a success message and "Level Complete" button appear.

Both interfaces are always present in the scene tree. Toggling just changes which one is visible. This means all state (collected words, placed words) is preserved when switching back and forth.

---

## File Overview

```
project.godot                      -- Project config (viewport size, autoload, texture filter)

scripts/
  game_state.gd                    -- Autoload singleton: all shared state and signals
  main.gd                          -- Root controller: interface toggle, level loading
  exploration_interface.gd         -- Background swapping, spawning sparkles and arrows
  solving_interface.gd             -- Sentence display, word bank, drag/drop, completion
  detail_window.gd                 -- Popup window for examining objects up close
  sparkle.gd                       -- Glowing clickable point of light
  nav_arrow.gd                     -- Animated navigation arrow
  draggable_word.gd                -- A word in the word bank that can be dragged
  word_blank.gd                    -- A blank slot in a sentence where words are dropped

scenes/
  main.tscn                        -- Root scene (holds both interfaces + toggle button)
  exploration_interface.tscn       -- Exploration view layout
  solving_interface.tscn           -- Solving view layout
  detail_window.tscn               -- Popup panel layout

resources/
  level_data.gd                    -- Custom Resource class: defines a full level
  area_data.gd                     -- Custom Resource class: defines one explorable area

images/
  winterbackground.png             -- First scene: snowy village with cottage and signpost
  inside cottage.png               -- Second scene: old man in bed, letter on table
  letter.png                       -- Detail image: close-up of a letter reading "Dear Margret,"
```

---

## Component-by-Component Breakdown

### 1. GameState (`scripts/game_state.gd`)

This is the backbone of the entire game. It is registered as an autoload singleton in `project.godot`, which means every other script can access it globally as `GameState`.

**What it stores:**
- `unlocked_words` -- A list of all words the player has found so far (e.g. `["Aber", "Margret"]`).
- `placed_words` -- A dictionary mapping blank IDs to the words the player has dragged into them (e.g. `{"blank_1": "Aber"}`).
- `clicked_sparkle_ids` -- A list of sparkle IDs that have already been clicked. This prevents sparkles from reappearing when the player navigates away and comes back.
- `current_area_id` -- Which exploration area is currently being shown (e.g. `"winter_village"`).
- `current_level_data` -- The full level data object containing all areas, sentences, and correct answers.

**Signals it emits:**
- `word_unlocked(word)` -- Fired when a new word is collected. The solving interface listens for this and adds the word to the word bank.
- `word_placed(blank_id, word)` -- Fired when a word is dropped into a blank. Triggers a completion check.
- `word_removed(blank_id, word)` -- Fired when a word is removed from a blank (by clicking it).
- `level_completed` -- Fired when all blanks are filled correctly.
- `level_reset` -- Fired when the player presses "Level Complete" and the game resets. Both interfaces listen for this and rebuild themselves.

**Key methods:**
- `unlock_word(word)` -- Adds a word to `unlocked_words` if it is not already there, and emits `word_unlocked`.
- `mark_sparkle_clicked(sparkle_id)` / `is_sparkle_clicked(sparkle_id)` -- Tracks which sparkles have been consumed so they do not reappear.
- `check_completion()` -- Compares `placed_words` against the level's `correct_answers` dictionary. Returns true only if every blank has the right word.
- `reset_level()` -- Clears all state (words, sparkles, placements) and emits `level_reset`.

**Sound effects:**
GameState also holds two `AudioStreamPlayer` nodes for sound effects. The sounds are generated procedurally at startup using `_generate_sound()`, which creates a short sine wave with exponential decay -- no audio files needed. The sparkle sound is a higher-pitched ping (880 Hz), and the arrow sound is a lower pop (440 Hz). Scripts call `GameState.play_sparkle_sound()` or `GameState.play_arrow_sound()` when the player clicks something.

---

### 2. Main Scene (`scenes/main.tscn` + `scripts/main.gd`)

This is the root scene that Godot loads when the game starts (set via `run/main_scene` in `project.godot`).

**Scene tree:**
```
Main (Control)
  +-- ExplorationInterface (instanced from exploration_interface.tscn)
  +-- SolvingInterface (instanced from solving_interface.tscn, starts hidden)
  +-- ToggleButton (Button, top-right corner, z_index=10 so it is always on top)
```

**What `main.gd` does:**
- On startup (`_ready`), it enables physics object picking on the viewport, connects the toggle button, calls `_load_test_level()` to build the level data, and tells both interfaces to initialize.
- The toggle button switches which interface is visible and updates its own text between "Solve" and "Explore".
- `_load_test_level()` constructs the test level entirely in code using `LevelData` and `AreaData` resource objects. It defines two areas (winter village and inside cottage), their sparkles and arrows with pixel positions, the solving sentence with `{blank_1}` and `{blank_2}` tokens, and the correct answers. This data is passed to `GameState.load_level()`.

---

### 3. Level Data (`resources/level_data.gd` + `resources/area_data.gd`)

These define custom Resource classes that structure how level data is organised.

**LevelData** contains:
- `level_name` -- Display name (e.g. "The Winter of 1910").
- `starting_area_id` -- Which area the player sees first.
- `areas` -- An array of `AreaData` objects.
- `sentences` -- An array of sentence strings with `{blank_id}` tokens marking where blanks go.
- `correct_answers` -- A dictionary mapping each blank ID to the correct word.

**AreaData** contains:
- `area_id` -- A unique string identifier (e.g. `"winter_village"`).
- `background_image` -- Path to the PNG image (e.g. `"res://images/winterbackground.png"`).
- `sparkles` -- An array of dictionaries. Each sparkle has an `id`, `position` (Vector2 in pixel coordinates), `word` (the word to unlock, or empty string), `detail_image` (path to a detail image, or empty string), and `detail_sparkles` (an array of further sparkle dictionaries that appear inside the detail window).
- `arrows` -- An array of dictionaries. Each arrow has a `position`, `target_area_id` (which area clicking the arrow navigates to), and `direction` (which way the arrow points: "left", "right", "up", or "down").

The system is data-driven. To add a new level, you create new `LevelData` and `AreaData` objects, add images, and define sparkles/arrows/sentences. No new scene files are needed.

---

### 4. Exploration Interface (`scenes/exploration_interface.tscn` + `scripts/exploration_interface.gd`)

This is the main scene the player interacts with to explore and find words.

**Scene tree:**
```
ExplorationInterface (Control, fills screen)
  +-- Background (TextureRect, fills screen, mouse_filter=IGNORE)
  +-- InteractablesLayer (Control, fills screen, mouse_filter=IGNORE)
  +-- DetailWindowLayer (Node, container for popup windows)
```

The `Background` is a `TextureRect` that displays the current area's pixel art image. Its `mouse_filter` is set to IGNORE so clicks pass through to the sparkles and arrows.

The `InteractablesLayer` is a plain Control that acts as a container. Sparkles and arrows are added as children of this node. When the player navigates to a different area, all children are removed and new ones are spawned.

**How area loading works (`load_area` method):**
1. Sets `GameState.current_area_id` to the new area.
2. Calls `_clear_interactables()` which removes all children from the InteractablesLayer using `queue_free()`.
3. Looks up the area data from `GameState.get_area_data()`.
4. Sets the Background's texture to the area's image.
5. Loops through the area's sparkle data. For each sparkle that has not already been clicked (checked via `GameState.is_sparkle_clicked`), it creates a new Control node, attaches the sparkle script, adds it to the tree, then calls `setup()` to position it and configure its behaviour.
6. Does the same for arrows.

**When a sparkle is clicked**, the exploration interface checks: if the sparkle has a `word_to_unlock`, it calls `GameState.unlock_word()`. If the sparkle has a `detail_image`, it opens a detail window.

**When an arrow is clicked**, it calls `load_area()` with the arrow's target area ID, which swaps the background and rebuilds all interactables.

---

### 5. Sparkle (`scripts/sparkle.gd`)

A sparkle is a small glowing point of light that the player can click. It extends `Control` so it participates in Godot's GUI input system.

**Visual:** When the sparkle's `_ready()` runs, it creates a `CPUParticles2D` child positioned at the centre of the control. The particles emit continuously with a warm gold colour (`Color(1.0, 0.95, 0.6)`), small scale, and zero gravity, giving a gentle twinkling effect. No sprite images are needed.

**Click area:** The Control's `size` is set to 60x60 pixels (a radius of 30 around the centre). `mouse_filter` is set to `STOP` so it captures mouse events, and the cursor changes to a pointing hand when hovering.

**Click behaviour (`_gui_input`):**
1. Checks if this sparkle has already been clicked via `GameState.is_sparkle_clicked()`.
2. If not, marks it as clicked in GameState, plays the sparkle sound, emits the `sparkle_clicked` signal, and runs a collect animation.
3. The collect animation scales the node up to 2x and fades it to transparent over 0.3 seconds, then removes it from the tree.

**`setup()` method:** Called after the node is added to the scene tree. It reads from a dictionary to set the sparkle's position (offset by the radius so the position refers to the centre), its ID, the word it unlocks, and any detail window data.

---

### 6. Navigation Arrow (`scripts/nav_arrow.gd`)

An arrow is a small white triangle that bobs up and down, indicating the player can click it to move to another area. Like sparkles, it extends `Control`.

**Visual:** In the `setup()` method, a `Polygon2D` child is created with three vertices forming a triangle. The direction of the triangle matches the `arrow_direction` property ("left", "right", "up", or "down"). The colour is semi-transparent white.

**Bobbing animation:** After setup, `_start_bobbing()` creates a looping tween that moves the arrow's Y position up and down by 6 pixels with a sine ease, giving it a gentle floating motion.

**Click behaviour:** On left click, it plays the arrow sound via GameState and emits `arrow_clicked` with the target area ID. The exploration interface listens for this and calls `load_area()`.

---

### 7. Detail Window (`scenes/detail_window.tscn` + `scripts/detail_window.gd`)

The detail window is a popup that appears when the player clicks certain sparkles (ones that have a `detail_image` set). For example, clicking the sparkle on the letter in the cottage opens a close-up view of the letter.

**Scene tree:**
```
DetailWindow (CanvasLayer, layer=10 so it renders above everything)
  +-- Backdrop (ColorRect, fills screen, semi-transparent black)
  +-- Panel (PanelContainer, centred, 1000x760 pixels)
       +-- MarginContainer
            +-- VBoxContainer
                 +-- TopBar (HBoxContainer, right-aligned)
                 |    +-- CloseButton (Button, "X")
                 +-- ImageHolder (Control, fills remaining space)
                      +-- DetailImage (TextureRect, fills ImageHolder)
                      +-- SparkleContainer (Control, overlays DetailImage)
```

**How it works:**
1. The exploration interface instantiates `detail_window.tscn` and adds it to the `DetailWindowLayer`.
2. It calls `setup(image_path, sparkles)` which loads the texture into the `DetailImage` TextureRect and stores the sparkle data.
3. After one frame (using `await get_tree().process_frame` to let the layout settle), it calls `_spawn_sparkles()`.
4. `_spawn_sparkles()` calculates how the source image maps onto the displayed TextureRect (accounting for aspect-ratio scaling and centring), then transforms sparkle positions from source-image coordinates to display coordinates. It creates sparkle Control nodes in the `SparkleContainer` at those mapped positions.
5. Clicking the backdrop or the close button plays a fade-out animation and removes the window.

The one-frame wait is important. On the first playthrough, the TextureRect resizes when the image loads. On subsequent playthroughs the image is cached and no resize occurs. Waiting a frame ensures the layout has settled before calculating sparkle positions regardless.

---

### 8. Solving Interface (`scenes/solving_interface.tscn` + `scripts/solving_interface.gd`)

This is where the player puts together the puzzle by dragging words into blanks.

**Scene tree:**
```
SolvingInterface (Control, fills screen)
  +-- Background (PanelContainer, dark brown #2a1f14)
       +-- MarginContainer (120px horizontal, 80px vertical padding)
            +-- VBoxContainer
                 +-- TitleLabel ("What happened?")
                 +-- SentenceContainer (VBoxContainer, sentences go here)
                 +-- Separator (HSeparator)
                 +-- WordBankLabel ("Word Bank")
                 +-- WordBank (HFlowContainer, draggable words go here)
                 +-- CompletionLabel ("All words filled correctly!", hidden)
                 +-- LevelCompleteButton ("Level Complete", hidden)
```

**Sentence building (`_build_sentences`):**
The solving interface parses the sentence strings from the level data. It uses a regular expression (`\{(\w+)\}`) to find blank tokens like `{blank_1}`. For each sentence:
- Text before/between/after blanks is split into individual words, each becoming a `Label` node.
- Each `{blank_id}` token becomes a `WordBlank` node (see below).
- All nodes are added to an `HFlowContainer` which handles line wrapping naturally.

**Word bank (`_rebuild_word_bank` and `_on_word_unlocked`):**
Each word in `GameState.unlocked_words` gets a `DraggableWord` node (see below) added to the `WordBank` HFlowContainer. When a new word is unlocked (even while the solving interface is hidden), the `word_unlocked` signal triggers `_on_word_unlocked` which adds the word immediately.

**Completion:**
When `GameState.level_completed` fires, the success label and button become visible. Pressing the button calls `GameState.reset_level()`, which clears all state and emits `level_reset`. The solving interface responds by rebuilding sentences and clearing the word bank.

---

### 9. Draggable Word (`scripts/draggable_word.gd`)

A draggable word is a small pill-shaped label in the word bank. It extends `PanelContainer` and uses Godot's built-in drag-and-drop system.

**Visual:** A `Label` child displays the word text. The panel has a dark brown background with a lighter brown border and rounded corners, matching the parchment theme.

**Dragging (`_get_drag_data`):**
When the player starts dragging, Godot calls this method. It creates a `Label` as the drag preview (the ghost that follows the cursor), dims the original to 30% opacity, and returns a dictionary containing the word text and a reference to itself. If the word is already placed in a blank, dragging is disabled (returns null).

**Drop feedback (`_notification`):**
When a drag ends (regardless of whether it was a successful drop), `NOTIFICATION_DRAG_END` fires. If the word was not placed in a blank, its opacity is restored to full.

**Placed state (`set_placed`):**
When a word is successfully dropped into a blank, the blank calls `set_placed(true)` on it, which hides it from the word bank. When the word is released from a blank, `set_placed(false)` makes it visible again.

---

### 10. Word Blank (`scripts/word_blank.gd`)

A word blank is a drop target in the sentence. It extends `PanelContainer` and uses Godot's built-in drag-and-drop system for receiving drops.

**Visual:** Shows "_______" when empty. Has a dark background with a faded border. When a word is placed in it, the border becomes solid and the label shows the word.

**Receiving drops (`_can_drop_data` and `_drop_data`):**
- `_can_drop_data` returns true only if the drag data is a word dictionary and the blank is currently empty.
- `_drop_data` stores the word, updates the label, changes the visual style to "filled", marks the source draggable word as placed, and calls `GameState.place_word()` which triggers a completion check.

**Releasing words (`_gui_input`):**
If the player clicks on a filled blank, `_release_word()` is called. It tells GameState to remove the word, restores the source draggable to the word bank, clears the blank's label back to "_______", and resets the visual style.

---

## How a Full Playthrough Works

Here is the complete flow for the test level:

1. The game starts. `main.gd` builds the test level data and loads it into GameState. The exploration interface shows `winterbackground.png` with a sparkle on the signpost and an arrow near the cottage.

2. The player clicks the sparkle on the signpost. The sparkle plays a ping sound, emits `sparkle_clicked`, the exploration interface calls `GameState.unlock_word("Aber")`, and the sparkle fades away. Behind the scenes, the solving interface receives the `word_unlocked` signal and adds "Aber" to the word bank.

3. The player clicks the arrow near the cottage. A pop sound plays, the exploration interface calls `load_area("inside_cottage")`, the background swaps to `inside cottage.png`, and new sparkles/arrows are spawned.

4. The player clicks the sparkle on the letter. Since this sparkle has a `detail_image` set (and no `word`), the exploration interface opens a detail window showing `letter.png`. After one frame, a sparkle appears on the "Dear Margret," text.

5. The player clicks the sparkle on the letter detail. This unlocks "Margret" in the word bank and the sparkle fades away. The player closes the detail window by clicking X or the backdrop.

6. The player clicks the arrow at the bottom to return to the winter village. The player clicks the "Solve" toggle button. The exploration interface hides and the solving interface appears.

7. The solving interface shows: "George was old by now. In the winter of 1910 he lay dying, in his village _______. He still loved _______." The word bank shows "Aber" and "Margret".

8. The player drags "Aber" onto the first blank and "Margret" onto the second blank. Each drop calls `GameState.place_word()`, which checks completion. When both are correct, `GameState.level_completed` fires.

9. The success message "All words filled correctly!" and the "Level Complete" button appear.

10. The player clicks "Level Complete". `GameState.reset_level()` clears everything and emits `level_reset`. Both interfaces rebuild themselves. The game is back at step 1.

---

## Adding New Levels

The system is data-driven. To add a new level:

1. Add your background images to the `images/` folder.
2. In `main.gd` (or a future level-select screen), create new `LevelData` and `AreaData` objects following the same pattern as `_load_test_level()`.
3. Define areas with their background images, sparkle positions, arrow positions, and any detail windows.
4. Define the solving sentences using `{blank_id}` tokens for blanks.
5. Define the `correct_answers` dictionary mapping each blank ID to the right word.
6. Call `GameState.load_level()` with the new data.

No new scene files, scripts, or node types are needed. Everything is driven by the data you provide.

---

## Project Settings

Key settings in `project.godot`:

- **Viewport:** 1536x1024 pixels (matches the image dimensions).
- **Stretch mode:** `canvas_items` with `keep` aspect ratio. This scales the game uniformly if the window is resized, without distortion.
- **Texture filter:** Nearest neighbour (`default_texture_filter=0`). This keeps pixel art crisp when scaled instead of blurring it.
- **Autoload:** `GameState` is registered as `*res://scripts/game_state.gd`, making it a globally accessible singleton.
- **Main scene:** `res://scenes/main.tscn`.
