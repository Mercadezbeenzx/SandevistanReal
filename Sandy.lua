local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if typeof(_G.SandevistanCleanup) == "function" then
	pcall(_G.SandevistanCleanup)
end

local GlobalConnections: { RBXScriptConnection } = {}

local function CleanupEverything()
	for _, Conn in ipairs(GlobalConnections) do
		if Conn.Connected then
			Conn:Disconnect()
		end
	end
	table.clear(GlobalConnections)

	for _, Obj in ipairs(SoundService:GetChildren()) do
		if Obj:IsA("Sound") and string.sub(Obj.Name, 1, 10) == "SandyAudio" then
			Obj:Stop()
			Obj:Destroy()
		end
	end

	local ReturnCFrame: CFrame? = nil
	local OldClone = workspace:FindFirstChild("SandevistanActiveClone")
	local OldCloneRoot = OldClone and OldClone:FindFirstChild("HumanoidRootPart")
	if OldCloneRoot and OldCloneRoot:IsA("BasePart") then
		ReturnCFrame = OldCloneRoot.CFrame
	end

	local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if PlayerGui then
		if PlayerGui:FindFirstChild("SandevistanHUD") then
			PlayerGui.SandevistanHUD:Destroy()
		end
		if PlayerGui:FindFirstChild("SandevistanVfxGui") then
			PlayerGui.SandevistanVfxGui:Destroy()
		end
	end

	if Lighting:FindFirstChild("SandevistanCC") then
		Lighting.SandevistanCC:Destroy()
	end

	if Lighting:FindFirstChild("SandevistanBloom") then
		Lighting.SandevistanBloom:Destroy()
	end

	if Lighting:FindFirstChild("SandevistanBlur") then
		Lighting.SandevistanBlur:Destroy()
	end

	for _, Obj in ipairs(workspace:GetChildren()) do
		if Obj.Name == "SandevistanActiveClone" or Obj.Name == "SandevistanGhosts" or Obj.Name == "SandevistanVFX" then
			Obj:Destroy()
		end
	end

	Camera.FieldOfView = 70

	local Char = LocalPlayer.Character
	if Char then
		local Animate = Char:FindFirstChild("Animate")
		if Animate and Animate:IsA("LocalScript") then
			Animate.Disabled = false
		end
		for _, Desc in ipairs(Char:GetDescendants()) do
			if Desc:IsA("BasePart") then
				Desc.LocalTransparencyModifier = 0
			end
		end
		local RootPart = Char:FindFirstChild("HumanoidRootPart")
		if RootPart and RootPart:IsA("BasePart") then
			for _, Child in ipairs(RootPart:GetChildren()) do
				if string.sub(Child.Name, 1, 9) == "SandyNull" then
					Child:Destroy()
				end
			end
			RootPart.Anchored = false
			if ReturnCFrame then
				RootPart.CFrame = ReturnCFrame
			end
		end
		local Hum = Char:FindFirstChildOfClass("Humanoid")
		if Hum then
			Hum.PlatformStand = false
			Hum.AutoRotate = true
			Hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
			Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
			Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			Camera.CameraSubject = Hum
		end
	end
end

CleanupEverything()
_G.SandevistanCleanup = CleanupEverything

local Config = {
	ActivationKey = Enum.KeyCode.Q,
	Duration = 6.0,
	Cooldown = 2.0,
	PostRewindWindow = 4.0,
	CloneWalkSpeed = 52,
	CloneJumpPower = 72,
	AfterimageRate = 0.025,
	AfterimageLife = 0.55,
	RewindSpeed = 1.0,
	RecordMinInterval = 0.0125,
	MaxRecordFrames = 640,
	JumpComboWindow = 1.15,
	NullOffsetY = 210,
	BaseFov = 70,
	ActiveFovBoost = 12,
	RewindFovBoost = 16,
	SnapRollDeg = 1.6,
	RewindSnapRollDeg = 2.2,
	SnapBlurPeak = 11,
	ActivateSoundId = "rbxassetid://128482950258388",
	ActivateVolume = 1.0,
	ActivatePitch = 1.0,
	DeactivateSoundId = "rbxassetid://139231678274148",
	DeactivateVolume = 1.0,
	DeactivatePitch = 1.0,
	RewindInterceptSoundId = "rbxassetid://140043289814504",
	RewindInterceptVolume = 1.0,
	RewindInterceptPitch = 1.0,
	RewindLoopSoundId = "rbxassetid://9043347151",
	RewindLoopBaseLength = 5.0,
	RewindLoopStretchFactor = 0.92,
	RewindLoopVolume = 1.0,
	RewindLoopMinPitch = 0.65,
	RewindLoopMaxPitch = 1.75,
	RewindSnapSoundId = "rbxassetid://140444772783725",
	RewindSnapVolume = 1.0,
	RewindSnapPitch = 1.0,
	CooldownReadySoundId = "rbxassetid://81933188942245",
	CooldownReadyVolume = 0.9,
	CooldownReadyPitch = 1.0,
}

local SpectrumColors = {
	Color3.fromRGB(40, 255, 110),
	Color3.fromRGB(0, 245, 255),
	Color3.fromRGB(255, 235, 0),
	Color3.fromRGB(255, 115, 0),
	Color3.fromRGB(255, 25, 120),
	Color3.fromRGB(145, 70, 255),
}

local RewindColors = {
	Color3.fromRGB(255, 25, 140),
	Color3.fromRGB(185, 55, 255),
	Color3.fromRGB(90, 95, 255),
	Color3.fromRGB(0, 235, 255),
}

local GhostFolder = Instance.new("Folder")
GhostFolder.Name = "SandevistanGhosts"
GhostFolder.Parent = workspace

local VfxFolder = Instance.new("Folder")
VfxFolder.Name = "SandevistanVFX"
VfxFolder.Parent = workspace

type TrackSample = {
	AnimId: string,
	TimePos: number,
	Weight: number,
	Priority: Enum.AnimationPriority,
	Looped: boolean,
}

type Frame = {
	T: number,
	Root: CFrame,
	Tracks: { TrackSample },
	Grounded: boolean,
}

type Recording = {
	Frames: { Frame },
	Clock: number,
	LastSampleClock: number,
}

type RewindData = {
	Frames: { Frame },
	TrackPool: { [string]: AnimationTrack },
	Time: number,
	StartTime: number,
	EndTime: number,
	Index: number,
	RootCFrame: CFrame,
	Grounded: boolean,
}

local IsActive = false
local IsRewinding = false
local IsOnCooldown = false
local IsTransitioning = false
local Energy = 1.0
local ColorIndex = 1
local ActiveClone: Model? = nil
local CloneConnections: { RBXScriptConnection } = {}
local NullHoldObjects: { Instance } = {}
local SavedPartCollision: { [BasePart]: boolean } = {}
local ActiveStartSound: Sound? = nil
local ActiveRewindLoopSound: Sound? = nil

local Recorder: Recording? = nil
local SavedRecording: Recording? = nil
local PostRewindExpiry = 0
local RewindState: RewindData? = nil

local JumpTapTimes: { number } = {}
local LastJumpTapClock = 0

local GhostTimer = 0
local StepSparkTimer = 0
local StreamRequestTimer = 0

local CurrentFovOffset = 0
local SnapImpulse = 0
local SnapDirection = 1

type VfxEntry = {
	Target: Instance,
	Elapsed: number,
	Duration: number,
	StartSize: Vector3?,
	EndSize: Vector3?,
	StartCFrame: CFrame?,
	EndCFrame: CFrame?,
	StartTrans: number,
	EndTrans: number,
	IsModel: boolean,
}

local ActiveVfxList: { VfxEntry } = {}

local function RegisterVfx(Entry: VfxEntry)
	table.insert(ActiveVfxList, Entry)
end

