-- v427 standalone add-on: a brief local visual glint when the local character touches an existing Sky Race ring.
-- Cosmetic only: leaves the server-owned ring rewards, sound, announcement, and course untouched.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local arena = Workspace:WaitForChild("TeruyanSkyRaceArena", 30)
if not arena then
	return
end

local MAX_TOUCH_DISTANCE = 16
local LOCAL_RING_COOLDOWN = 8
local registered = {}
local lastFlashAt = {}

local function registerRing(ring)
	if registered[ring] or not ring:IsA("BasePart") then
		return
	end
	if not string.match(ring.Name, "^CourseRing_[1-6]$") then
		return
	end
	registered[ring] = true

	local highlight = Instance.new("Highlight")
	highlight.Name = "LocalCourseRingFlash"
	highlight.Adornee = ring
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(255, 239, 181)
	highlight.OutlineColor = Color3.fromRGB(255, 196, 72)
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.Enabled = false
	highlight.Parent = ring

	local touchConnection
	touchConnection = ring.Touched:Connect(function(hit)
		local character = player.Character
		if not character or not hit or hit.Parent ~= character then
			return
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root then
			return
		end
		if (root.Position - hit.Position).Magnitude > MAX_TOUCH_DISTANCE then
			return
		end

		local now = os.clock()
		if now - (lastFlashAt[ring] or -math.huge) < LOCAL_RING_COOLDOWN then
			return
		end
		lastFlashAt[ring] = now

		if not highlight.Parent then
			return
		end
		highlight.Enabled = true
		highlight.FillTransparency = 0.72
		highlight.OutlineTransparency = 0.05
		local fade = TweenService:Create(
			highlight,
			TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FillTransparency = 1, OutlineTransparency = 1 }
		)
		fade:Play()
		task.delay(0.4, function()
			if highlight.Parent then
				highlight.Enabled = false
			end
		end)
	end)

	ring.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			if touchConnection then
				touchConnection:Disconnect()
			end
			if highlight.Parent then
				highlight:Destroy()
			end
			registered[ring] = nil
			lastFlashAt[ring] = nil
		end
	end)
end

-- Listen before scanning to avoid missing rings that stream in during startup.
arena.ChildAdded:Connect(registerRing)
for _, child in ipairs(arena:GetChildren()) do
	registerRing(child)
end
