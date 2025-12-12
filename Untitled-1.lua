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

__gfx__
00000000005555500055555000555550005555500055555000555550005555500055555000000000005555500055555000555550000000000000000000000000
00000000008888800088888080888880008888808088888080888880008888808088888000555550808888800088888000888880000000000000000000000000
0070070008875750088757500880f7508880f7500880f7500880f7500880f7500880f750008888800885f7508885f85008858850000000000000000000000000
00077000800ffff0800ff9f00000ff900000ff900000ff900000ff908000ff900000ff90088757500005ff900005ff900805f890000000000000000000000000
00077000000088000008888000f8880000f8880000f8880000f8880000f8880000f88800800ff9f000f8880000f8880000f88800000000000000000000000000
007007000008888000f0880f00008800000008000000880000008800000080000000800000f8888f000880000050800000588000000000000000000000000000
0000000000f0850f0000850000550800000085000088050000058000058800000000085000000880000088500058085000580850000000000000000000000000
00000000000800500008005000000800000085000000050000058000000000000000000000000855000000000088000005880808000000000000000000000000
00000000000c0000000c00000000000000000000000000000000000000000000000c00000000000000c000000000000000000000000000000000000000000000
0000000000ccccc000ccccc0000cccc0000cccc0000cccc0000cccc000ccccc0000cccc00c000000000cccc000ccccc0000cccc0000000000000000000000000
0000000000c7575000c75750000cf750000cf750000cf750000cf750000cf750000cf75000ccccc0000cf750000cf85000ccf850000000000000000000000000
0000000000cffff0000ff9f0000cff90000cff90000cff90000cff90000cff90000cff9000c75750000cff90000cff90000cff90000000000000000000000000
000000000000cc00000cccc000fccc0000fccc0000fccc0000fccc0000fccc0000fccc00000ff9f000fccc0000f8c80000f8c800000000000000000000000000
00000000000cccc000f0cc0f0000cc0000000c000000cc000000cc000000c0000000c00000fccccf0056c0000056c0000056c000000000000000000000000000
0000000000f0c50f0000c50000550c000000c50000cc05000005c00005cc000000000c5000000cc0005c6c500058685000580850000000000000000000000000
00000000000c0050000c005000000c000000c500000005000005c000000000000000000000000c55056666000588000005880880000000000000000000000000
00000000008eee0000008000000eee00000eee00000eee00000eee00009eee00008eee00008eee00008eee00008eee00000ee000000000000000000000000000
0000000008eeeee008eeeee0008eeee0088eeee0008eeee0088eeee008eeeee008eeeee008eeeee008eeeee008eeeee0000e5e00000000000000000000000000
000000008e7171ee0e7171e008eeee708eeeee7008eeee708eeeee7008ee17108ee171708eee17108eee17108e86171000861710000000000000000000000000
000000008e8181ee8e8181ee8eeeee10eeeeee108eeeee10eeeeee108ee818108ee18180eeee1810eee51810e8e5888008e58880000000000000000000000000
000000008eeeeeee8eeeeeee889eeee0089eeee0889eeee0889eeee009eeeee08eeeeeee8eeeeee08ee5eee08e558ee088558ee0000000000000000000000000
000000000eeeeee00eeeee9809eeeee009eeeee00eeeeee00eeeeee008eeeee00588ee88098ee8800988e8800988888009888880000000000000000000000000
00000000088e8880088ee88008ee880008eeee00009eee0008988000888eee800888e88808885888088858880888588888885888000000000000000000000000
00000000888058888880588808808880088088000008850008888800088008000880088000888088005886888858868888588688000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb00bbbbbbbbbbbb00000aa000000000000000000000000000000000000000000000000000000000000000000000000000
bb3bbbbbbbbb3b3b3bbb3b3bbb3b3b3b0bb4444443333bb000a7aa00000000000000000000000000000000000000000000000000000000000000000000000000
334333b33333334333333343333b3343bb344444444433b00a777aa0000000000000000000000000000000000000000000000000000000000000000000000000
34444334344343444443434444434344bb3444444644443ba777aaaa000000000000000000000000000000000000000000000000000000000000000000000000
34444444444444444444444444444454b3444f444444443baa7aaaaa000000000000000000000000000000000000000000000000000000000000000000000000
44444944454544444945444449454444b34f44444544443b0aaaaaa0000000000000000000000000000000000000000000000000000000000000000000000000
49454444444444a4444444a444444644334444444449443b00aaaa00000000000000000000000000000000000000000000000000000000000000000000000000
444444444444444444444444444444443444449444444433000aa000000000000000000000000000000000000000000000000000000000000000000000000000
4444444444444454444444444444444400cccccccccccc00cccccccccccccccccccccccc00000000000000000000000000000000000000000000000000000000
444444444644444446444444444444440cccccccccccccc0cccccc7ccccccccccdcccccc00000000000000000000000000000000000000000000000000000000
44444544444444444444444444444464ccc5cccccccccc7cccc5cccccccccc7ccccccccc00000000000000000000000000000000000000000000000000000000
49444444444488444444464445449444cccccccccc5ccccccccccccccc5cccccccccc5cc00000000000000000000000000000000000000000000000000000000
444444444448e8444444444444444444ccccccccccccccccccccc7ccccccccccceeccccc00000000000000000000000000000000000000000000000000000000
44444644444884444454444444444494c7ccccccccccc5ccc7cccccccdccc5ccce9ecccc00000000000000000000000000000000000000000000000000000000
44444444494444444444444444464444cccc7ccccccccccccccccccccccccccccceec7cc00000000000000000000000000000000000000000000000000000000
44444444444444444444444444444444cccccccccccccccccccccccccccccccccccccccc00000000000000000000000000000000000000000000000000000000
9999999999999999ddddddddddddddddcccccccccccccccc00cccc00cccccccc0000000000000000000000000000000000000000000000000000000000000000
aa9aaa9aaa9aaa9aeedeeedeeedeeedeccc5cccccccccc7c0ccccc70cdcccccc0000000000000000000000000000000000000000000000000000000000000000
a9aaa9aaa9aaaa9aedeeeedeedeeedeecccccc7cccccccccccc5cccccccccccc0000000000000000000000000000000000000000000000000000000000000000
9999999999999999ddddddddddddddddcc5ccccccc5ccccccccccccccc5cc77c0000000000000000000000000000000000000000000000000000000000000000
aaa9a9aaaaa9aa9aeeedeedeeeededeeccccccccccccccccccccc7cccccc7e7c0000000000000000000000000000000000000000000000000000000000000000
aa9aa9aaaa9aa9aaeedeedeeeedeedeecccccccccccc5cccc7cccccccccc77cc0000000000000000000000000000000000000000000000000000000000000000
a9aaa9aaa9aa9aaaedeedeeeedeeedee0cccccccccccccc0cccccccccccccccc0000000000000000000000000000000000000000000000000000000000000000
9999999999999999dddddddddddddddd00cccccccccccc000cccccc0cccccccc0000000000000000000000000000000000000000000000000000000000000000
009aa900009aa90000deed0000deed00000060000566660004444440000000000000000000000000000000000000000000000000000000000000000000000000
009aa900009aa90000deed0000deed00000060000566660041919114000000000000000000000000000000000000000000000000000000000000000000000000
0099a900009aa90000deed0000deed00000060000056600049999994000000000000000000000000000000000000000000000000000000000000000000000000
009aa9000099990000dded0000dedd00000060000056600041191914000000000000000000000000000000000000000000000000000000000000000000000000
009aa900009aa90000deed0000deed00000566000056600049999994000000000000000000000000000000000000000000000000000000000000000000000000
009a9900009aa90000deed0000deed00000566000006000004444440000000000000000000000000000000000000000000000000000000000000000000000000
009aa900009aa90000dedd0000deed00000566600006000000044000000000000000000000000000000000000000000000000000000000000000000000000000
009aa900009aa90000deed0000deed00005666600006000000044000000000000000000000000000000000000000000000000000000000000000000000000000
__gff__
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000003030303030320000000000000000000030303030303030303000000000000000101010103030303000000000000000000000000040810000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000056560000000000000000000000000000757575757575757575757575757575000000000000000000000000000000000000000075757575757500000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000056560000000000000000000000000000000000000000000000000000000000000000000000000000000000000000626200000000000000000000000000000000460000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000057570000000000000000000000000000000000000000000000000000000000000000000000000000000000000000727200000062626262626200000000000000620000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000057580000000000000000000000000000000000000000005456550000000000000054565500000000000000000000626200000073545857557200740000000000000000
0000000000000000000000000000000000000000000000000000000000000076000000000000000000000000000000747400740074007400740000000056560000000000000000000000000000626262626200006456650054565755000064566500000000000000000000727200000072757575757200620000000000000000
0000000000000000000000000000000000000000000000000000000000000044000000000000000000000000005456586757565756575657550000000057560000000000000000000000000062620000720000000000000064565665000000000000000000000000000000626200000072000000007300730000000000000062
0000000000000000000000000000000000000000000000000000000000004453000000006200000000000000006456576500000000006467650000760056570000000000000000000000006262006161606160000000000000000000000000000000000000000000000000727200000060606060606000730000000000000073
0000000000000000000000000000000000000000005456575500000000445353000000007200000000000000007575757500000000000075000054550056570000000000000000000000626200007100720071000000000000000000000000760000000000000000000000626200000070547474557000730000000000000073
0000000000000000000000000000000000000000005667566500000044535353000000006262620000000000000000000000000000000000000057650056560000000000000000000062620000007000720070000000000000000000444500444500000000000000000000727200000070645757657000730000000000630073
0000006061600000000000000000000000000000007575750000004453535353000000007272730000626200000000000000000000000000000075750067570000000000000000006262000000007000730070000000000000000000505000525300000000000000000000626200000070000000007000730000000000720073
0000007071700000000000000000000000000000000000000000445353535353000000007273720000727200000000000000000000000000000000000058650000000000000000626200000000007100720070000000000000000000505200535300000000000000000000727200000071000000007000730000000000730073
0000007071700000000000000000000000000000000000000044535353525251000000006262620000606000006060606060606060600000000000000075750000000000000062620000000000007000730070006262006262000000525200535200000000000000000000626200000070000000007100720000000000730073
0000004443450061610000000000000000000000000000004453535353525253000000007272730000707000007070700000007070700000000000000000000000000000006262000000000000007100720070007272007373000000525075535200000000000000000000727200000070000000007000720000000000720073
0000445152524571710000760000000076000000000000445051525252525253000062627273730000707000007070700000007070700000000000000000000000000000626200000000000000007100730070007372007373000000505000535300000000000000000000626200000071000000007000730000000000730073
4040535252535340414043404240424042424174744143505052535353525353000072727272730000707000007070700000007070700000444345000044450000000062620000000000000000007000720070007272007372000000000000000000000000000076000000727200000071000000007000730000000000720073
5050505352535153505050535353505050535153525353535253535352525353747444454443457474444574744442457474744442457474525251747452507474744442437474747474747474444574417444414343434343434343434343424242424242424343434343434343424242424343434343424242424242434342
__sfx__
1d020000134221442217422194221c4211f4212342126421004000040000400004000040000400004000040000400004000040000400004000040000400004000040000400004000040000400004000040000400
69160000145500c550035500055003500035000350003500035000350003500035000350003500035000350003500035000350003500035000350003500035000350003500035000350003500035000350003500
401200000a5500b5500c5500c5500d5500d5500d5500e5500c5500f5501055011550165501455002500165501a5501d5502155027550295502e5502e550035000350003500035000350003500035000350000000
411200000250002500025000250002500025000250002500025000250002500025000250002500025000250002500025000350003500035000350003500035000350003500035000350003500035000350003500
871200000350003500035000350003500035000350003500035000350003500035000350003500035000350003500035000350003500015000150001500015000150001500085000850008500085000850008500
091200000e7000e7000f700117000e7000c7001170010700107001070010700107001070010700107001070010700107001070010700107000e700107001070010700107001070010700157000e7000e7000c700
9d1200003050030500305003050030500305003050030500305003050030500305003350035500355003550035500355003550033500335003050030500305002e5002e5002e5002e50030500305003050030500
4d1200003050030500305003050030500305003050030500305003050030500305003350035500355003550035500355003550033500335003050030500305002e5002e5002e5002e50037500375003750037500
c71200002460000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
7d1200003052030520305203052030520305203052030520305203052030520305203352035520355203552035520355203552033520335203052030520305202e5202e5202e5202e5201a5221b522105220f522
__music__
01 41434545
00 41424344
00 41414644
00 41444144
00 41414548
00 41444548
00 41414647
00 41414344
02 41424444