local function UpdateActiveVfx(DeltaTime: number)
	for Index = #ActiveVfxList, 1, -1 do
		local Entry = ActiveVfxList[Index]
		Entry.Elapsed += DeltaTime
		local Alpha = math.clamp(Entry.Elapsed / Entry.Duration, 0, 1)
		local Eased = 1 - ((1 - Alpha) * (1 - Alpha))

		if Alpha >= 1 or not Entry.Target or not Entry.Target.Parent then
			if Entry.Target and Entry.Target.Parent then
				Entry.Target:Destroy()
			end
			table.remove(ActiveVfxList, Index)
		else
			local CurrentTrans = Entry.StartTrans + (Entry.EndTrans - Entry.StartTrans) * Eased
			if Entry.IsModel then
				for _, Desc in ipairs(Entry.Target:GetDescendants()) do
					if Desc:IsA("BasePart") then
						Desc.Transparency = CurrentTrans
					elseif Desc:IsA("Highlight") then
						Desc.FillTransparency = 0.55 + (0.45 * Eased)
						Desc.OutlineTransparency = 0.15 + (0.85 * Eased)
					end
				end
			elseif Entry.Target:IsA("BasePart") then
				Entry.Target.Transparency = CurrentTrans
				if Entry.StartSize and Entry.EndSize then
					Entry.Target.Size = Entry.StartSize:Lerp(Entry.EndSize, Eased)
				end
				if Entry.StartCFrame and Entry.EndCFrame then
					Entry.Target.CFrame = Entry.StartCFrame:Lerp(Entry.EndCFrame, Eased)
				end
			end
		end
	end
end

local ColorCorrection = Instance.new("ColorCorrectionEffect")
ColorCorrection.Name = "SandevistanCC"
ColorCorrection.Enabled = true
ColorCorrection.Saturation = 0
ColorCorrection.Contrast = 0
ColorCorrection.Brightness = 0
ColorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
ColorCorrection.Parent = Lighting

local Bloom = Instance.new("BloomEffect")
Bloom.Name = "SandevistanBloom"
Bloom.Enabled = true
Bloom.Intensity = 0
Bloom.Size = 24
Bloom.Threshold = 1.15
Bloom.Parent = Lighting

local Blur = Instance.new("BlurEffect")
Blur.Name = "SandevistanBlur"
Blur.Enabled = true
Blur.Size = 0
Blur.Parent = Lighting

local function TriggerOpticalSnap(Direction: number)
	SnapImpulse = 1.0
	SnapDirection = Direction
end

local function UpdateOpticalPunch(DeltaTime: number)
	local TargetFovOffset = 0
	if IsRewinding then
		TargetFovOffset = Config.RewindFovBoost
	elseif IsActive then
		TargetFovOffset = Config.ActiveFovBoost
	end

	local FovSpeed = TargetFovOffset > CurrentFovOffset and 18 or 14
	CurrentFovOffset += (TargetFovOffset - CurrentFovOffset) * math.clamp(DeltaTime * FovSpeed, 0, 1)

	if SnapImpulse > 0 then
		SnapImpulse = math.max(0, SnapImpulse - DeltaTime * 5.2)
	end

	if CurrentFovOffset < 0.01 and SnapImpulse <= 0 then
		CurrentFovOffset = 0
		Camera.FieldOfView = Config.BaseFov
		Blur.Size = 0
		return
	end

	local EaseOut = SnapImpulse * SnapImpulse
	local KickFov = EaseOut * 4.5
	Camera.FieldOfView = Config.BaseFov + CurrentFovOffset + KickFov
	Blur.Size = EaseOut * Config.SnapBlurPeak

	if EaseOut > 0.001 then
		local PeakRoll = IsRewinding and Config.RewindSnapRollDeg or Config.SnapRollDeg
		local RollRad = math.rad(PeakRoll * EaseOut * SnapDirection)
		Camera.CFrame = Camera.CFrame * CFrame.Angles(0, 0, RollRad)
	end
end

local function ResetVisualEffects()
	TweenService:Create(ColorCorrection, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Saturation = 0,
		Contrast = 0,
		Brightness = 0,
		TintColor = Color3.fromRGB(255, 255, 255)
	}):Play()

	TweenService:Create(Bloom, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Intensity = 0
	}):Play()
end

local function StopStartSound()
	if ActiveStartSound then
		ActiveStartSound:Stop()
		ActiveStartSound:Destroy()
		ActiveStartSound = nil
	end
end

local function StopRewindLoopSound()
	if ActiveRewindLoopSound then
		ActiveRewindLoopSound:Stop()
		ActiveRewindLoopSound:Destroy()
		ActiveRewindLoopSound = nil
	end
end

local function PlaySound(SoundId: string, Volume: number, Pitch: number, Channel: string?, TargetDuration: number?): Sound?
	if SoundId == "" or SoundId == "rbxassetid://0" then return nil end
	local SoundObj = Instance.new("Sound")
	SoundObj.Name = "SandyAudio_" .. (Channel or "OneShot")
	SoundObj.SoundId = SoundId
	SoundObj.Volume = Volume
	SoundObj.PlaybackSpeed = Pitch
	SoundObj.Parent = SoundService

	if Channel == "Start" then
		StopStartSound()
		ActiveStartSound = SoundObj
		SoundService:PlayLocalSound(SoundObj)
		Debris:AddItem(SoundObj, 7)
	elseif Channel == "RewindLoop" then
		StopRewindLoopSound()
		local Duration = math.max(TargetDuration or Config.RewindLoopBaseLength, 0.15)
		local InitialLen = SoundObj.TimeLength > 0.1 and SoundObj.TimeLength or Config.RewindLoopBaseLength
		SoundObj.PlaybackSpeed = math.clamp((InitialLen * Config.RewindLoopStretchFactor) / Duration, Config.RewindLoopMinPitch, Config.RewindLoopMaxPitch)
		SoundObj.Looped = true
		ActiveRewindLoopSound = SoundObj
		SoundService:PlayLocalSound(SoundObj)

		task.spawn(function()
			local Deadline = os.clock() + 0.5
			while SoundObj.Parent and SoundObj.TimeLength <= 0.05 and os.clock() < Deadline do
				task.wait()
			end
			if SoundObj.Parent and SoundObj.TimeLength > 0.1 then
				SoundObj.PlaybackSpeed = math.clamp((SoundObj.TimeLength * Config.RewindLoopStretchFactor) / Duration, Config.RewindLoopMinPitch, Config.RewindLoopMaxPitch)
			end
		end)
	else
		SoundService:PlayLocalSound(SoundObj)
		Debris:AddItem(SoundObj, 6)
	end

	return SoundObj
end

local function CanRewindNow(): boolean
	if IsRewinding or IsTransitioning then return false end
	if IsActive and ActiveClone and Recorder and #Recorder.Frames >= 2 then
		return true
	end
	if not IsActive and SavedRecording and #SavedRecording.Frames >= 2 and os.clock() <= PostRewindExpiry then
		return true
	end
	return false
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SandevistanHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

local Container = Instance.new("Frame")
Container.Name = "MainFrame"
Container.Size = UDim2.fromOffset(164, 42)
Container.Position = UDim2.new(1, -182, 1, -60)
Container.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
Container.BackgroundTransparency = 0.08
Container.BorderSizePixel = 0
Container.Active = true
Container.ZIndex = 20
Container.Parent = ScreenGui

local ContainerCorner = Instance.new("UICorner")
ContainerCorner.CornerRadius = UDim.new(0, 10)
ContainerCorner.Parent = Container

local TriggerBtn = Instance.new("TextButton")
TriggerBtn.Size = UDim2.new(1, -16, 1, -2)
TriggerBtn.Position = UDim2.fromOffset(8, 0)
TriggerBtn.BackgroundTransparency = 1
TriggerBtn.Font = Enum.Font.GothamMedium
TriggerBtn.Text = "Sandevistan"
TriggerBtn.TextColor3 = Color3.fromRGB(244, 244, 248)
TriggerBtn.TextSize = 13
TriggerBtn.ZIndex = 22
TriggerBtn.Parent = Container

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(1, 0, 0, 2)
BarBg.Position = UDim2.new(0, 0, 1, -2)
BarBg.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
BarBg.BorderSizePixel = 0
BarBg.ZIndex = 21
BarBg.Parent = Container

