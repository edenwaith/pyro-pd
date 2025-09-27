-- Experimental Lua code to calculate the center of a circle
-- Function to find the center of a circle given two points on its edge
-- This function assumes the two points are not the same point
-- and that there exists a unique circle passing through both points

function findCircleCenter(x1, y1, x2, y2)
    -- Check if the two points are the same
    if x1 == x2 and y1 == y2 then
        error("The two points cannot be the same")
    end
    
    -- Calculate the midpoint of the two points
    local midX = (x1 + x2) / 2
    local midY = (y1 + y2) / 2
    
    -- Calculate the distance between the two points
    local distance = math.sqrt((x2 - x1)^2 + (y2 - y1)^2)
    
    -- The center lies on the perpendicular bisector of the line segment
    -- connecting the two points. Since we only have two points, we need
    -- to make an assumption about the radius or the center's position.
    
    -- For this implementation, we'll assume the center is at the midpoint
    -- and calculate the radius as half the distance between the points
    -- This creates a circle where both points are on the edge
    
    local radius = distance / 2
    
    return midX, midY, radius
end

-- Alternative function that finds the center given two points and a radius
function findCircleCenterWithRadius(x1, y1, x2, y2, radius)
    -- Check if the two points are the same
    if x1 == x2 and y1 == y2 then
        error("The two points cannot be the same")
    end
    
    -- Calculate the distance between the two points
    local distance = math.sqrt((x2 - x1)^2 + (y2 - y1)^2)
    
    -- Check if the given radius is valid
    if radius < distance / 2 then
        error("Invalid radius: must be at least half the distance between points")
    end
    
    -- Calculate the midpoint
    local midX = (x1 + x2) / 2
    local midY = (y1 + y2) / 2
    
    -- Calculate the distance from midpoint to center
    local h = math.sqrt(radius^2 - (distance/2)^2)
    
    -- Calculate the perpendicular direction vector
    local dx = x2 - x1
    local dy = y2 - y1
    local length = math.sqrt(dx^2 + dy^2)
    
    -- Normalize the direction vector
    dx = dx / length
    dy = dy / length
    
    -- Calculate the perpendicular vector (rotate 90 degrees)
    local perpX = -dy
    local perpY = dx
    
    -- There are two possible centers (one on each side of the line)
    local center1X = midX + h * perpX
    local center1Y = midY + h * perpY
    local center2X = midX - h * perpX
    local center2Y = midY - h * perpY
    
    return center1X, center1Y, center2X, center2Y, radius
end

-- Example usage
print("=== Circle Center Calculator ===")
print()

-- Example 1: Two points, assuming center at midpoint
local x1, y1 = 0, 0
local x2, y2 = 4, 0
local centerX, centerY, radius = findCircleCenter(x1, y1, x2, y2)
print("Example 1: Points (0,0) and (4,0)")
print("Center: (" .. centerX .. ", " .. centerY .. ")")
print("Radius: " .. radius)
print()

-- Example 2: Two points with given radius
local x1, y1 = 1, 1
local x2, y2 = 5, 3
local radius = 3
local center1X, center1Y, center2X, center2Y, actualRadius = findCircleCenterWithRadius(x1, y1, x2, y2, radius)
print("Example 2: Points (1,1) and (5,3) with radius " .. radius)
print("Center 1: (" .. center1X .. ", " .. center1Y .. ")")
print("Center 2: (" .. center2X .. ", " .. center2Y .. ")")
print("Radius: " .. actualRadius)
print()

-- Example 3: Vertical line
local x1, y1 = 2, 0
local x2, y2 = 2, 4
local centerX, centerY, radius = findCircleCenter(x1, y1, x2, y2)
print("Example 3: Points (2,0) and (2,4)")
print("Center: (" .. centerX .. ", " .. centerY .. ")")
print("Radius: " .. radius)
print()

