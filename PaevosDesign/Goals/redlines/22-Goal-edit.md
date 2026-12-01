# Redlines: 22-Goal-edit

Measured from the reference render with Outfit loaded. Units are pt (1 css px = 1 pt on the 390 pt wide frame). The mockup draws a fake Dynamic Island and home indicator; they are not part of the app.

Frame: 390 x 844 pt, origin top-left

Text colors on dark surfaces that look white here are white with reduced opacity in the source (see SPEC.md color table). Read text colors as the role, not the literal swatch.

## Text

| y | x | w x h | text | size | weight | color | tracking | line height |
|---:|---:|---|---|---:|---:|---|---:|---:|
| 126 | 32 | 342 x 39.9 | Edit goal | 38 | 200 | #0F2F2A | -1.33 | 39.9 |
| 171.9 | 32 | 342 x 16 | Emergency fund | 13 | 400 | #6C8079 | -0.16 | normal |
| 222.9 | 243.7 | 130.3 x 20 | Emergency fund | 16 | 400 | #0F2F2A | -0.16 | normal |
| 223.4 | 32 | 39.6 x 19 | Name | 15 | 400 | #6C8079 | -0.16 | normal |
| 273.9 | 305.9 | 68.1 x 20 | $5,000 | 16 | 400 | #0F2F2A | -0.16 | normal |
| 274.4 | 32 | 43 x 19 | Target | 15 | 400 | #6C8079 | -0.16 | normal |
| 324.9 | 324.5 | 49.5 x 20 | $120 | 16 | 400 | #0F2F2A | -0.16 | normal |
| 325.4 | 32 | 138.5 x 19 | Set aside each month | 15 | 400 | #6C8079 | -0.16 | normal |
| 375.9 | 259.5 | 114.5 x 20 | Savings ••8841 | 16 | 400 | #0F2F2A | -0.16 | normal |
| 376.4 | 32 | 53.2 x 19 | Account | 15 | 400 | #6C8079 | -0.16 | normal |
| 424.9 | 32 | 342 x 19.6 | At $120 a month you reach $5,000 around Aug 2028. | 13.5 | 400 | #6C8079 | -0.16 | 19.575 |
| 472.5 | 32 | 342 x 52 | Save | 16 | 500 | #FFFFFF | -0.16 | normal |
| 536.5 | 32 | 342 x 52 | Cancel | 16 | 500 | #0F2F2A | -0.16 | normal |
| 588.5 | 8 | 390 x 41 | Delete goal | 14.5 | 500 | #A8412C | -0.16 | normal |

## Boxes (fills, radii, shadows)

| y | x | w x h | fill | radius | shadow |
|---:|---:|---|---|---|---|
| -52 | -82 | 360 x 360 | radial-gradient(circle, rgba(255, 255, 255, 0.85), rgba(255, 255, 255, 0) 68%) | 180px |  |
| 8 | 8 | 390 x 844 | linear-gradient(170deg, rgb(241, 247, 238) 0%, rgb(228, 239, 226) 45%, rgb(214, 229, 214) 100%) | 0px |  |
| 19 | 140 | 126 x 37 | rgb(0, 0, 0) | 19px |  |
| 72 | 30 | 40 x 40 | rgb(255, 255, 255) | 20px | rgba(15, 47, 42, 0.3) 0px 6px 14px -8px |
| 268 | 122.7 | 450.5 x 520 | linear-gradient(100deg, rgba(255, 255, 255, 0), rgba(255, 255, 255, 0.5)) | 0px |  |
| 839 | 136 | 134 x 5 | rgb(15, 47, 42) | 3px |  |