local BarBgCorner = Instance.new("UICorner")
BarBgCorner.CornerRadius = UDim.new(1, 0)
BarBgCorner.Parent = BarBg

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(1, 0, 1, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(244, 244, 248)
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 22
BarFill.Parent = BarBg

local BarFillCorner = Instance.new("UICorner")
BarFillCorner.CornerRadius = UDim.new(1, 0)
BarFillCorner.Parent = BarFill

local RewindCircle = Instance.new("TextButton")
RewindCircle.Name = "RewindCircle"
RewindCircle.Size = UDim2.fromOffset(66, 66)
RewindCircle.Position = UDim2.new(1, -84, 1, -138)
RewindCircle.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
RewindCircle.BackgroundTransparency = 0.08
RewindCircle.BorderSizePixel = 0
RewindCircle.AutoButtonColor = false
RewindCircle.Text = ""
RewindCircle.Visible = false
RewindCircle.ZIndex = 25
RewindCircle.Parent = ScreenGui

local CircleCorner = Instance.new("UICorner")
CircleCorner.CornerRadius = UDim.new(1, 0)
CircleCorner.Parent = RewindCircle

local CircleTimerFill = Instance.new("Frame")
CircleTimerFill.Size = UDim2.fromScale(1, 1)
CircleTimerFill.BackgroundColor3 = Color3.fromRGB(235, 95, 165)
CircleTimerFill.BorderSizePixel = 0
CircleTimerFill.ZIndex = 26
CircleTimerFill.Parent = RewindCircle

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = CircleTimerFill

local CircleFillGradient = Instance.new("UIGradient")
CircleFillGradient.Rotation = -90
CircleFillGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.72),
	NumberSequenceKeypoint.new(1, 0.72),
})
CircleFillGradient.Parent = CircleTimerFill

local CircleLabel = Instance.new("TextLabel")
CircleLabel.Size = UDim2.fromScale(1, 1)
CircleLabel.BackgroundTransparency = 1
CircleLabel.Font = Enum.Font.GothamMedium
CircleLabel.Text = "Rewind"
CircleLabel.TextColor3 = Color3.fromRGB(244, 244, 248)
CircleLabel.TextSize = 12
CircleLabel.ZIndex = 28
CircleLabel.Parent = RewindCircle

local function SetRewindCircleVisible(Show: boolean, Alpha: number?)
	RewindCircle.Visible = Show
	if Show then
		local Ratio = math.clamp(Alpha or 1, 0, 1)
		if Ratio >= 0.998 then
			CircleFillGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.72),
				NumberSequenceKeypoint.new(1, 0.72),
			})
		elseif Ratio <= 0.002 then
			CircleFillGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
		else
			local Edge = math.clamp(Ratio + 0.001, 0.002, 0.999)
			CircleFillGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.72),
				NumberSequenceKeypoint.new(Ratio, 0.72),
				NumberSequenceKeypoint.new(Edge, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
		end
	end
end

local function SetHud(LabelText: string, AccentColor: Color3)
	TriggerBtn.Text = LabelText
	BarFill.BackgroundColor3 = AccentColor
end

local function SetHudReady()
	SetHud("Sandevistan", Color3.fromRGB(244, 244, 248))
end

local function SetHudCooldown()
	SetHud("Cooldown", Color3.fromRGB(220, 95, 95))
end

local function MakeDraggable(Target: GuiObject, OnClick: (() -> boolean?)?)
	local Dragging = false
	local Moved = false
	local ActiveInput: InputObject? = nil
	local DragOrigin = Vector3.zero
	local StartPosition = UDim2.new()

	table.insert(GlobalConnections, Target.InputBegan:Connect(function(Input: InputObject)
		if Dragging then return end
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			Moved = false
			ActiveInput = Input
			DragOrigin = Input.Position
			StartPosition = Target.Position

			local EndConn: RBXScriptConnection
			EndConn = Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					local WasDrag = Moved
					Dragging = false
					Moved = false
					if ActiveInput == Input then
						ActiveInput = nil
					end
					EndConn:Disconnect()
					if not WasDrag and OnClick then
						OnClick()
					end
				end
			end)
			table.insert(GlobalConnections, EndConn)
		end
	end))

	table.insert(GlobalConnections, UserInputService.InputChanged:Connect(function(Input: InputObject)
		if not Dragging or not ActiveInput then return end
		if Input ~= ActiveInput and Input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

		local Delta = Input.Position - DragOrigin
		if Delta.Magnitude > 5 then
			Moved = true
		end

		local Viewport = Camera.ViewportSize
		local FrameSize = Target.AbsoluteSize
		local RawX = StartPosition.X.Scale * Viewport.X + StartPosition.X.Offset + Delta.X
		local RawY = StartPosition.Y.Scale * Viewport.Y + StartPosition.Y.Offset + Delta.Y
		local ClampedX = math.clamp(RawX, 8, math.max(8, Viewport.X - FrameSize.X - 8))
		local ClampedY = math.clamp(RawY, 8, math.max(8, Viewport.Y - FrameSize.Y - 8))
		Target.Position = UDim2.fromOffset(ClampedX, ClampedY)
	end))
end

local function GetMoveDirection(RealHumanoid: Humanoid?): Vector3
	local KeyX, KeyZ = 0, 0
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then KeyZ -= 1 end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then KeyZ += 1 end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then KeyX -= 1 end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then KeyX += 1 end

	if KeyX ~= 0 or KeyZ ~= 0 then
		local CamCF = Camera.CFrame
		local Forward = Vector3.new(CamCF.LookVector.X, 0, CamCF.LookVector.Z)
		local Right = Vector3.new(CamCF.RightVector.X, 0, CamCF.RightVector.Z)
		if Forward.Magnitude > 0.001 then Forward = Forward.Unit end
		if Right.Magnitude > 0.001 then Right = Right.Unit end

		local Dir = (Right * KeyX) - (Forward * KeyZ)
		return Dir.Magnitude > 1 and Dir.Unit or Dir
	end

	if RealHumanoid and RealHumanoid.MoveDirection.Magnitude > 0.01 then
		return RealHumanoid.MoveDirection
	end

	return Vector3.zero
end

local function SetCharacterLocallyHidden(Char: Model, Hidden: boolean)
	if Hidden then
		table.clear(SavedPartCollision)
		for _, Desc in ipairs(Char:GetDescendants()) do
			if Desc:IsA("BasePart") then
				SavedPartCollision[Desc] = Desc.CanCollide
				Desc.LocalTransparencyModifier = 1
				Desc.CanCollide = false
			end
		end
	else
		for _, Desc in ipairs(Char:GetDescendants()) do
			if Desc:IsA("BasePart") then
				Desc.LocalTransparencyModifier = 0
				local Prev = SavedPartCollision[Desc]
				if Prev ~= nil then
					Desc.CanCollide = Prev
				end
			end
		end
		table.clear(SavedPartCollision)
	end
end

local function ClearNullHold(RealHumanoid: Humanoid?)
	for _, Obj in ipairs(NullHoldObjects) do
		if Obj and Obj.Parent then
			Obj:Destroy()
		end
	end
	table.clear(NullHoldObjects)

	local Char = LocalPlayer.Character
	if Char then
		SetCharacterLocallyHidden(Char, false)
	end

	if RealHumanoid then
		RealHumanoid.PlatformStand = false
		RealHumanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
		RealHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		RealHumanoid.AutoRotate = true
	end
end

local function HoldInNullUnanchored(RealRoot: BasePart, RealHumanoid: Humanoid, AnchorCF: CFrame)
	ClearNullHold(nil)

	local Char = LocalPlayer.Character
	if Char then
		SetCharacterLocallyHidden(Char, true)
	end

	local HoldPos = AnchorCF.Position + Vector3.new(0, Config.NullOffsetY, 0)
	local HoldCF = CFrame.new(HoldPos)

	RealHumanoid.PlatformStand = false
	RealHumanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
	RealHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	RealHumanoid.AutoRotate = false

	RealRoot.Anchored = false
	RealRoot.CFrame = HoldCF
	RealRoot.AssemblyLinearVelocity = Vector3.zero
	RealRoot.AssemblyAngularVelocity = Vector3.zero

	local Attachment = Instance.new("Attachment")
	Attachment.Name = "SandyNullAttachment"
	Attachment.Parent = RealRoot

	local AlignPos = Instance.new("AlignPosition")
	AlignPos.Name = "SandyNullPos"
	AlignPos.Mode = Enum.PositionAlignmentMode.OneAttachment
	AlignPos.Attachment0 = Attachment
	AlignPos.Position = HoldPos
	AlignPos.MaxForce = math.huge
	AlignPos.MaxVelocity = math.huge
	AlignPos.Responsiveness = 200
	AlignPos.Parent = RealRoot

	local AlignOri = Instance.new("AlignOrientation")
	AlignOri.Name = "SandyNullOri"
	AlignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
	AlignOri.Attachment0 = Attachment
	AlignOri.CFrame = HoldCF
	AlignOri.MaxTorque = math.huge
	AlignOri.Responsiveness = 200
	AlignOri.Parent = RealRoot

	table.insert(NullHoldObjects, Attachment)
	table.insert(NullHoldObjects, AlignPos)
	table.insert(NullHoldObjects, AlignOri)
