import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"
import "CoreLibs/animation"
import "CoreLibs/animator"
import "Explosion"
import "playdate-curve"

local gfx <const> = playdate.graphics
local snd <const> = playdate.sound
local geo <const> = playdate.geometry
-- local Animator = playdate.graphics.animator -- TODO: Check if this value is needed

-- Firework variables
local fireworkSprite = nil
local fireworkImage = gfx.image.new("images/defaultFirework")
local fireworkImageTable = gfx.imagetable.new("images/firework") 
local fireworkPoint = geo.point.new(math.random(55, 345), math.random(55, 185))
local fireworkAnimationLoop
local frameTime = 200 
local numFireworks = math.random(1, 6)

-- Explosion variables
local explosionSprite = nil 
local explosionPoint = geo.point.new(0, 240)

-- Arc variables
-- This arc animator code comes from the animator.lua code
-- local arc = geo.arc.new(120, 40, 30, -95, 100)
-- https://sdk.play.date/2.7.5/Inside%20Playdate.html#C-geometry.arc
local arc = geo.arc.new(120, 235, 60, 90, 25)
-- local arcAnimator = gfx.animator.new(10000, arc, playdate.easingFunctions.linear, 2000)
local arcAnimator = gfx.animator.new(2000, arc, playdate.easingFunctions.outQuart) -- outQuart and outCubic look good
-- arcAnimator.repeatCount = 2
-- arcAnimator.reverses = true

local lineSegment = geo.lineSegment.new(170, 10, 300, 50)
local lsAnim = gfx.animator.new(10000, lineSegment, playdate.easingFunctions.linear, 2000)


-- Play the background music MIDI 
function playSouthernCross()
    
    local synthPlayer = snd.synth.new(snd.kWaveTriangle) -- kWaveSquare
    local southernCross = snd.sequence.new('sounds/southern-cross.mid')
    assert(southernCross)
    
    local track1 = southernCross:getTrackAtIndex(1)
    local track2 = southernCross:getTrackAtIndex(2)
    local track3 = southernCross:getTrackAtIndex(3)
    local track4 = southernCross:getTrackAtIndex(4)
    local track5 = southernCross:getTrackAtIndex(5)
    local track6 = southernCross:getTrackAtIndex(6)
    local track7 = southernCross:getTrackAtIndex(7)
    local track8 = southernCross:getTrackAtIndex(8)
    local track9 = southernCross:getTrackAtIndex(9)
    
    -- Lower the volume, the default level distorts the audio even at a low setting
    synthPlayer:setVolume(0.5)
    
    track1:setInstrument(synthPlayer:copy())
    track2:setInstrument(synthPlayer:copy())
    track3:setInstrument(synthPlayer:copy())
    track4:setInstrument(synthPlayer:copy())
    track5:setInstrument(synthPlayer:copy())
    track6:setInstrument(synthPlayer:copy())
    track7:setInstrument(synthPlayer:copy())
    track8:setInstrument(synthPlayer:copy())
    track9:setInstrument(synthPlayer:copy())
    
    southernCross:setTrackAtIndex(1, track1)
    southernCross:setTrackAtIndex(2, track2)
    southernCross:setTrackAtIndex(3, track3)
    southernCross:setTrackAtIndex(4, track4)
    southernCross:setTrackAtIndex(5, track5)
    southernCross:setTrackAtIndex(6, track6)
    southernCross:setTrackAtIndex(7, track7)
    southernCross:setTrackAtIndex(8, track8)
    southernCross:setTrackAtIndex(9, track9)
    
    southernCross:play()
end

