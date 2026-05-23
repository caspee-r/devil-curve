-- luacheck: globals love a b width height cell_width cell_height x_min x_max y_min y_max
require 'simple-slider'

function love.load()
	width = 1000
	height = 700
	cell_width = 10
	cell_height = 10
	x_min = -3
	x_max = 3
	y_min = -3
	y_max = 3
	a = 1
	b = 0.8
	love.window.setMode(width, height, {
							resizable = false,
							vsync = true,
							fullscreen = false
	})
	aSlider = newSlider(width/2,20, width*1/6, a, 0.5, 3, function (v) a = v end)
	bSlider = newSlider(width/2,20+25, width*1/6, b, 0.5, 3, function (v) b = v end)
end

local function translate(xy, hw, min, max)
	return min + (xy / hw) * (max - min)
end

local function rotate90_cw(x, y)
    return y, -x
end

local function devil_curve_fn(x, y)
	x, y = rotate90_cw(x, y)
	return y^4 - a^2*y^2 - x^4 + b^2*x^2
end

local function get_midpoint(a, b)
	return a + (b-a)*0.5
end

local function lerp_edge(a, b, val1, val2)
	if math.abs(val2 - val1) < 1e-9 then
		return a
	end
	local t = -val1 / (val2 - val1)
	return a + t * (b - a)
end

local function draw_contour(index, a, b, c, d)
	local px, py, qx, qy = 0, 0, 0, 0
	if     index == 1 or index == 14 then
		py = lerp_edge(a.y, d.y, a.value, d.value)
		px = a.x
		qx = lerp_edge(d.x, c.x, d.value, c.value)
		qy = d.y
	elseif index == 2 or index == 13 then
		py = lerp_edge(b.y, c.y, b.value, c.value)
		px = b.x
		qx = lerp_edge(d.x, c.x, d.value, c.value)
		qy = d.y
	elseif index == 3 or index == 12 then
		py = lerp_edge(a.y, d.y, a.value, d.value)
		px = a.x
		qy = lerp_edge(b.y, c.y, b.value, c.value)
		qx = b.x
	elseif index == 4 or index == 11 then
		py = a.y
		px = lerp_edge(a.x, b.x, a.value, b.value)
		qy = lerp_edge(b.y, c.y, b.value, c.value)
		qx = b.x
	elseif index == 6 or index == 9 then
		px = lerp_edge(a.x, b.x, a.value, b.value)
		py = a.y
		qx = lerp_edge(d.x, c.x, d.value, c.value)
		qy = d.y
	elseif index == 7 or index == 8 then
		px = lerp_edge(a.x, b.x, a.value, b.value)
		py = a.y
		qx = a.x
		qy = lerp_edge(a.y, d.y, a.value, d.value)
	elseif index == 5 then
		px = lerp_edge(a.x, b.x, a.value, b.value)
		py = a.y
		qx = a.x
		qy = lerp_edge(a.y, d.y, a.value, d.value)
		local py2 = lerp_edge(b.y, c.y, b.value, c.value)
		local px2 = b.x
		local qx2 = lerp_edge(d.x, c.x, d.value, c.value)
		local qy2 = d.y
		love.graphics.line(px2, py2, qx2, qy2)

	elseif index == 10 then
		py = a.y
		px = lerp_edge(a.x, b.x, a.value, b.value)
		qy = lerp_edge(b.y, c.y, b.value, c.value)
		qx = b.x
		local py2 = lerp_edge(a.y, d.y, a.value, d.value)
		local px2 = a.x
		local qx2 = lerp_edge(a.x, b.x, a.value, b.value)
		local qy2 = a.y
		love.graphics.line(px2, py2, qx2, qy2)
	end
	love.graphics.line(px, py, qx, qy)
end

function love.draw()
	love.graphics.setColor(1,0,0)
	love.graphics.print("a", aSlider.x - aSlider.length + 55, aSlider.y - 12, 0 , 1.5, 1.5)
	aSlider:draw()
	love.graphics.print(a, aSlider.x + aSlider.length - 55, aSlider.y - 8, 0 , 1.2, 1.2)

	love.graphics.print("b", bSlider.x - bSlider.length + 55, bSlider.y - 12, 0 , 1.5, 1.5)
	aSlider:draw()
	love.graphics.print(b, bSlider.x + bSlider.length - 55, bSlider.y - 8, 0 , 1.2, 1.2)
	bSlider:draw()

	love.graphics.setColor(1,0,0)
	for y = 0, height, cell_height do
		for x = 0, width, cell_width do
			love.graphics.setColor(0,1,0)
			local top_left     = {x = x, y = y}
			local top_right    = {x = x+cell_width, y = y}
			local bottom_right = {x = x+cell_width, y = y+cell_height}
			local bottom_left  = {x = x, y = y+cell_height}
			top_left.value = devil_curve_fn(translate(top_left.x, width, x_min, x_max),
											translate(top_left.y, height, y_min, y_max))
			top_right.value = devil_curve_fn(translate(top_right.x, width, x_min, x_max),
											 translate(top_right.y, height, y_min, y_max))
			bottom_right.value = devil_curve_fn(translate(bottom_right.x, width, x_min, x_max),
												translate(bottom_right.y, height, y_min, y_max))
			bottom_left.value  = devil_curve_fn(translate(bottom_left.x, width, x_min, x_max),
												translate(bottom_left.y, height, y_min, y_max))
			local a = top_left.value <= 0  and 1 or 0
			local b = top_right.value <= 0 and 1 or 0
			local c = bottom_right.value <= 0 and 1 or 0
			local d = bottom_left.value <= 0 and 1 or 0
			local cantour_index = (bit.lshift(a, 3)) + (bit.lshift(b, 2)) + (bit.lshift(c, 1)) + d
			if cantour_index ~= 0 and cantour_index ~= 15 then
				draw_contour(cantour_index, top_left, top_right, bottom_right, bottom_left)
			end
		end
	end
end

function love.update(dt)
	aSlider:update()
	bSlider:update()
end