end

local function CaptureFrame(Rec: Recording, Model: Model): Frame?
	local Root = Model:FindFirstChild("HumanoidRootPart")
	if not Root or not Root:IsA("BasePart") then return nil end
	local Humanoid = Model:FindFirstChildOfClass("Humanoid")
	local Animator = Humanoid and Humanoid:FindFirstChildOfClass("Animator")

	local Tracks: { TrackSample } = {}
	if Animator then
		for _, Track in ipairs(Animator:GetPlayingAnimationTracks()) do
			local Anim = Track.Animation
			if Anim and Anim.AnimationId ~= "" and Track.WeightCurrent > 0.001 then
				table.insert(Tracks, {
					AnimId = Anim.AnimationId,
					TimePos = Track.TimePosition,
					Weight = Track.WeightCurrent,
					Priority = Track.Priority,
					Looped = Track.Looped,
				})
			end
		end
	end

	return {
		T = Rec.Clock,
		Root = Root.CFrame,
		Tracks = Tracks,
		Grounded = Humanoid ~= nil and Humanoid.FloorMaterial ~= Enum.Material.Air,
	}
end

local function RecordSample(DeltaTime: number)
	local Rec = Recorder
	local Clone = ActiveClone
	if not Rec or not Clone then return end

	Rec.Clock += DeltaTime
	if #Rec.Frames > 0 and (Rec.Clock - Rec.LastSampleClock) < Config.RecordMinInterval then
		return
	end

	local Frame = CaptureFrame(Rec, Clone)
	if not Frame then return end

	Rec.LastSampleClock = Rec.Clock
	table.insert(Rec.Frames, Frame)
	if #Rec.Frames > Config.MaxRecordFrames then
		table.remove(Rec.Frames, 1)
	end
end

local function ApplyRewindPose(State: RewindData, RealCharacter: Model)
	local Frames = State.Frames
	local Index = State.Index
	while Index > 1 and Frames[Index].T > State.Time do
		Index -= 1
	end
	State.Index = Index

	local FrameA = Frames[Index]
	local FrameB = Frames[Index + 1] or FrameA
	local Span = FrameB.T - FrameA.T
	local Alpha = 0
	if Span > 0.000001 then
		Alpha = math.clamp((State.Time - FrameA.T) / Span, 0, 1)
	end

	local RootCF = FrameA.Root:Lerp(FrameB.Root, Alpha)
	State.RootCFrame = RootCF
	State.Grounded = (Alpha < 0.5) and FrameA.Grounded or FrameB.Grounded

	local Root = RealCharacter:FindFirstChild("HumanoidRootPart")
	if Root and Root:IsA("BasePart") then
		Root.CFrame = RootCF
		Root.AssemblyLinearVelocity = Vector3.zero
		Root.AssemblyAngularVelocity = Vector3.zero
	end

	local Hum = RealCharacter:FindFirstChildOfClass("Humanoid")
	local Animator = Hum and Hum:FindFirstChildOfClass("Animator")
	if not Animator then return end

	local NextLookup: { [string]: TrackSample } = {}
	for _, Sample in ipairs(FrameB.Tracks) do
		NextLookup[Sample.AnimId] = Sample
	end

	local ActiveIds: { [string]: boolean } = {}
	for _, SampleA in ipairs(FrameA.Tracks) do
		ActiveIds[SampleA.AnimId] = true
		local Track = State.TrackPool[SampleA.AnimId]
		if not Track then
			local AnimObj = Instance.new("Animation")
			AnimObj.AnimationId = SampleA.AnimId
			Track = Animator:LoadAnimation(AnimObj)
			Track.Priority = SampleA.Priority
			Track.Looped = SampleA.Looped
			State.TrackPool[SampleA.AnimId] = Track
		end

		local SampleB = NextLookup[SampleA.AnimId]
		local TargetTime = SampleA.TimePos
		local TargetWeight = SampleA.Weight
		if SampleB then
			local Diff = SampleB.TimePos - SampleA.TimePos
			if Track.Length > 0 and math.abs(Diff) > (Track.Length * 0.5) then
				TargetTime = (Alpha < 0.5) and SampleA.TimePos or SampleB.TimePos
			else
				TargetTime = SampleA.TimePos + Diff * Alpha
			end
			TargetWeight = SampleA.Weight + (SampleB.Weight - SampleA.Weight) * Alpha
		else
			TargetWeight = SampleA.Weight * (1 - Alpha)
		end

		if not Track.IsPlaying then
			Track:Play(0, math.max(TargetWeight, 0.01), 0)
		end
		Track:AdjustSpeed(0)
		Track:AdjustWeight(math.max(TargetWeight, 0.01), 0)
		Track.TimePosition = TargetTime
	end

	for AnimId, Track in pairs(State.TrackPool) do
		if not ActiveIds[AnimId] and Track.IsPlaying then
			Track:Stop(0.06)
		end
	end
end

local function SpawnLightningArc(StartPosVec: Vector3, EndPosVec: Vector3, ArcColor: Color3, Segments: number)
	local LastPoint = StartPosVec
	local StepVec = (EndPosVec - StartPosVec) / Segments

	for Index = 1, Segments do
		local NextPoint = StartPosVec + StepVec * Index
		if Index < Segments then
			NextPoint += Vector3.new(
				(math.random() - 0.5) * 1.4,
				(math.random() - 0.5) * 1.4,
				(math.random() - 0.5) * 1.4
			)
		end

		local Dist = (NextPoint - LastPoint).Magnitude
		if Dist > 0.05 then
			local Bolt = Instance.new("Part")
			Bolt.Anchored = true
			Bolt.CanCollide = false
			Bolt.CanQuery = false
			Bolt.CanTouch = false
			Bolt.CastShadow = false
			Bolt.Material = Enum.Material.Neon
			Bolt.Color = ArcColor
			Bolt.Transparency = 0.1
			Bolt.Size = Vector3.new(0.09, 0.09, Dist)
			Bolt.CFrame = CFrame.new((LastPoint + NextPoint) * 0.5, NextPoint)
			Bolt.Parent = VfxFolder

			RegisterVfx({
				Target = Bolt,
				Elapsed = 0,
				Duration = 0.24,
				StartSize = Vector3.new(0.09, 0.09, Dist),
				EndSize = Vector3.new(0.01, 0.01, Dist),
				StartTrans = 0.1,
				EndTrans = 1,
				IsModel = false,
			})
		end

		LastPoint = NextPoint
	end
end

