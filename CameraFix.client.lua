-- 復活・ワープの瞬間だけ、カメラを確実にキャラの背中側へ回す（マサキ希望 2026-11-07）
-- なぜこの方式か：通常カメラ（Roblox標準）は毎フレーム自分の判断でカメラ位置を
-- 計算し直すので、外から位置を書き換えても次のフレームで上書きされてしまう。
-- そこで合図が来た時だけカメラを一時的に Scriptable（完全手動）に切り替え、
-- 約0.5秒間「キャラの背中側」に置き続けてから通常カメラへ戻す。戻した通常カメラは
-- その向きを引き継ぐので、復活直後から背中が見えて、そのまま進める。
-- 歩行中・落下中・ラグでは一切発動しない（サーバーの合図とキャラ再出現、大きな瞬間移動の検知だけ）。
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local snapUntil = 0
local snapping = false

local function startSnap(duration)
	snapUntil = math.max(snapUntil, os.clock() + (duration or 0.5))
	if snapping then
		return
	end
	snapping = true
	task.spawn(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
		end
		while os.clock() < snapUntil do
			RunService.RenderStepped:Wait()
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			cam = workspace.CurrentCamera
			if root and cam then
				local look = root.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude > 0.05 then
					flat = flat.Unit
					local pos = root.Position
					cam.CFrame = CFrame.new(pos - flat * 11 + Vector3.new(0, 4.5, 0), pos + Vector3.new(0, 1.5, 0) + flat * 4)
				end
			end
		end
		-- 通常カメラへ戻す（いまの向き＝背中側を引き継ぐ）
		cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				cam.CameraSubject = humanoid
			end
		end
		snapping = false
	end)
end

-- サーバーからの合図（水落ち復活・ワープ・スタートは全部サーバーの teleport() を通る）
local snapEvent = ReplicatedStorage:WaitForChild("SnapCam")
snapEvent.OnClientEvent:Connect(function()
	startSnap(0.55)
end)

-- キャラの生まれ変わり（2回目以降。最初の入場はタイトル画面があるので除く）
local firstSpawn = true
player.CharacterAdded:Connect(function()
	if firstSpawn then
		firstSpawn = false
		return
	end
	task.wait(0.3)
	startSnap(0.55)
end)

-- 保険：大きな瞬間移動の検知（真下への落下では発動しない）
local lastPos = nil
RunService.Heartbeat:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		lastPos = nil
		return
	end
	if lastPos then
		local delta = root.Position - lastPos
		local dist = delta.Magnitude
		if dist > 14 and delta.Y > -dist * 0.7 then
			startSnap(0.4)
		end
	end
	lastPos = root.Position
end)
