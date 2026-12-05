-- ダブルジャンプ v3（空中で1回だけ跳べる。着地でリセット）
-- 判定は「足元が空気かどうか（FloorMaterial）」ベース。前の2方式が
-- スマホで効かなかったため、ジャンプ直後の上昇中でも発動するようにした。
-- キノコの傘（ステージ1エリア10）：傘を持っている間は、ダブルジャンプを使い切ったあと、ジャンプボタンをおすたびにパタパタしてふわりと持ち上がる（0.25秒のクールダウン）。y20より上ではパタパタしない
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local used = false
local lastFlap = 0

local function onCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	used = false
	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			used = false
		end
	end)
end
if player.Character then
	onCharacter(player.Character)
end
player.CharacterAdded:Connect(onCharacter)

UserInputService.JumpRequest:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end
	-- キノコの傘のパタパタ（ステージ1エリア10）：ダブルジャンプを使い切ったあと、空中でジャンプボタンをおすたびにふわりと持ち上がる
	if character:GetAttribute("HasUmbrella") and humanoid.FloorMaterial == Enum.Material.Air and root.Position.Y < 20 then
		if used then
			if os.clock() - lastFlap >= 0.25 then
				lastFlap = os.clock()
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(v.X, 28, v.Z)
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
			return
		end
		-- ダブルジャンプがまだ残っているときは、まずダブルジャンプを使う（下の通常処理へ）
	end
	if used then
		return
	end
	-- 足元が空気＝空中にいる時だけ発動（地上での通常ジャンプでは消費しない）
	if humanoid.FloorMaterial == Enum.Material.Air then
		used = true
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, humanoid.JumpPower, v.Z)
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)
