pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--variables

function _init()
	default_player={
		name="default",
		sp=1,
		x=59,
		y=59,
		w=8,
		h=8,
		flp=false,
		dx=0,
		dy=0,
		max_dx=2,
		max_dy=3,
		acc=0.5,
		boost=3,
		anim=0,
		running=false,
		jumping=false,
		falling=false,
		sliding=false,
		landed=false,
		died_timer=nil,
		fall_distance = 0,
		sprite_offset = 0,
		dying=false
	}
	player1={
		name="player1",
		sp=1,
		x=59,
		y=59,
		w=8,
		h=8,
		flp=false,
		dx=0,
		dy=0,
		max_dx=2,
		max_dy=3,
		acc=0.5,
		boost=3,
		anim=0,
		running=false,
		jumping=false,
		falling=false,
		sliding=false,
		landed=false,
		died_timer=nil,
		fall_distance = 0,
		sprite_offset = 0,
		dying=false
	}

	player2={
		name="player2",
		sp=16,
		x=59,
		y=59,
		w=8,
		h=8,
		flp=false,
		dx=0,
		dy=0,
		max_dx=2,
		max_dy=3,
		acc=0.6,
		boost=3.5,
		anim=0,
		running=false,
		jumping=false,
		falling=false,
		sliding=false,
		landed=false,
		died_timer=nil,
		fall_distance = 0,
		sprite_offset = 16,
		dying=false
	}
	kirby={
		name="kirby",
		sp=32,
		x=59,
		y=59,
		w=8,
		h=8,
		flp=false,
		dx=0,
		dy=0,
		max_dx=2,
		max_dy=3,
		acc=0.6,
		boost=3.5,
		anim=0,
		running=false,
		jumping=false,
		falling=false,
		sliding=false,
		landed=false,
		died_timer=nil,
		fall_distance=0,
		sprite_offset = 32,
		dying=false
	}

	--sign text coords/messages/state--
	valid_signs = {
  ["11,13"] = { msg="welcome to\nmy first\ngame!", pop_timer=nil, done=false, touching=false },
  ["16,13"] = { msg="you'll have to\navoid spikes", pop_timer=nil, done=false, touching=false },
  ["31,4"]  = { msg="you picked\n", pop_timer=nil, done=false, touching=false },
  ["95,7"]  = { msg="spikes dont\ntrigger from\nabove", pop_timer=nil, done=false, touching=false },
  ["59,6"]  = { msg="how'd you\nget up\nhere?!?!", pop_timer=nil, done=false, touching=false },
  ["103,14"] = { msg="the time is:\n", pop_timer=nil, done=false, touching=false }
}

win_sign = { pop_timer=nil, done=false }

	selected_template = player1
	jump_released = true
	jump_buffer = 0
	jump_buffer_time = 3
	gravity=0.3
	friction=0.85
	goal_touched=false
	goal_sfx_played=true
	win_timer=0

	--simple camera
	cam_x=0

	--map limits
	map_start=0
	map_end=1024

	--player prompt
	player_prompt=true

	----------test---------
	x1r=0 y1r=0 x2r=0 y2r=0
	collide_l="no"
	collide_r="no"
	collide_u="no"
	collide_d="no"
	collide_s="no"
	-----------------------
end
-->8
--update and draw
function _update()
	if player_prompt then
		handle_player()
	else
		if active_player then
			player_update(active_player)
			player_animate(active_player)

			--simple camera following the player
			cam_x = active_player.x - 64 + (active_player.w \ 2)
			if cam_x < map_start then
				cam_x = map_start
			end
			if cam_x > map_end - 128 then
				cam_x = map_end - 128
			end
			camera(cam_x, 0)

			-- check goal once per frame
			goal_touched = get_goal(active_player)

			if goal_touched then
				-- stop player movement when goal touched
				win_timer += 1
				if win_timer > 168 then
					player_prompt = true
					win_timer = 0
				end
			else
				win_timer = 0 -- reset timer if player moves off goal tile
			end
		end
	end
end