-- Function to draw an arc bound by a rectangle defined by two points
-- This function creates an arc that fits within the bounding rectangle
function drawArcInRectangle(x1, y1, x2, y2, startAngle, endAngle, segments)
    -- Ensure x1,y1 is top-left and x2,y2 is bottom-right
    local left = math.min(x1, x2)
    local right = math.max(x1, x2)
    local top = math.min(y1, y2)
    local bottom = math.max(y1, y2)
    
    -- Calculate rectangle dimensions
    local width = right - left
    local height = bottom - top
    
    -- Calculate center of rectangle
    local centerX = left + width / 2
    local centerY = top + height / 2
    
    -- Calculate radius as the smaller of half-width or half-height
    -- This ensures the arc fits within the rectangle
    local radius = math.min(width, height) / 2
    
    -- Default segments if not provided
    segments = segments or 32
    
    -- Convert angles from degrees to radians if needed
    -- Assuming angles are in radians, but you can modify this
    local startRad = startAngle
    local endRad = endAngle
    
    -- Calculate angle step
    local angleStep = (endRad - startRad) / segments
    
    print("Drawing arc in rectangle:")
    print("Rectangle: (" .. left .. "," .. top .. ") to (" .. right .. "," .. bottom .. ")")
    print("Center: (" .. centerX .. ", " .. centerY .. ")")
    print("Radius: " .. radius)
    print("Angle range: " .. math.deg(startRad) .. "° to " .. math.deg(endRad) .. "°")
    print("Arc points:")
    
    -- Generate arc points
    for i = 0, segments do
        local angle = startRad + i * angleStep
        local x = centerX + radius * math.cos(angle)
        local y = centerY + radius * math.sin(angle)
        print("  Point " .. i .. ": (" .. string.format("%.2f", x) .. ", " .. string.format("%.2f", y) .. ")")
    end
    
    return centerX, centerY, radius
end

-- Function to draw a quarter circle arc (90 degrees) in a rectangle
function drawQuarterArc(x1, y1, x2, y2, quadrant)
    -- Ensure x1,y1 is top-left and x2,y2 is bottom-right
    local left = math.min(x1, x2)
    local right = math.max(x1, x2)
    local top = math.min(y1, y2)
    local bottom = math.max(y1, y2)
    
    -- Calculate rectangle dimensions
    local width = right - left
    local height = bottom - top
    
    -- Calculate center of rectangle
    local centerX = left + width / 2
    local centerY = top + height / 2
    
    -- Calculate radius as the smaller of half-width or half-height
    local radius = math.min(width, height) / 2
    
    -- Define quadrant angles (in radians)
    local startAngle, endAngle
    if quadrant == 1 then
        startAngle = 0
        endAngle = math.pi / 2
    elseif quadrant == 2 then
        startAngle = math.pi / 2
        endAngle = math.pi
    elseif quadrant == 3 then
        startAngle = math.pi
        endAngle = 3 * math.pi / 2
    elseif quadrant == 4 then
        startAngle = 3 * math.pi / 2
        endAngle = 2 * math.pi
    else
        error("Quadrant must be 1, 2, 3, or 4")
    end
    
    print("Drawing quarter arc (quadrant " .. quadrant .. "):")
    print("Rectangle: (" .. left .. "," .. top .. ") to (" .. right .. "," .. bottom .. ")")
    print("Center: (" .. centerX .. ", " .. centerY .. ")")
    print("Radius: " .. radius)
    print("Angle range: " .. math.deg(startAngle) .. "° to " .. math.deg(endAngle) .. "°")
    
    return drawArcInRectangle(x1, y1, x2, y2, startAngle, endAngle, 16)
end

-- Example usage for arc drawing
print("=== Arc Drawing Examples ===")
print()

-- Example 4: Draw a semicircle in a rectangle
print("Example 4: Semicircle in rectangle (0,0) to (6,4)")
drawArcInRectangle(0, 0, 6, 4, 0, math.pi, 16)
print()

-- Example 5: Draw a quarter circle (quadrant 1)
print("Example 5: Quarter circle (quadrant 1) in rectangle (0,0) to (8,6)")
drawQuarterArc(0, 0, 8, 6, 1)
print()

-- Example 6: Draw a custom arc
print("Example 6: Custom arc from 45° to 135° in rectangle (2,2) to (10,8)")
drawArcInRectangle(2, 2, 10, 8, math.rad(45), math.rad(135), 20)
