Game Setup

-Game is a 'Case of the Golden Idol' style puzzle game.  
-Should use .gd script for logic.
-There are two main interfaces
    1 - The main interface which players click around to reveal different parts of the scene.  Players can click on parts of the scene to switch between different areas. each area is just a new pixel art background. these will be provided as png images. small animated arrows indicate that clicking these parts will move to a new scene (i'll call these arrows).
    -some parts of the scene have small glowing points of light (i will call sparkles), clicking these should unlock words.
    -Within the main scene players can also click on objects which brings up a window (called details window) which pops up above the scene. these windows also have sparkles and can be clicked to give words.
    2 - The solving interface is where the game places words that have been unlocked in a word bank. 
    -Words in the wordbank are grababble and can be moved around.
    -They can be placed in pre-established sentences (with missing words).
    -Once sentence are completed correctly game can advance and go to next level. A button which says level complete should pop up.  A setence should also appear on the solving screen which says 'all words filled correctly'.
-Interface needs a toggle to switch between interfaces.  This should be permananently viewable.