local function SpawnActivationBurst(CenterCFrame: CFrame, PrimaryColor: Color3, SecondaryColor: Color3)
	for RingIndex = 1, 3 do
		local Ring = Instance.new("Part")
		Ring.Anchored = true
		Ring.CanCollide = false
		Ring.CanQuery = false
		Ring.CanTouch = false
		Ring.CastShadow = false
		Ring.Material = Enum.Material.Neon
		Ring.Color = (RingIndex % 2 == 1) and PrimaryColor or SecondaryColor
		Ring.Transparency = 0.15

		local StartSize = Vector3.new(1.8, 0.12, 1.8)
		local TargetDiameter = 11 + (RingIndex * 4.5)
		local EndSize = Vector3.new(TargetDiameter, 0.03, TargetDiameter)

		local TiltAngle = (RingIndex - 2) * 18
		Ring.Size = StartSize
		Ring.CFrame = CenterCFrame * CFrame.new(0, -1.6 + (RingIndex * 0.6), 0) * CFrame.Angles(math.rad(TiltAngle), 0, math.rad(TiltAngle))
		Ring.Parent = VfxFolder

		RegisterVfx({
			Target = Ring,
			Elapsed = 0,
			Duration = 0.36 + (RingIndex * 0.05),
			StartSize = StartSize,
			EndSize = EndSize,
			StartTrans = 0.15,
			EndTrans = 1,
			IsModel = false,
		})
	end

	for BoltIndex = 1, 8 do
		local Angle = (BoltIndex / 8) * math.pi * 2
		local StartOffset = CenterCFrame.Position + Vector3.new(0, math.random(-15, 20) * 0.1, 0)
		local EndOffset = StartOffset + Vector3.new(math.cos(Angle) * 6, math.random(-25, 35) * 0.1, math.sin(Angle) * 6)
		local ChosenColor = (BoltIndex % 2 == 0) and PrimaryColor or SecondaryColor
		SpawnLightningArc(StartOffset, EndOffset, ChosenColor, 5)
	end
end

local function SpawnGroundStepSparks(PositionVec: Vector3, MoveDir: Vector3)
	local SafeDir = MoveDir.Magnitude > 0.01 and MoveDir.Unit or Vector3.new(0, 0, -1)
	local Palette = IsRewinding and RewindColors or SpectrumColors
	for _ = 1, 4 do
		local Spark = Instance.new("Part")
		Spark.Anchored = true
		Spark.CanCollide = false
		Spark.CanQuery = false
		Spark.CanTouch = false
		Spark.CastShadow = false
		Spark.Material = Enum.Material.Neon
		Spark.Color = Palette[math.random(1, #Palette)]
		Spark.Transparency = 0.15

		local StartSize = Vector3.new(0.12, 0.12, math.random(8, 16) * 0.1)
		local EndSize = Vector3.new(0.02, 0.02, 0.2)
		Spark.Size = StartSize

		local Spread = Vector3.new((math.random() - 0.5) * 2.2, math.random(4, 14) * 0.1, (math.random() - 0.5) * 2.2)
		local SparkStart = PositionVec + Vector3.new((math.random() - 0.5) * 1.4, -2.5, (math.random() - 0.5) * 1.4)
		local SparkEnd = SparkStart - (SafeDir * 2.4) + Spread

		local StartCF = CFrame.new(SparkStart, SparkEnd)
		local EndCF = CFrame.new(SparkEnd, SparkEnd + (SparkEnd - SparkStart))
		Spark.CFrame = StartCF
		Spark.Parent = VfxFolder

		RegisterVfx({
			Target = Spark,
			Elapsed = 0,
			Duration = 0.24,
			StartSize = StartSize,
			EndSize = EndSize,
			StartCFrame = StartCF,
			EndCFrame = EndCF,
			StartTrans = 0.15,
			EndTrans = 1,
			IsModel = false,
		})
	end
end

local function AttachCloneBodyVFX(CloneModel: Model)
	local Torso = CloneModel:FindFirstChild("UpperTorso") or CloneModel:FindFirstChild("Torso")
	if Torso and Torso:IsA("BasePart") then
		local SpineLight = Instance.new("PointLight")
		SpineLight.Name = "SandyLight"
		SpineLight.Color = Color3.fromRGB(0, 255, 180)
		SpineLight.Range = 14
		SpineLight.Brightness = 2.2
		SpineLight.Parent = Torso
	end

	local LimbNames = {
		"LeftHand", "RightHand", "LeftFoot", "RightFoot",
		"Left Arm", "Right Arm", "Left Leg", "Right Leg"
	}

	local RibbonSequence = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 255, 110)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 230, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 25, 130)),
	})

	for _, Name in ipairs(LimbNames) do
		local Limb = CloneModel:FindFirstChild(Name)
		if Limb and Limb:IsA("BasePart") then
			local AttTop = Instance.new("Attachment")
			AttTop.Position = Vector3.new(0, Limb.Size.Y * 0.35, 0)
			AttTop.Parent = Limb

			local AttBottom = Instance.new("Attachment")
			AttBottom.Position = Vector3.new(0, -Limb.Size.Y * 0.35, 0)
			AttBottom.Parent = Limb

			local Ribbon = Instance.new("Trail")
			Ribbon.Name = "SandyTrail"
			Ribbon.Attachment0 = AttTop
			Ribbon.Attachment1 = AttBottom
			Ribbon.Color = RibbonSequence
			Ribbon.LightEmission = 1
			Ribbon.Lifetime = 0.24
			Ribbon.MinLength = 0.05
			Ribbon.FaceCamera = true
			Ribbon.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(1, 1)
			})
			Ribbon.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0)
			})
			Ribbon.Parent = Limb
		end
	end
end

