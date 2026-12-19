# Wader skeleton (lightning strike)

Made 2026-12-19 with ChatGPT's image generator, attaching the wader's standing front frame
(`assets/sprites/wader/wader_front.png`, frame 0, enlarged 4x on white).

## Prompt

Please create a game sprite: the attached chibi character (a small fisher in a yellow wading suit
and a blue beanie) being struck by lightning, shown as a classic cartoon X-ray SKELETON. Same pose,
same front view, same proportions and size as the attached character: big round skull where the big
head is, short little body, arms hanging at the sides, feet apart. Only bones: a cute rounded
cartoon skull with two dark eye sockets, a small nose hole and a toothy grin, a spine, a few ribs,
pelvis, arm and leg bones, simple hand and foot bones. No clothes, no hat, no eyes, no extra organs.
Style: same cute comic style as the character, bright white/pale-blue bones with a thick dark navy
outline, a faint electric blue glow around the bones. Transparent background (real alpha, no
checkerboard), the skeleton alone, nothing else, no lightning bolt, no text. Portrait image, the
skeleton filling the height.

## Result

`wader_skeleton.png`, with real transparency. Cropped and scaled to the wader's visible height in
a frame twice the wader's (241 x 434, `assets/sprites/wader/skeleton.png`); Wader draws it at
FIGURE_HEIGHT in place of the body while the stroke flickers.