function _draw()
	cls()
	if player_prompt then
		camera(0,0) -- reset camera
		local msg = "which player? ❎ or 🅾️ or ⬆️?"
		print(msg, 5,61,7)
	else
		camera(cam_x,0)
		cls()
		map(0,0)

		--always draw player
		spr(active_player.sp,active_player.x,active_player.y,1,1,active_player.flp)

		if goal_touched then
			local win_msg = "congratulations!\nyou win"
			draw_sign(win_msg, active_player.x, active_player.y, 3, true, { pop_timer=0, done=true })
		else

			--check for sign messages if goal not triggered

			local touched_sign_key, sign = get_touched_sign(active_player)
			if touched_sign_key and sign then
				local base_msg = sign.msg
				local full_msg = base_msg

				if touched_sign_key == "31,4" then
						full_msg = base_msg .. active_player.name .. "!\nnice"
				elseif touched_sign_key == "103,14" then
					local hours = stat(93)
					local display_hour = (hours == 0) and 12 or (hours > 12 and hours - 12 or hours)
					local suffix = (hours < 12) and "am" or "pm"
					local hours_str = tostr(display_hour)
					local minutes = stat(94)
					local minutes_str = (minutes < 10) and ("0"..tostr(minutes)) or tostr(minutes)
					full_msg = base_msg .. hours_str..":"..minutes_str..suffix
				end

				-- edge detect: new touch resets animation
 				if not sign.touching then
    				sign.pop_timer = 0
    				sign.done = false
  				end
  				sign.touching = true

  				draw_sign(full_msg, active_player.x, active_player.y, 10, nil, sign)
			else
				  -- clear touching on all signs (or just the last one)
  				for _, s in pairs(valid_signs) do
    			s.touching = false
				end
			end
		end

	------test------------------
	--(x1r, y1r, x2r, y2r, 7 )
	--print("⬅️= "..collide_l, active_player.x, active_player.y-10, 7 )
	--print("➡️= "..collide_r, active_player.x, active_player.y-16, 7 )
	--print("⬆️= "..collide_u, active_player.x, active_player.y-22, 7 )
	--print("⬇️= "..collide_d, active_player.x, active_player.y-28, 7 )
	--print("y=    "..active_player.y, active_player.x, active_player.y-34, 7 )
	--print("y+h=  "..(active_player.y + active_player.h), active_player.x, active_player.y-40, 7 )
	--print("sp= "..active_player.sp, active_player.x, active_player.y-46, 7 )
	--print("falldist= "..active_player.fall_distance, active_player.x, active_player.y-52, 7 )
	--print("time= "..time(),active_player.x, active_player.y-58, 7)
	--print("side spike= "..collide_s, active_player.x, active_player.y-65, 7)
	--print("goal_touched: "..tostr(goal_touched), active_player.x, active_player.y-74, 7)
	----------------------------
	end
end

function handle_player()
	cls()
	if btn(❎) then
		selected_template = player1
		active_player = clone_player(selected_template)
		player_prompt = false
		goal_touched = false
		gold_sfx_played = false
	elseif btn(🅾️) then
		selected_template = player2
		active_player = clone_player(selected_template)
		player_prompt = false
		goal_touched = false
		gold_sfx_played = false
	elseif btn(2) then
		selected_template = kirby
		active_player = clone_player(selected_template)
		player_prompt = false
		goal_touched = false
		gold_sfx_played = false
	end

end

function clone_player(source)
	local result = {}
	for k, v in pairs(source) do
		result[k] = v
	end
	return result
end

function get_touched_sign(obj)
	if not obj then
	return nil
	end

	-- use player's middle height for detection
	local cx = obj.x + obj.w \ 2
	local cy = obj.y + obj.h \ 2  -- middle height, not feet

	local tx = cx \ 8
	local ty = cy \ 8

	local tile = mget(tx, ty)
	if tile == 118 and fget(tile, 4) then
		local key = tx..","..ty
		local sign = valid_signs[key]
		if sign then
			return key, sign
		end
	end

	return nil
end


function get_goal(obj)
	if not obj then
	return nil
	end

	-- use player's middle height for detection
	local cx = obj.x + obj.w \ 2
	local cy = obj.y + obj.h \ 2  -- middle height, not feet

	local tx = cx \ 8
	local ty = cy \ 8

	local tile = mget(tx, ty)
	if tile == 70 and fget(tile, 5) then
		return true
	end

	return nil
end

