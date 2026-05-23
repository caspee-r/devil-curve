# Devil Curve Visualization (Marching Squares)

![demo](input.gif)

## Overview

This project visualizes an implicit curve known as the **Devil Curve** using the **Marching Squares** algorithm.

It evaluates a mathematical function over a 2D grid and extracts contour lines where the function equals zero.

---

## Devil Curve

The curve is defined by the implicit equation:

F(x, y) = y^4 - a^2 y^2 - x^4 + b^2 x^2

It is a quartic algebraic curve that produces symmetric lobes depending on parameters `a` and `b`.

### Parameters

- `a` controls vertical stretching (y-axis behavior)
- `b` controls horizontal stretching (x-axis behavior)

Changing these values alters the shape significantly:
- `a > b` → vertically stretched curve
- `b > a` → horizontally stretched curve
- `a ≈ b` → symmetric shape

The contour is drawn at:
F(x, y) = 0

---

## Marching Squares

Marching Squares is a grid-based algorithm used to extract contour lines from scalar fields.

### How it works:

1. The space is divided into a grid of cells.
2. Each corner of a cell is evaluated using the function F(x, y).
3. Each corner is classified as:
   - inside (F < 0)
   - outside (F > 0)
4. A 4-bit index is generated per cell.
5. A lookup table determines how to draw line segments inside each cell.
6. Linear interpolation is used to find exact crossing points on edges.

---

## Linear Interpolation

To find contour intersections:

t = (0 - fA) / (fB - fA)

Then:
P = A + t(B - A)

This ensures smooth contour lines instead of blocky edges.

---

## Controls

Use the sliders to modify `a` and `b` to explore different shapes of the Devil Curve.

---

## Requirements

- Lua
- LÖVE2D (love2d.org)

---

## Output

The system renders animated contour lines in real time using grid sampling and interpolation.

---

## License

Free to use for learning and experimentation.
