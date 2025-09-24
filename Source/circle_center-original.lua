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