function gameSetup()
    
    -- The Playdate dev docs recommend this to seed the random number generator
    -- https://sdk.play.date/2.3.1/Inside%20Playdate.html#f-getSecondsSinceEpoch
    -- When I leave the scene and come back, the roll seems to be the same value
    -- This can create an exploit where the user comes in, wins, leaves, then comes
    -- back to win again.  Is this randomization enough?
    math.randomseed(playdate.getSecondsSinceEpoch())
    
    -- Remember to add gfx.sprite.update(), otherwise this won't appear 
    -- Set up a background image
    local backgroundImage = gfx.image.new( "images/starry-night-background" )
    assert( backgroundImage )
    
    gfx.sprite.setBackgroundDrawingCallback(
        function( x, y, width, height )
            -- x,y,width,height is the updated area in sprite-local coordinates
            -- The clip rect is already set to this area, so we don't need to set it ourselves
            backgroundImage:draw( 0, 0 )
        end
    )
    
    playSouthernCross()
    
    -- Verify that the images and table exist
    assert(fireworkImage)
    assert(fireworkImageTable)
    
    showExplosion()
    
    -- TODO: Check if Animator can be useful for changing the explosion's size
    -- Also check once the animation is completed, then remove the sprite
end

function showExplosion()
    -- local explosionX = math.random(60, 340)
    explosionPoint.x = math.random(60, 340) 
    explosionPoint.y = 240
    explosionSprite = Explosion(explosionPoint.x, explosionPoint.y, 10)
end

function explosionEnded()

    explosionSprite:remove()
    
    showArc()

    -- startFireworks()
end

function showArc()
    print("showArc")
    randomizeSpriteLocation()
    
-- TODO: Need to calculate how to draw the arc dependent upon the start and end points
    
    local startAngle = 270 -- When drawing the arc, 0° is at the top of the circle
    local distanceBetweenPoints = explosionPoint:distanceToPoint(fireworkPoint)
    local xDelta = math.abs(explosionPoint.x - fireworkPoint.x) -- verify this is always correct
    local yDelta = explosionPoint.y - fireworkPoint.y -- should this also have an absolute value?
    local arcX = explosionPoint.x
    
    local animationTime = distanceBetweenPoints * 10 -- Originally set to 2000ms 
    print("animationTime:: " .. animationTime)
    lineSegment = geo.lineSegment.new(explosionPoint.x, explosionPoint.y, fireworkPoint.x, fireworkPoint.y)
    lsAnim = gfx.animator.new(animationTime, lineSegment, playdate.easingFunctions.outSine)
    -- Easing Functions: https://sdk.play.date/2.7.5/Inside%20Playdate.html#M-easingFunctions
    -- playdate.easingFunctions.linear) 
-- playdate.easingFunctions.outQuart : too much of a delay at the end before the animation ends
    -- playdate.easingFunctions.outCubic
    -- outSine : this looks decent and doesn't have the delay at the end
    
    print("distanceBetweenPoints (" .. explosionPoint.x .. ", "  .. explosionPoint.y .. ") and (" .. fireworkPoint.x .. ", " .. fireworkPoint.y .. ") :: " .. distanceBetweenPoints)
    
-- 61 / 78.55
    
    -- 1. Solve for angle A
    -- This calculates the angle between the two points and the bottom of the screen (act like the x axis)
    local alpha = math.asin(yDelta/distanceBetweenPoints) -- This returns the value in radians, not degrees
    print("\nalpha: " .. alpha .. " yDelta: " .. yDelta .. " distanceBetweenPoints: " .. distanceBetweenPoints)
    
    -- https://math.stackexchange.com/questions/325482/calculating-a-circles-radius-from-two-known-points-on-its-circumference
    
    local complementAlpha = (math.pi / 2) - alpha -- This may not do anything, just experimenting
        
    -- 2. Solve for radius r
    -- This probably isn't correct since the angle alpha is only for comparing the angle to the bottom of the screen
    -- and doesn't account for where the circle's origin is, generally below the screen and at an angle.
    local radius = (distanceBetweenPoints/2)/math.cos(alpha) 
    print("radius: " .. radius)
    
    -- 3. Solve for angle C (endAngle)
    local angleBetweenPoints = math.asin(yDelta/radius) -- verify if this angle is returned as radians or degrees
    print("angleBetweenPoints (radians): " .. angleBetweenPoints)
    angleBetweenPoints = math.deg(angleBetweenPoints) -- convert from radius to degrees
    print("angleBetweenPoints (degrees): " .. angleBetweenPoints .. "\n")
    
    -- Calculate the center of the circle
    -- https://math.stackexchange.com/questions/1781438/finding-the-center-of-a-circle-given-two-points-and-a-radius-algebraically
    
    -- More references:
    -- https://math.stackexchange.com/questions/390272/drawing-an-arc-between-two-points
    -- https://stackoverflow.com/questions/4196749/draw-arc-with-2-points-and-center-of-the-circle
    -- https://stackoverflow.com/questions/11131954/how-to-draw-arc-between-two-points-on-the-canvas?noredirect=1&lq=1
    local a = distanceBetweenPoints / 2.0
    local b = math.sqrt( math.pow(radius, 2) - math.pow(a, 2) ) -- b^2 = c^2 - a^2
    local altB = math.sqrt( math.pow(radius, 2) - (math.pow(distanceBetweenPoints, 2)/4) )
    
    print("a: " .. a .. " b: " .. b .. " altB: " .. altB)
    -- Might need to experiment to figure out if I want to swap which one to be 1 vs. 2 points
    local x1 = fireworkPoint.x 
    local x2 = explosionPoint.x
    local y1 = fireworkPoint.y 
    local y2 = explosionPoint.y  -- This should always be at 240
    local xa = 0.5 * (x2 - x1)
    local ya = 0.5 * (y2 - y1) -- explosionPoint's y value is always larger than firework's y
    
    -- Calculate the midpoint between the start and end points, but based off of the firework (end) point
    -- Looking at the results, the (x0, y0) point is being calculated correctly
    local x0 = x1 + xa
    local y0 = y1 + ya
    
    -- https://math.stackexchange.com/a/4913559 Alternate solution for calculating origin
