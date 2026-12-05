-- v427 standalone client-side reward cue for the existing PetCoins balance.
-- Briefly pulses the existing ChallengeHUD coin label when PetCoins increases.
-- It does not grant/spend currency or alter the shared HUD/server scripts.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local HUD_NAME = "ChallengeHUD"
local COIN_LABEL_TEXT = "買い物コイン"
local SCALE_NAME = "TeruyanPetCoinPulseScale"
local HUD_WAIT_SECONDS = 45
local LABEL_WAIT_SECONDS = 30
local STARTUP_SETTLE_SECONDS = 10
local PULSE_SCALE = 1.055
local PULSE_UP_SECONDS = 0.10
local PULSE_HOLD_SECONDS = 0.11
local PULSE_RETURN_SECONDS = 0.18
local GOLD_TEXT = Color3.fromRGB(255, 215, 90)

local hud = playerGui:WaitForChild(HUD_NAME, HUD_WAIT_SECONDS)
if not hud or not hud:IsA("ScreenGui") then
	return
end

local function isCoinBalanceLabel(object)
	if not object:IsA("TextLabel") or object.Parent ~= hud then
		return false
	end
	if not string.find(object.Text, COIN_LABEL_TEXT, 1, true) then
		return false
	end

	local position = object.Position
	local size = object.Size
	return position.X.Scale == 0
		and position.X.Offset == 4
		and position.Y.Scale == 0
		and position.Y.Offset == 172
		and size.X.Scale == 0
		and size.X.Offset == 138
		and size.Y.Scale == 0
		and size.Y.Offset == 28
end

local coinLabel
local labelDeadline = os.clock() + LABEL_WAIT_SECONDS
while not coinLabel and os.clock() < labelDeadline and hud.Parent == playerGui do
	for _, child in ipairs(hud:GetChildren()) do
		if isCoinBalanceLabel(child) then
			coinLabel = child
			break
		end
	end
	if not coinLabel then
		task.wait(0.15)
	end
end

if not coinLabel then
	return
end

-- Let the initial saved balance arrive before listening, so a login restore
-- does not look like a fresh reward. The existing balance itself is untouched.
task.wait(STARTUP_SETTLE_SECONDS)
if not coinLabel:IsDescendantOf(playerGui) or not script.Parent or script.Disabled then
	return
end

-- Do not take over another effect if a duplicate of this script is already present.
if coinLabel:FindFirstChild(SCALE_NAME) then
	return
end

local pulseScale = Instance.new("UIScale")
pulseScale.Name = SCALE_NAME
pulseScale.Scale = 1
pulseScale.Parent = coinLabel

local normalTextColor = coinLabel.TextColor3
local lastCoins = tonumber(player:GetAttribute("PetCoins")) or 0
local pulseSequence = 0
local scaleTween
local colorTween
local coinConnection

local function cancelTween(tween)
	if tween then
		tween:Cancel()
	end
end

local function restoreLabel()
	pulseSequence = pulseSequence + 1
	cancelTween(scaleTween)
	cancelTween(colorTween)
	scaleTween = nil
	colorTween = nil
	if pulseScale.Parent then
		pulseScale.Scale = 1
	end
	if coinLabel.Parent then
		coinLabel.TextColor3 = normalTextColor
	end
end

local function pulseLabel()
	if not coinLabel:IsDescendantOf(playerGui) then
		return
	end

	pulseSequence = pulseSequence + 1
	local thisSequence = pulseSequence
	cancelTween(scaleTween)
	cancelTween(colorTween)

	scaleTween = TweenService:Create(
		pulseScale,
		TweenInfo.new(PULSE_UP_SECONDS, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = PULSE_SCALE }
	)
	colorTween = TweenService:Create(
		coinLabel,
		TweenInfo.new(PULSE_UP_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextColor3 = GOLD_TEXT }
	)
	scaleTween:Play()
	colorTween:Play()

	task.delay(PULSE_HOLD_SECONDS, function()
		if thisSequence ~= pulseSequence or not coinLabel:IsDescendantOf(playerGui) then
			return
		end

		scaleTween = TweenService:Create(
			pulseScale,
			TweenInfo.new(PULSE_RETURN_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Scale = 1 }
		)
		colorTween = TweenService:Create(
			coinLabel,
			TweenInfo.new(PULSE_RETURN_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ TextColor3 = normalTextColor }
		)
		scaleTween:Play()
		colorTween:Play()
	end)
end

local function onPetCoinsChanged()
	if script.Disabled or not script.Parent then
		if coinConnection then
			coinConnection:Disconnect()
		end
		restoreLabel()
		return
	end

	local currentCoins = tonumber(player:GetAttribute("PetCoins")) or 0
	if currentCoins > lastCoins then
		pulseLabel()
	end
	lastCoins = currentCoins
end

local function cleanup()
	if coinConnection then
		coinConnection:Disconnect()
	end
	restoreLabel()
end

coinConnection = player:GetAttributeChangedSignal("PetCoins"):Connect(onPetCoinsChanged)
-- Catch a value update that could land between the baseline read and Connect.
onPetCoinsChanged()
script:GetPropertyChangedSignal("Disabled"):Connect(function()
	if script.Disabled then
		cleanup()
	end
end)
script.Destroying:Connect(cleanup)
