-- Reference: Useful code snippet by davemakes on the Playdate Squade discord server:
-- https://discord.com/channels/675983554655551509/821661913393004565/1385544395650105497

local pd <const> = playdate
local gfx <const> = pd.graphics

class('Explosion').extends(gfx.sprite)

local scaleTimer = nil 
local circleImage  
local x = 0
local y = 0
local spriteRadius = 0

function Explosion:init(x, y, r)
	Explosion.super.init(self)
	self:moveTo(x, y)
	self.x = x 
	self.y = y 
	self.spriteRadius = r
	self.radius = 0 
	
	-- If there is no image, need to explicitly set the sprite's size
	self:setSize(r*2+8, r*2+8)
	self:add()
end

function Explosion:update()
	
end

function Explosion:draw()
	
	local spriteWidth, spriteHeight = self:getSize()
	if not self.radius then
		self.radius = 0
	elseif (self.radius >= self.spriteRadius) then
		self.radius = 0
		explosionEnded()
	else
		self.radius += 0.5
	end
	
	-- Drawing coordinates are relative to the sprite (e.g. (0, 0) is the top left of the sprite)
	gfx.setColor(gfx.kColorWhite)
	gfx.fillCircleAtPoint(spriteWidth / 2, spriteHeight / 2, self.radius)
		
end