-- O = M +/- h*(n/||n||), M is the midpoint (x0, y0), h is the distance from M to O, n is normal vector of chord between start and end points
    
    -- (x3, y3) represents the center of the circle which is drawing this arc
    -- I think the x3 value is being correctly calculated, but y3 is coming up 240 for right leaning arcs
    local x3 = x0 + (b * ya)/a -- for right leaning arcs, this value will be larger than the explosionPoint's x
    local y3 = y0 - (b * xa)/a -- this should be 240 or greater
    
    -- https://math.stackexchange.com/questions/260096/find-the-coordinates-of-a-point-on-a-circle
    -- x = rcosθ
    -- y = rsinθ
    
    local normalizedX = x3 - x2
    
    -- Assume that x3 is correct, then solve for θ, so it can be used to solve for y3
    local theta = math.acos(normalizedX/radius)
    
    print("\nx2: " .. x2 .. " x3: " .. x3 .. " normalizedX: " .. normalizedX .. " radius: " .. radius .. " theta: " .. theta)
    
    
    local altY3 = radius * math.sin(theta)
    print("theta:: " .. theta ..  "x3: " .. x3 .. " y3: " .. y3 .. " altY3: " .. altY3)
    
    print("distanceBetweenPoints:: " .. distanceBetweenPoints .. " a:: " .. a .. " b:: " .. b)
    print("ExplosionPoint: (" .. explosionPoint.x .. ", " .. explosionPoint.y .. ") \nFireworkPoint: (" .. fireworkPoint.x .. ", " .. fireworkPoint.y .. ")\n")
    -- print("xa: " .. xa .. " ya: " .. ya)
    print(string.format("xa: %.1f \tya: %.1f", xa, ya))
    -- print(`xa: {xa} ya: {ya}`)
    print("y0: " .. y0 .. " b: " .. b .. " xa: " .. xa .. " a: " .. a)
    print("(x0, y0):: (" .. x0 .. ", " .. y0 .. ") | (x3, y3):: (" .. x3 .. ", " .. y3 .. ")\n")
    
    
    -- Do I need to convert the endAngle to degrees first?
    print("radius is:: " .. radius .. " with origin at (" .. x3 .. ", " .. y3 .. ")")
    
    local oppY = y3 - explosionPoint.y -- This is often coming up zero, why is y3 240?
    local sAngle = math.asin(oppY/radius) -- radius is the hypotenuse
    
    -- These angles may not be correct, I'll need to experiment if the angles, especially if the
    -- radius is off screen, so the start angle might be something other than 90 or 270.
    if (x3 < explosionPoint.x) then 
        startAngle = 90 - sAngle 
        -- If endAngle goes past 360, should we use modulus operator?
        endAngle = startAngle - angleBetweenPoints
        arcX = arcX + radius
    else 
        -- What if the firework is exactly over the explosion point? Will this work?
        startAngle = 270 + sAngle 
        endAngle = startAngle + angleBetweenPoints
        arcX = arcX - radius
    end
    
    print("Arc startAngle: " .. startAngle .. " endAngle: " .. endAngle .. " sAngle: " .. sAngle .. " angleBetweenPoints: " .. angleBetweenPoints)
    
    local rect_x, rect_y, rect_width, rect_height = 100, 100, 300, 200
    arc_x, arc_y = rect_x + rect_width / 2, rect_y + rect_height / 2  -- Center of the arc (same as the rectangle's center)
    arc_radius = math.min(rect_width, rect_height) / 2  -- Radius of the arc
    start_angle = 0 -- math.rad(270)  -- Starting angle (0 degrees)
    end_angle = math.pi -- math.rad(0) 
    
    local signFactor = 1
    if explosionPoint.x > fireworkPoint.x then
        signFactor = -1
    end
    
    local controlPointX = explosionPoint.x -- + (xDelta * signFactor)
    local controlPointY = explosionPoint.y - yDelta - 30
    
    -- print("x2: " .. x2 .. " y2: " .. y2)
    
    -- Watch SquidGod's YouTube video about Animators on how to chain together several segments into a single animator
    local bezierCurve = buildQuadraticBezier(explosionPoint.x, explosionPoint.y, controlPointX, controlPointY, fireworkPoint.x, fireworkPoint.y, 50)
    
    -- FIXME: Need to properly calculate the "origin" of this arc, then calculate
    -- the start and end angles
    -- Get the location of the explosion and where the firework will land
    -- arc = geo.arc.new(120, 235, 60, 90, 25)
    -- arc(x, y, radius, startAngle, endAngle, [direction])
    -- Direction is 'true' for clockwise, 'false' for counterclockwise
    -- https://sdk.play.date/2.7.6/Inside%20Playdate.html#C-geometry.arc
    -- 0° is at the top of the circle (North).  90° is East, 180° is South, 270° is West
    arc = geo.arc.new(x3, y3, radius, startAngle, endAngle) -- Temp commented out
    -- arc = geo.arc.new(arc_x, arc_y, arc_radius, start_angle, end_angle) -- temp commented out
    -- arc = drawArcBetweenOppositeCorners(explosionPoint.x, explosionPoint.y, xDelta, yDelta)
    arcAnimator = gfx.animator.new(2000, bezierCurve, playdate.easingFunctions.outSine) 
    
    -- This should only be shown after the arcAnimator has completed
    -- startFireworks()
    
    -- Not a Playdate graphics method, similar to what Love2D provides
    -- gfx.rectangle(rect_x, rect_y, rect_width, rect_height)
    


end

function drawArcBetweenOppositeCorners(x, y, width, height)
    local centerX = x + width / 2
    local centerY = y + height / 2

    -- Top-left corner
    local x1, y1 = x, y
    -- Bottom-right corner
    local x2, y2 = x + width, y + height

    -- Calculate angles from center to the corners
    local angle1 = math.deg(math.atan2(y1 - centerY, x1 - centerX))
    local angle2 = math.deg(math.atan2(y2 - centerY, x2 - centerX))

    -- Radius is half the diagonal
    local radius = math.sqrt((width/2)^2 + (height/2)^2)

    -- Draw the arc
    -- gfx.drawArc(centerX, centerY, radius, angle1, angle2)
    
    -- Return the arc
    return geo.arc.new(centerX, centerY, radius, angle1, angle2)
end

-- function drawRectArc(mode, x, y, width, height, startCorner, endCorner, segments)
  -- -- Center of the rectangle
  -- local centerX = x + width / 2
  -- local centerY = y + height / 2
-- 
  -- -- Radii of the ellipse
  -- local radiusX = width / 2
  -- local radiusY = height / 2
-- 
  -- -- Define the four corners relative to the center
  -- local corners = {
    -- -- Top-left
    -- [-radiusX, -radiusY],
    -- -- Top-right
    -- [radiusX, -radiusY],
    -- -- Bottom-right
    -- [radiusX, radiusY],
    -- -- Bottom-left
    -- [-radiusX, radiusY]
  -- }
-- 
  -- -- Get the corner coordinates based on the string name
  -- local function getCornerCoords(cornerName)
    -- if cornerName == "topleft" then return corners[1]
    -- elseif cornerName == "topright" then return corners[2]
    -- elseif cornerName == "bottomright" then return corners[3]
    -- elseif cornerName == "bottomleft" then return corners[4]
    -- else error("Invalid corner name: " .. cornerName)
    -- end
  -- end
-- 
  -- -- Get the coordinates for the start and end corners
  -- local startCoords = getCornerCoords(startCorner)
  -- local endCoords = getCornerCoords(endCorner)
-- 
  -- -- Calculate the start and end angles in radians
  -- local startAngle = math.atan2(startCoords[2], startCoords[1])
  -- local endAngle = math.atan2(endCoords[2], endCoords[1])
-- 
  -- -- Draw the elliptical arc
  -- -- love.graphics.arc(mode, centerX, centerY, radiusX, radiusY, startAngle, endAngle, segments)
    -- return geo.arc.new(centerX, centerY, radiusX, startAngle, endAngle)  
-- end

function startFireworks()

    fireworkSprite = gfx.sprite.new(fireworkImageTable[1])
    fireworkSprite.update = nil
    
    local fireworksCount = math.random(0, 5)
    -- randomizeSpriteLocation()
    showFirework(fireworkPoint.x, fireworkPoint.y, fireworksCount)
end 

function showFirework(x, y, fireworksCount)
    print("Welcome to showFirework at location::: (" .. x .. ", " .. y .. ")")
    fireworkSprite.update = nil
    
    -- Crash: attempt to index a nil value (field 'animation')
    -- Solution: Add the "CoreLibs/animation" library!
    -- Source: https://devforum.play.date/t/animation-loop-throwing-an-error/6385
    fireworkAnimationLoop  = gfx.animation.loop.new(frameTime, fireworkImageTable, false)
    assert(fireworkAnimationLoop)
    
    fireworkSprite.update = function()
        fireworkSprite:setImage(fireworkAnimationLoop:image())
        
        if not fireworkAnimationLoop:isValid() then
            
            fireworkSprite:remove()
            
            if (fireworksCount > 0) then
                -- Create some deltas for x and y
                local deltaX = math.random(-20, 20)
                local deltaY = math.random(-20, 20)

                showFirework(x+deltaX, y+deltaY, fireworksCount-1)
            else
                showExplosion()
            end 
        end
    end
    
    fireworkSprite:moveTo(x, y)
    fireworkSprite:add()
end

function randomizeSpriteLocation()
    fireworkPoint.x = math.random(55, 345)
    fireworkPoint.y = math.random(55, 175)
end

gameSetup()

function playdate.update()
    
    playdate.drawFPS(0,0)
    
    gfx.sprite.update() -- update all sprites
    playdate.timer.updateTimers()
    
    if explosionSprite ~= nil then
        explosionSprite:markDirty()
    end
    
    
    if lsAnim then
        -- gfx.drawLine(lineSegment)
        local p = lsAnim:currentValue()
        gfx.fillCircleAtPoint(p, 2)
        
        if lsAnim:ended() then
            lsAnim = nil
            startFireworks()
        end
    end
    
    
    
    if arcAnimator then
    -- FIXME: Temporarily commented out until the arc is calculated properly
        gfx.drawArc(arc)
        local p = arcAnimator:currentValue()
        gfx.fillCircleAtPoint(p, 3)
        
        if arcAnimator:ended() then
            arcAnimator = nil
        end
        
        -- gfx.drawTextAligned(math.floor(100*arcAnim:progress()).."%", 121, 30, kTextAlignment.center)
    end
    
    
    if playdate.buttonJustPressed( playdate.kButtonA ) then
        randomizeSpriteLocation()
        showFirework(fireworkPoint.x, fireworkPoint.y, math.random(0, 5))
    end
end