local function SpawnAfterimage(TargetModel: Model)
	local Palette = IsRewinding and RewindColors or SpectrumColors
	local SafeIndex = ((ColorIndex - 1) % #Palette) + 1
	local NextIndex = (SafeIndex % #Palette) + 1
	local CurrentColor = Palette[SafeIndex]
	local NextColor = Palette[NextIndex]
	ColorIndex += 1

	local GhostModel = Instance.new("Model")
	GhostModel.Name = "SandyGhost"

	local GhostHighlight = Instance.new("Highlight")
	GhostHighlight.FillColor = CurrentColor
	GhostHighlight.FillTransparency = 0.55
	GhostHighlight.OutlineColor = NextColor
	GhostHighlight.OutlineTransparency = 0.15
	GhostHighlight.DepthMode = Enum.HighlightDepthMode.Occluded
	GhostHighlight.Parent = GhostModel

	for _, Part in ipairs(TargetModel:GetDescendants()) do
		if Part:IsA("BasePart") and Part.Name ~= "HumanoidRootPart" and Part.Transparency < 1 then
			local GhostPart = Instance.new("Part")
			GhostPart.Size = Part.Size
			GhostPart.CFrame = Part.CFrame
			GhostPart.Anchored = true
			GhostPart.CanCollide = false
			GhostPart.CanQuery = false
			GhostPart.CanTouch = false
			GhostPart.CastShadow = false
			GhostPart.Material = Enum.Material.Neon
			GhostPart.Color = CurrentColor
			GhostPart.Transparency = 0.42

			if Part:IsA("MeshPart") then
				local Mesh = Instance.new("SpecialMesh")
				Mesh.MeshType = Enum.MeshType.FileMesh
				Mesh.MeshId = Part.MeshId
				Mesh.Scale = Part.Size / (Part.MeshSize.Magnitude > 0 and Part.MeshSize or Vector3.one)
				Mesh.Parent = GhostPart
			else
				local ExistingMesh = Part:FindFirstChildOfClass("SpecialMesh")
				if ExistingMesh then
					local MeshClone = ExistingMesh:Clone()
					MeshClone.TextureId = ""
					MeshClone.Parent = GhostPart
				elseif Part:IsA("Part") then
					GhostPart.Shape = Part.Shape
				end
			end

			GhostPart.Parent = GhostModel
		end
	end

	GhostModel.Parent = GhostFolder
	RegisterVfx({
		Target = GhostModel,
		Elapsed = 0,
		Duration = Config.AfterimageLife,
		StartTrans = 0.42,
		EndTrans = 1,
		IsModel = true,
	})
end

local function GetAnimationFromAnimate(RealCharacter: Model, FolderName: string, FallbackId: string): Animation
	local Anim = Instance.new("Animation")
	local Animate = RealCharacter:FindFirstChild("Animate")
	if Animate then
		local Folder = Animate:FindFirstChild(FolderName)
		if Folder then
			local AnimObj = Folder:FindFirstChildOfClass("Animation")
			if AnimObj and AnimObj.AnimationId ~= "" then
				Anim.AnimationId = AnimObj.AnimationId
				return Anim
			end
		end
	end
	Anim.AnimationId = FallbackId
	return Anim
end

local function SetupCloneAnimations(RealCharacter: Model, CloneHumanoid: Humanoid)
	local Animator = CloneHumanoid:FindFirstChildOfClass("Animator")
	if not Animator then
		Animator = Instance.new("Animator")
		Animator.Parent = CloneHumanoid
	end

	local IsR15 = CloneHumanoid.RigType == Enum.HumanoidRigType.R15

	local IdleAnim = GetAnimationFromAnimate(
		RealCharacter,
		"idle",
		IsR15 and "rbxassetid://507766388" or "rbxassetid://180435571"
	)
	local RunAnim = GetAnimationFromAnimate(
		RealCharacter,
		"run",
		IsR15 and "rbxassetid://507767714" or "rbxassetid://180426354"
	)
	local JumpAnim = GetAnimationFromAnimate(
		RealCharacter,
		"jump",
		IsR15 and "rbxassetid://507765000" or "rbxassetid://125750702"
	)
	local FallAnim = GetAnimationFromAnimate(
		RealCharacter,
		"fall",
		IsR15 and "rbxassetid://507767968" or "rbxassetid://180436148"
	)

	local IdleTrack = Animator:LoadAnimation(IdleAnim)
	IdleTrack.Priority = Enum.AnimationPriority.Idle
	IdleTrack.Looped = true

	local RunTrack = Animator:LoadAnimation(RunAnim)
	RunTrack.Priority = Enum.AnimationPriority.Movement
	RunTrack.Looped = true

	local JumpTrack = Animator:LoadAnimation(JumpAnim)
	JumpTrack.Priority = Enum.AnimationPriority.Action
	JumpTrack.Looped = false

	local FallTrack = Animator:LoadAnimation(FallAnim)
	FallTrack.Priority = Enum.AnimationPriority.Action
	FallTrack.Looped = true

	IdleTrack:Play(0)
	local CurrentState = "Idle"

	local function SwitchAnim(NewState: string, Speed: number?)
		if IsRewinding then return end
		if CurrentState == NewState then
			if NewState == "Run" and Speed then
				RunTrack:AdjustSpeed(math.clamp(Speed / 16, 0.8, 2.5))
			end
			return
		end
		CurrentState = NewState

		if NewState == "Idle" then
			RunTrack:Stop(0.15)
			JumpTrack:Stop(0.15)
			FallTrack:Stop(0.15)
			if not IdleTrack.IsPlaying then
				IdleTrack:Play(0.15)
			end
		elseif NewState == "Run" then
			IdleTrack:Stop(0.12)
			JumpTrack:Stop(0.12)
			FallTrack:Stop(0.12)
			if not RunTrack.IsPlaying then
				RunTrack:Play(0.12)
			end
			RunTrack:AdjustSpeed(math.clamp((Speed or 16) / 16, 0.8, 2.5))
		elseif NewState == "Jump" then
			IdleTrack:Stop(0.1)
			RunTrack:Stop(0.1)
			FallTrack:Stop(0.1)
			JumpTrack:Play(0.1)
		elseif NewState == "Fall" then
			IdleTrack:Stop(0.12)
			RunTrack:Stop(0.12)
			JumpTrack:Stop(0.12)
			if not FallTrack.IsPlaying then
				FallTrack:Play(0.12)
			end
		end
	end

	table.insert(CloneConnections, CloneHumanoid.Running:Connect(function(Speed)
		if IsRewinding then return end
		if CurrentState == "Jump" or CurrentState == "Fall" then return end
		if Speed > 1 then
			SwitchAnim("Run", Speed)
		else
			SwitchAnim("Idle")
		end
	end))

	table.insert(CloneConnections, CloneHumanoid.StateChanged:Connect(function(_, NewState)
		if IsRewinding then return end
		if NewState == Enum.HumanoidStateType.Jumping then
			SwitchAnim("Jump")
		elseif NewState == Enum.HumanoidStateType.Freefall then
			SwitchAnim("Fall")
		elseif NewState == Enum.HumanoidStateType.Landed or NewState == Enum.HumanoidStateType.Running then
			if CloneHumanoid.MoveDirection.Magnitude > 0.05 then
				SwitchAnim("Run", CloneHumanoid.WalkSpeed)
			else
				SwitchAnim("Idle")
			end
		end
	end))
end

local function DisconnectCloneConnections()
	for _, Conn in ipairs(CloneConnections) do
		Conn:Disconnect()
	end
	table.clear(CloneConnections)
end

local function CreateControlledClone(RealCharacter: Model, SourceCFrame: CFrame?): Model?
	local RealRoot = RealCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not RealRoot then return nil end

	for _, Obj in ipairs(workspace:GetChildren()) do
		if Obj.Name == "SandevistanActiveClone" then
			Obj:Destroy()
		end
	end

	RealCharacter.Archivable = true
	local Clone = RealCharacter:Clone()
	if not Clone then return nil end
	Clone.Name = "SandevistanActiveClone"

	for _, Obj in ipairs(Clone:GetDescendants()) do
		if Obj:IsA("Script") or Obj:IsA("LocalScript") then
			Obj:Destroy()
		end
	end

	local CloneHumanoid = Clone:FindFirstChildOfClass("Humanoid")
	local CloneRoot = Clone:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not CloneHumanoid or not CloneRoot then
		Clone:Destroy()
		return nil
	end

	for _, Part in ipairs(Clone:GetDescendants()) do
		if Part:IsA("BasePart") then
			Part.Anchored = false
			Part.LocalTransparencyModifier = 0
		end
	end

	CloneHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	CloneHumanoid.PlatformStand = false
	CloneHumanoid.WalkSpeed = Config.CloneWalkSpeed
	CloneHumanoid.JumpPower = Config.CloneJumpPower
	CloneHumanoid.AutoRotate = true
	CloneRoot.CFrame = SourceCFrame or RealRoot.CFrame

	local Highlight = Instance.new("Highlight")
	Highlight.Name = "SandyOutline"
	Highlight.FillColor = Color3.fromRGB(0, 255, 170)
	Highlight.FillTransparency = 0.82
	Highlight.OutlineColor = Color3.fromRGB(40, 255, 110)
	Highlight.OutlineTransparency = 0.15
	Highlight.Parent = Clone

	Clone.Parent = workspace
	AttachCloneBodyVFX(Clone)
	SetupCloneAnimations(RealCharacter, CloneHumanoid)

	return Clone
end

local function DestroyActiveClone()
	DisconnectCloneConnections()
	if ActiveClone then
		ActiveClone:Destroy()
		ActiveClone = nil
	end
end

local function ReturnControlToRealCharacter(TargetCF: CFrame, Velocity: Vector3, Grounded: boolean)
	local RealCharacter = LocalPlayer.Character
	local RealRoot = RealCharacter and RealCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	local RealHumanoid = RealCharacter and RealCharacter:FindFirstChildOfClass("Humanoid")

	ClearNullHold(RealHumanoid)

	if not RealCharacter or not RealRoot or not RealHumanoid then return end

	RealRoot.Anchored = false
	RealRoot.CFrame = TargetCF
	RealRoot.AssemblyLinearVelocity = Velocity
	RealRoot.AssemblyAngularVelocity = Vector3.zero

	local AnimateScript = RealCharacter:FindFirstChild("Animate")
	if AnimateScript and AnimateScript:IsA("LocalScript") then
		AnimateScript.Disabled = true
		task.delay(0.05, function()
			if AnimateScript.Parent then
				AnimateScript.Disabled = false
			end
		end)
	end

	RealHumanoid:ChangeState(Grounded and Enum.HumanoidStateType.Running or Enum.HumanoidStateType.Freefall)
	Camera.CameraSubject = RealHumanoid
end

local function FinishRewind()
	local State = RewindState
	if not IsRewinding or not State then return end

	IsRewinding = false
	RewindState = nil
	Recorder = nil
	SavedRecording = nil
	PostRewindExpiry = 0
	table.clear(JumpTapTimes)
	SetRewindCircleVisible(false)
	ResetVisualEffects()
	TriggerOpticalSnap(1)
	StopStartSound()
	StopRewindLoopSound()
	PlaySound(Config.RewindSnapSoundId, Config.RewindSnapVolume, Config.RewindSnapPitch, "Snap", nil)

	for _, Track in pairs(State.TrackPool) do
		if Track.IsPlaying then
			Track:Stop(0.12)
		end
	end

	local FinalCF = State.RootCFrame
	ReturnControlToRealCharacter(FinalCF, Vector3.zero, State.Grounded)
	SpawnActivationBurst(FinalCF, Color3.fromRGB(255, 25, 140), Color3.fromRGB(0, 235, 255))

	IsActive = false
	IsOnCooldown = true
	Energy = 0
	SetHudCooldown()
end

local function DeactivateSandevistan()
	if not IsActive or IsTransitioning or IsRewinding then return end
	IsTransitioning = true
	IsActive = false
	table.clear(JumpTapTimes)

	if Recorder and #Recorder.Frames >= 2 then
		SavedRecording = Recorder
		PostRewindExpiry = os.clock() + Config.PostRewindWindow
		SetRewindCircleVisible(true, 1)
	else
		SavedRecording = nil
		PostRewindExpiry = 0
		SetRewindCircleVisible(false)
	end
	Recorder = nil
	IsOnCooldown = true

	ResetVisualEffects()
	TriggerOpticalSnap(-1)
	StopStartSound()
	StopRewindLoopSound()
	PlaySound(Config.DeactivateSoundId, Config.DeactivateVolume, Config.DeactivatePitch, "End", nil)

	local CloneRoot = ActiveClone and ActiveClone:FindFirstChild("HumanoidRootPart") :: BasePart?
	local CloneHumanoid = ActiveClone and ActiveClone:FindFirstChildOfClass("Humanoid")

	local EndCFrame = CFrame.new(0, 12, 0)
	local EndVelocity = Vector3.zero
	local Grounded = true
	if CloneRoot then
		EndCFrame = CloneRoot.CFrame
		local CloneVel = CloneRoot.AssemblyLinearVelocity
		EndVelocity = Vector3.new(CloneVel.X * 0.4, math.min(CloneVel.Y, 0), CloneVel.Z * 0.4)
		Grounded = CloneHumanoid == nil or CloneHumanoid.FloorMaterial ~= Enum.Material.Air
	elseif SavedRecording then
		EndCFrame = SavedRecording.Frames[#SavedRecording.Frames].Root
	end

	DestroyActiveClone()
	ReturnControlToRealCharacter(EndCFrame, EndVelocity, Grounded)
	SpawnActivationBurst(EndCFrame, Color3.fromRGB(255, 95, 95), Color3.fromRGB(255, 210, 0))

	SetHudCooldown()

	task.delay(0.15, function()
		IsTransitioning = false
	end)
end

local function BeginRewind()
	if not CanRewindNow() then return end

	local RealCharacter = LocalPlayer.Character
	local RealRoot = RealCharacter and RealCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	local RealHumanoid = RealCharacter and RealCharacter:FindFirstChildOfClass("Humanoid")
	if not RealCharacter or not RealRoot or not RealHumanoid or RealHumanoid.Health <= 0 then return end

	local Rec: Recording = IsActive and (Recorder :: Recording) or (SavedRecording :: Recording)
	local Frames = Rec.Frames

	DestroyActiveClone()
	ClearNullHold(RealHumanoid)
	StopStartSound()

	Recorder = nil
	SavedRecording = nil
	PostRewindExpiry = 0
	IsActive = true
	IsOnCooldown = false
	IsRewinding = true
	GhostTimer = 0
	SetRewindCircleVisible(false)
	TriggerOpticalSnap(-1)

	local AnimateScript = RealCharacter:FindFirstChild("Animate")
	if AnimateScript and AnimateScript:IsA("LocalScript") then
		AnimateScript.Disabled = true
	end

	local RealAnimator = RealHumanoid:FindFirstChildOfClass("Animator")
	if RealAnimator then
		for _, Track in ipairs(RealAnimator:GetPlayingAnimationTracks()) do
			Track:Stop(0)
		end
	end

	RealHumanoid.PlatformStand = true
	RealHumanoid.AutoRotate = false
	RealHumanoid:Move(Vector3.zero, false)
	RealRoot.Anchored = true
	RealRoot.AssemblyLinearVelocity = Vector3.zero
	RealRoot.AssemblyAngularVelocity = Vector3.zero
	Camera.CameraSubject = RealHumanoid

	local StartT = Frames[#Frames].T
	local EndT = Frames[1].T
	local RewindDuration = (StartT - EndT) / math.max(Config.RewindSpeed, 0.05)

	local State: RewindData = {
		Frames = Frames,
		TrackPool = {},
		Time = StartT,
		StartTime = StartT,
		EndTime = EndT,
		Index = #Frames,
		RootCFrame = Frames[#Frames].Root,
		Grounded = Frames[#Frames].Grounded,
	}
	RewindState = State

	ApplyRewindPose(State, RealCharacter)
	SpawnActivationBurst(State.RootCFrame, Color3.fromRGB(255, 25, 140), Color3.fromRGB(145, 70, 255))

	PlaySound(Config.RewindInterceptSoundId, Config.RewindInterceptVolume, Config.RewindInterceptPitch, "Intercept", nil)
	PlaySound(Config.RewindLoopSoundId, Config.RewindLoopVolume, 1.0, "RewindLoop", RewindDuration)

	TweenService:Create(ColorCorrection, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Saturation = 0.55,
		Contrast = 0.28,
		Brightness = 0.05,
		TintColor = Color3.fromRGB(240, 175, 255)
	}):Play()

	TweenService:Create(Bloom, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Intensity = 0.85
	}):Play()

	SetHud("Rewinding", Color3.fromRGB(235, 95, 165))
end

local function ActivateSandevistan()
	if IsActive or IsOnCooldown or IsTransitioning then return end
	local RealCharacter = LocalPlayer.Character
	local RealRoot = RealCharacter and RealCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	local RealHumanoid = RealCharacter and RealCharacter:FindFirstChildOfClass("Humanoid")
	if not RealCharacter or not RealRoot or not RealHumanoid or RealHumanoid.Health <= 0 then return end

	IsTransitioning = true
	IsRewinding = false
	RewindState = nil
	Recorder = nil
	SavedRecording = nil
	table.clear(JumpTapTimes)
	PostRewindExpiry = 0

	local StartCFrame = RealRoot.CFrame
	local Clone = CreateControlledClone(RealCharacter, StartCFrame)
	if not Clone then
		DestroyActiveClone()
		IsTransitioning = false
		return
	end

	local CloneHumanoid = Clone:FindFirstChildOfClass("Humanoid")
	local CloneRoot = Clone:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not CloneHumanoid or not CloneRoot then
		DestroyActiveClone()
		IsTransitioning = false
		return
	end

	local NewRecording: Recording = {
		Frames = {},
		Clock = 0,
		LastSampleClock = 0,
	}
	local FirstFrame = CaptureFrame(NewRecording, Clone)
	if not FirstFrame then
		DestroyActiveClone()
		IsTransitioning = false
		return
	end
	table.insert(NewRecording.Frames, FirstFrame)

	ActiveClone = Clone
	Recorder = NewRecording

	Camera.CameraSubject = CloneHumanoid
	HoldInNullUnanchored(RealRoot, RealHumanoid, StartCFrame)

	IsActive = true
	Energy = 1.0
	ColorIndex = 1
	StreamRequestTimer = 0
	SetRewindCircleVisible(true, 1)
	TriggerOpticalSnap(1)

	PlaySound(Config.ActivateSoundId, Config.ActivateVolume, Config.ActivatePitch, "Start", nil)
	SpawnActivationBurst(StartCFrame, Color3.fromRGB(40, 255, 110), Color3.fromRGB(0, 245, 255))

	TweenService:Create(ColorCorrection, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Saturation = 0.45,
		Contrast = 0.24,
		Brightness = 0.04,
		TintColor = Color3.fromRGB(185, 255, 225)
	}):Play()

	TweenService:Create(Bloom, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Intensity = 0.78
	}):Play()

	SetHud("Active", Color3.fromRGB(95, 225, 155))

	task.delay(0.15, function()
		IsTransitioning = false
	end)
end

local function HandleJumpInput()
	if IsRewinding then return end
	if not IsActive and (not SavedRecording or os.clock() > PostRewindExpiry) then return end

	local Now = os.clock()
	if Now - LastJumpTapClock < 0.07 then return end
	LastJumpTapClock = Now

	table.insert(JumpTapTimes, Now)
	while #JumpTapTimes > 0 and (Now - JumpTapTimes[1]) > Config.JumpComboWindow do
		table.remove(JumpTapTimes, 1)
	end

	if #JumpTapTimes >= 3 then
		table.clear(JumpTapTimes)
		BeginRewind()
		return
	end

	if IsActive and ActiveClone then
		local CloneHumanoid = ActiveClone:FindFirstChildOfClass("Humanoid")
		local CloneRoot = ActiveClone:FindFirstChild("HumanoidRootPart") :: BasePart?
		if CloneHumanoid then
			CloneHumanoid.Jump = true
			if CloneRoot and CloneHumanoid.FloorMaterial ~= Enum.Material.Air then
				SpawnGroundStepSparks(CloneRoot.Position, CloneRoot.CFrame.LookVector)
			end
		end
	end
end

local function IsPointInsideGui(Pos: Vector3, GuiObj: GuiObject): boolean
	local TopLeft = GuiObj.AbsolutePosition
	local Size = GuiObj.AbsoluteSize
	return Pos.X >= TopLeft.X and Pos.X <= (TopLeft.X + Size.X)
		and Pos.Y >= TopLeft.Y and Pos.Y <= (TopLeft.Y + Size.Y)
end

table.insert(GlobalConnections, UserInputService.TouchStarted:Connect(function(TouchInput)
	if IsRewinding then return end
	local TouchGui = PlayerGui:FindFirstChild("TouchGui")
	if not TouchGui then return end
	local JumpButton = TouchGui:FindFirstChild("JumpButton", true)
	if JumpButton and JumpButton:IsA("GuiObject") and IsPointInsideGui(TouchInput.Position, JumpButton) then
		HandleJumpInput()
	end
end))

table.insert(GlobalConnections, UserInputService.JumpRequest:Connect(HandleJumpInput))

table.insert(GlobalConnections, RunService.RenderStepped:Connect(function(DeltaTime)
	if IsActive and ActiveClone and not IsRewinding then
		local RealCharacter = LocalPlayer.Character
		local RealHumanoid = RealCharacter and RealCharacter:FindFirstChildOfClass("Humanoid")
		local CloneHumanoid = ActiveClone:FindFirstChildOfClass("Humanoid")

		if CloneHumanoid then
			CloneHumanoid:Move(GetMoveDirection(RealHumanoid), false)
		end
	end

	UpdateOpticalPunch(DeltaTime)
end))

local function StepRewind(DeltaTime: number)
	local State = RewindState
	local RealCharacter = LocalPlayer.Character
	if not State or not RealCharacter then return end

	State.Time = math.max(State.EndTime, State.Time - DeltaTime * Config.RewindSpeed)
	ApplyRewindPose(State, RealCharacter)

	local Span = math.max(State.StartTime - State.EndTime, 0.0001)
	BarFill.Size = UDim2.new(math.clamp((State.Time - State.EndTime) / Span, 0, 1), 0, 1, 0)

	GhostTimer += DeltaTime
	if GhostTimer >= 0.016 then
		GhostTimer = 0
		SpawnAfterimage(RealCharacter)
	end

	if State.Time <= State.EndTime then
		FinishRewind()
	end
end

local function StepForward(DeltaTime: number)
	local Clone = ActiveClone
	if not Clone then return end

	Energy -= DeltaTime / Config.Duration
	BarFill.Size = UDim2.new(math.clamp(Energy, 0, 1), 0, 1, 0)
	SetRewindCircleVisible(true, 1)

	RecordSample(DeltaTime)

	local CloneRoot = Clone:FindFirstChild("HumanoidRootPart") :: BasePart?
	local CloneHumanoid = Clone:FindFirstChildOfClass("Humanoid")
	local Speed = CloneRoot and CloneRoot.AssemblyLinearVelocity.Magnitude or 0

	if CloneRoot then
		local HoldPos = CloneRoot.Position + Vector3.new(0, Config.NullOffsetY, 0)
		local AlignPos = NullHoldObjects[2]
		local AlignOri = NullHoldObjects[3]
		if AlignPos and AlignPos:IsA("AlignPosition") then
			AlignPos.Position = HoldPos
		end
		if AlignOri and AlignOri:IsA("AlignOrientation") then
			AlignOri.CFrame = CFrame.new(HoldPos)
		end

		StreamRequestTimer += DeltaTime
		if StreamRequestTimer >= 0.25 then
			StreamRequestTimer = 0
			local TargetPos = CloneRoot.Position
			task.spawn(function()
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(TargetPos, 0.5)
				end)
			end)
		end
	end

	GhostTimer += DeltaTime
	if GhostTimer >= Config.AfterimageRate and Speed > 2 then
		GhostTimer = 0
		SpawnAfterimage(Clone)
	end

	StepSparkTimer += DeltaTime
	if StepSparkTimer >= 0.09 and Speed > 12 and CloneRoot and CloneHumanoid and CloneHumanoid.FloorMaterial ~= Enum.Material.Air then
		StepSparkTimer = 0
		SpawnGroundStepSparks(CloneRoot.Position, CloneRoot.AssemblyLinearVelocity.Unit)
	end

	if Energy <= 0 then
		Energy = 0
		DeactivateSandevistan()
	end
end

table.insert(GlobalConnections, RunService.PreSimulation:Connect(function(DeltaTime)
	if IsActive and IsRewinding then
		local RealCharacter = LocalPlayer.Character
		if RealCharacter and RealCharacter.Parent then
			StepRewind(DeltaTime)
		else
			FinishRewind()
		end
	end
end))

table.insert(GlobalConnections, RunService.Heartbeat:Connect(function(DeltaTime)
	UpdateActiveVfx(DeltaTime)

	if not IsActive and SavedRecording then
		local Remaining = PostRewindExpiry - os.clock()
		if Remaining <= 0 then
			SavedRecording = nil
			SetRewindCircleVisible(false)
		else
			SetRewindCircleVisible(true, Remaining / Config.PostRewindWindow)
		end
	end

	if IsActive then
		if IsRewinding then
			return
		elseif not ActiveClone or not ActiveClone.Parent then
			DeactivateSandevistan()
		else
			StepForward(DeltaTime)
		end
	elseif IsOnCooldown then
		Energy += DeltaTime / Config.Cooldown
		BarFill.Size = UDim2.new(math.clamp(Energy, 0, 1), 0, 1, 0)

		if Energy >= 1 then
			Energy = 1
			IsOnCooldown = false
			SetHudReady()
			PlaySound(Config.CooldownReadySoundId, Config.CooldownReadyVolume, Config.CooldownReadyPitch, "Ready", nil)
		end
	end
end))

local function ToggleSandevistan()
	if IsTransitioning then return true end
	if IsRewinding then
		FinishRewind()
	elseif IsActive then
		DeactivateSandevistan()
	elseif not IsOnCooldown then
		ActivateSandevistan()
	end
	return true
end

MakeDraggable(Container)
TriggerBtn.Activated:Connect(ToggleSandevistan)

MakeDraggable(RewindCircle, function()
	if CanRewindNow() then
		BeginRewind()
	end
	return true
end)

table.insert(GlobalConnections, UserInputService.InputBegan:Connect(function(Input, GameProcessed)
	if GameProcessed then return end
	if Input.KeyCode == Config.ActivationKey then
		ToggleSandevistan()
	end
end))

table.insert(GlobalConnections, LocalPlayer.CharacterAdded:Connect(function(Char)
	IsActive = false
	IsRewinding = false
	IsOnCooldown = false
	IsTransitioning = false
	RewindState = nil
	Recorder = nil
	SavedRecording = nil
	Energy = 1.0
	CurrentFovOffset = 0
	SnapImpulse = 0
	table.clear(JumpTapTimes)
	PostRewindExpiry = 0
	SetRewindCircleVisible(false)
	StopStartSound()
	StopRewindLoopSound()
	local Hum = Char:FindFirstChildOfClass("Humanoid")
	ClearNullHold(Hum)
	DestroyActiveClone()
	ResetVisualEffects()
	BarFill.Size = UDim2.new(1, 0, 1, 0)
	SetHudReady()
end))