--draw a sign
function draw_sign(msg, px, py, col, below, sign)
  local pad = 3 -- margin padding
  local lines = split(msg, "\n")
  local max_w = 0

  -- find the widest line
  for line in all(lines) do
    local w = #line * 4 -- each character is 4px wide in print()
    if w > max_w then
      max_w = w
    end
  end

  local box_w = max_w + pad * 2
  local box_h = #lines * 6 + pad * 2 -- 6px per line (8 if using spacing)

	-- adjust px to stay within screen bounds (cam_x to cam_x+128)
	local scr_min = cam_x + 4
	local scr_max = cam_x + 124

	if px - box_w\2 < scr_min then
		px = scr_min + box_w\2
	elseif px + box_w\2 > scr_max then
		px = scr_max - box_w\2
	end

	local half = flr(box_w/2)
  local x1 = px - half
	local x2 = x1 + box_w
	x1 += 2
	x2 += 2

	local y1, y2
	if below then
		y1 = py + 14
		y2 = y1 + box_h
	else
		y2 = py - 6
		y1 = y2 - box_h
	end

	-- init per-sign state
	if sign.pop_timer == nil then
    	sign.pop_timer = 0
    	sign.done = false
  	end

	-- animation

	if not sign.done then
  	if sign.pop_timer < 2 then
    	-- tiny box just above the player (start point)
    	local tiny_w = 8
    	local tiny_h = 4
    	-- assume px, py passed in are player coords; center over sign horizontally
    	local start_cx = (x1 + x2) / 2
    	-- place just above player: use py from caller as player's y (you can pass it in or capture it)
    	-- here we approximate player's top by y1 - something; if you have player y, use that instead
    	local y_above_player = py - 8  -- adjust if needed based on player height
    	local x1o = flr(start_cx - tiny_w / 2)
    	local x2o = flr(start_cx + tiny_w / 2)
    	local y1o = y_above_player - tiny_h
    	local y2o = y_above_player
    	rect(x1o, y1o, x2o, y2o, 7)
  	elseif sign.pop_timer < 12 then
    	-- interpolate from above-player tiny box into full sign outline
    	local t = (sign.pop_timer - 2) / 10 -- 0..1
    	-- full box center/size
    	local full_cx = (x1 + x2) / 2
    	local full_cy = (y1 + y2) / 2
    	local full_w = x2 - x1
    	local full_h = y2 - y1

    	-- start box: tiny above player
    	local start_w = 8
    	local start_h = 4
    	local start_cx = full_cx
    	local start_cy = (py - 8) - (start_h / 2)  -- centered vertically at the tiny box above player

    	-- lerp(linear interpolation) width/height and center
    	local cur_w = start_w + (full_w - start_w) * t
    	local cur_h = start_h + (full_h - start_h) * t
    	local cur_cx = start_cx + (full_cx - start_cx) * t
    	local cur_cy = start_cy + (full_cy - start_cy) * t

    	local x1o = flr(cur_cx - cur_w / 2)
    	local x2o = flr(cur_cx + cur_w / 2)
    	local y1o = flr(cur_cy - cur_h / 2)
    	local y2o = flr(cur_cy + cur_h / 2)
    	rect(x1o, y1o, x2o, y2o, 7)
  	elseif sign.pop_timer < 22 then
    	-- full outline held
    	rect(x1, y1, x2, y2, 7)
  	else
    	-- final filled sign + text
    	rectfill(x1, y1, x2, y2, col)
    	local text_y = y1 + pad
    	for line in all(lines) do
      	print(line, x1 + pad, text_y, 1)
      	text_y += 6
    	end
    	sign.done = true
    	return
  	end

  	sign.pop_timer += 3
	else
  	-- persistent final state
  	rectfill(x1, y1, x2, y2, col)
  	local text_y = y1 + pad
  	for line in all(lines) do
    	print(line, x1 + pad, text_y, 1)
    	text_y += 6
  	end
	end
end

-->8
--collisions

function collide_map(obj,aim,flag)
	--obj = table needs x,y,w,h
	--aim = left,right,up,down

	local x=obj.x local y=obj.y
	local w=obj.w local h=obj.h

	local x1=0 local y1=0
	local x2=0 local y2=0

	if aim=="left" then
		x1=x-1 y1=y
		x2=x   y2=y+h-1

	elseif aim=="right" then
		x1=x+w-1     y1=y
		x2=x+w       y2=y+h-1

	elseif aim=="up" then
		x1=x+2   y1=y-1
		x2=x+w-3 y2=y

	elseif aim=="down" then
	  x1=x+2   y1=y+h
	  x2=x+w-3 y2=y+h
	end


	-------test------
	x1r=x1  y1r=y1
	x2r=x2  y2r=y2
	-----------------


	--pixels to tiles
	x1 \= 8
	y1 \= 8
	x2 \= 8
	y2 \= 8

	local checks = {
		{x1,y1},
		{x1,y2},
		{x2,y1},
		{x2,y2},
	}

	for _, pos in ipairs(checks) do
		local tx, ty = pos[1], pos[2]
		local tile = mget(tx, ty)
		if fget(tile, flag) then
			return true, tx, ty
		end
	end

	return false
end
-->8
--player

function player_update(player)
	collide_d = "no"
	collide_u = "no"
	collide_l = "no"
	collide_r = "no"

	if goal_touched then
		-- freeze all movement & input while on goal
		if not gold_sfx_played then
			sfx(2)
			gold_sfx_played = true
		end
		player.dx = 0
		player.dy = 0
		player.running = false
		player.jumping = false
		player.falling = false
    player.sliding = false
    return  -- skip rest of update
	end

	-- early death check: don't update physics if dying
	if player.dying then
		if not player.died_sfx_played then
			sfx(1)
			player.died_sfx_played=true
		end
		player.dx = 0
		player.dy = 0
		player.running = false
		player.sliding = false
		player.jumping = false
		player.falling = false
		return
	end

	if player.falling then
		player.fall_distance += player.dy
	else
		player.fall_distance = 0
	end

	--physics
	player.dy+=gravity
	player.dx*=friction

	--controls
	if btn(⬅️) then
		player.dx-=player.acc
		player.running=true
		player.flp=true
	end
	if btn(➡️) then
		player.dx+=player.acc
		player.running=true
		player.flp=false
	end

	--slide
	if player.running
	and not btn(⬅️)
	and not btn(➡️)
	and not player.falling
	and not player.jumping then
		player.running=false
		player.sliding=true
	end

	--check collision up and down
	if player.dy>0 then
		player.falling=true
		player.landed=false
		player.jumping=false

		if collide_map(player,"down",0 ) then
			player.landed=true
			player.falling=false
			player.dy=0
			player.y-=(player.y+player.h+1)%8-1

			-----test---------
			collide_d="yes"
			------------------
        elseif collide_map(player,"down", 2 ) then
			if player.falling and player.fall_distance >= 6 then
				player.landed=false
				player.dying=true
				return
			end
		end

	elseif player.dy<0 then
		player.jumping=true
		if collide_map(player,"up", 1 ) then
			player.dy=0

			-----test---------
			collide_u="yes"
			------------------
		end

		local hit, tx, ty = collide_map(player, "up", 3)
		if hit then
			--calculate spike center in pixels
			local spike_cx = tx * 8 + 4
			local player_cx = player.x + player.w/2

			local margin = 7 --tweak this to adjust "allowed horizontal range"
			if abs(player_cx - spike_cx) < margin then
				player.dy=0
				player.dying=true
			end
			return
		end
	end

	--check collision left and right
	if player.dx<0 then
		--move left
		if collide_map(player,"left", 1 ) then
			player.dx=0
			-----test---------
			collide_l="yes"
			------------------
		elseif collide_map(player,"left", 4 ) then
			-----test---------
			collide_l="sign"
			------------------

		--check for spikes on from the sides
		else
			check_side_spike(player)
		end


	elseif player.dx>0 then
		if collide_map(player,"right", 1 ) then
			player.dx=0
			-----test---------
			collide_r="yes"
			------------------
		elseif collide_map(player,"right", 4 ) then
			-----test---------
			collide_r="sign"
			------------------
		else
			check_side_spike(player)
        end


	end

	--jump logic (buffered jump)
	if not btn(❎) then
		jump_released=true
	end

	if btnp(❎) and jump_released then
		jump_buffer = jump_buffer_time
		jump_released = false
	end

	--apply jump if conditions met
	if player.landed and jump_buffer > 0 then
  	sfx(0)
  	player.dy -= player.boost
    player.landed = false
    jump_buffer = 0
  end

	--count down buffer
	if jump_buffer > 0 then
		jump_buffer -= 1
	end

	--stop sliding
	if player.sliding then
		if abs(player.dx)<.2
		or player.running then
			player.dx=0
			player.sliding=false
		end
	end

	player.x+=player.dx
	player.y+=player.dy

	--limit player to map
	if player.x<map_start then
		player.x=map_start
	end
	if player.x>map_end-player.w then
		player.x=map_end-player.w
	end
end

function player_animate(player)
	--check for state transition
	if player.died_timer and time() - player.died_timer > 0.5 then
		active_player = clone_player(selected_template)
		player_prompt = true
		player.died_timer = nil
		return
	end

	if player.jumping then
		player.sp=7+player.sprite_offset
	elseif player.falling then
		player.sp=8+player.sprite_offset
	elseif player.sliding then
		player.sp=9+player.sprite_offset
	elseif player.running then
		if time()-player.anim>.1 then
			player.anim=time()
			player.sp+=1
			if player.sp>6+player.sprite_offset then
				player.sp=3+player.sprite_offset
			end
		end
	elseif player.dying then
		if time()-player.anim>.22 then
			player.anim=time()

			if player.sp<10+player.sprite_offset then
				player.sp=10+player.sprite_offset
			elseif player.sp<13+player.sprite_offset then
			 	player.sp +=1
			elseif player.sp==13+player.sprite_offset then
				if not player.died_timer then
					player.died_timer = time()
				end
			end
		end

	else --player idle
		if time()-player.anim>.3 then
			player.anim=time()
			player.sp+=1
			if player.sp>2+player.sprite_offset then
				player.sp=1+player.sprite_offset
			end
		end
	end
end

function check_side_spike(obj)

	-- use player's middle height for detection
	local cx = obj.x + obj.w \ 2
	local cy = obj.y + obj.h \ 2  -- middle height, not feet

	local tx = cx \ 8
	local ty = cy \ 8

	local tile = mget(tx, ty)
	if fget(tile, 2) or fget(tile, 3) then
		collide_s="yes"
		active_player.dying=true
		return true
	end
	collide_s="no"
	return false
end
