if getgenv().RAP_Loaded and not _G.RAP_Debug then error("Infinite Yield is already running!", 0); return end; pcall(function() getgenv().RAP_Loaded = true end); if not game:IsLoaded() then game.Loaded:Wait() end
local Services = {
	["Players"] = game:GetService("Players"),
	["UserInputService"] = game:GetService("UserInputService"),
	["RunService"] = game:GetService("RunService"),
	["TweenService"] = game:GetService("TweenService"),
	["TeleportService"] = game:GetService("TeleportService")
}
local Variables = {
	["My_"] = {
		["LocalPlayer"] = Services["Players"].LocalPlayer,
		["PlayerGui"] = Services["Players"].LocalPlayer.PlayerGui,
		["Character"] = Services["Players"].LocalPlayer.Character
	}
}; local prefix = "/"
local HW_Main = {
	["new"] = function(className: string, ...: Instance): Instance | ({[string]: any}) -> (Instance | any) | any
		local newInstance: Instance = Instance.new(className, ...)
		return function(propertiesTable:{[string]: any}): Instance
			for property, Value in pairs(propertiesTable) do
				newInstance[property] = Value
			end; return newInstance
		end
	end}
local Functions = {
	["getPlayer"] = function(userName: string): Player
		local playerToReturn = nil
		if not userName or userName == "" then
			return playerToReturn
		end; userName = userName:lower()
		for _, Player in Services["Players"]:GetPlayers() do
			if(Player.Name:lower() == userName) or(Player.DisplayName:lower() == userName) then
				playerToReturn = Player :: Player
			end
		end
		for _, Player in Services["Players"]:GetPlayers() do
			if Player.Name:lower():sub(1, #userName) == userName then
				playerToReturn = Player :: Player
			end
		end; return playerToReturn
	end}
local function Create_GUI()
	if Variables["My_"]["PlayerGui"]:FindFirstChild("RedStarOS") then
		Variables["My_"]["PlayerGui"].RedStarOS:Destroy()
	end
	local RedStarOS = HW_Main.new("ScreenGui", Variables["My_"]["PlayerGui"]){
		["Name"] = "RedStarOS",
		["ResetOnSpawn"] = false,
		["IgnoreGuiInset"] = true,
		["ZIndexBehavior"] = Enum.ZIndexBehavior.Sibling
	}
	local CommandBar = HW_Main.new("Frame", RedStarOS){
		["Name"] = "CommandBar",
		["AnchorPoint"] = Vector2.new(.5, 1),
		["Position"] = UDim2.new(.5, 0, 1, -25),
		["Size"] = UDim2.new(.75, 0, 0, 52),
		["BackgroundColor3"] = Color3.fromRGB(0, 0, 0),
		["BackgroundTransparency"] = 0.2,
		["BorderSizePixel"] = 0,
		["Visible"] = true
	}
	local BarCorner = HW_Main.new("UICorner", CommandBar){
		["CornerRadius"] = UDim.new(0, 8)
	}; HW_Main.new("UIStroke", CommandBar){["Thickness"] = 2}
	local CommandBox: TextBox = HW_Main.new("TextBox", CommandBar){
		["Name"] = "CommandBox",
		["BackgroundTransparency"] = 1,
		["Position"] = UDim2.fromOffset(12, 0),
		["Size"] = UDim2.new(1, -190, 1, 0),
		["Text"] = "",
		["PlaceholderText"] = "...TYPE COMMANDS HERE",
		["TextColor3"] = Color3.new(1, 1, 1),
		["TextXAlignment"] = Enum.TextXAlignment.Left}
	CommandBox.Focused:Connect(function()
		Services["TweenService"]:Create(BarCorner, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0), {
			["CornerRadius"] = UDim.new(0, 0)
		}):Play()
	end)
	CommandBox.FocusLost:Connect(function()
		Services["TweenService"]:Create(BarCorner, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0), {
			["CornerRadius"] = UDim.new(0, 8)
		}):Play()
	end)
	local Execute: TextButton = HW_Main.new("TextButton", CommandBar){
		["Name"] = "Execute",
		["Size"] = UDim2.fromOffset(72, 34),
		["Position"] = UDim2.new(1, -108, .5, -17),
		["Text"] = "EXECUTE",
		["TextColor3"] = Color3.new(1, 1, 1),
		["TextSize"] = 11,
		["Font"] = Enum.Font.Code,
		["BackgroundColor3"] = Color3.fromRGB(35, 35, 35),
		["ZIndex"] = 22
	}; HW_Main.new("UICorner", Execute){["CornerRadius"] = UDim.new(0, 6)}
	local Toggle: TextButton = HW_Main.new("TextButton", CommandBar){
		["Name"] = "Toggle",
		["Size"] = UDim2.fromOffset(30, 30),
		["Position"] = UDim2.new(1, -35, .5, -15),
		["Text"] = "-",
		["TextColor3"] = Color3.new(1, 1, 1),
		["TextSize"] = 13,
		["Font"] = Enum.Font.Code,
		["BackgroundColor3"] = Color3.fromRGB(55, 25, 25),
		["ZIndex"] = 23
	}
	Toggle.MouseButton1Click:Connect(function()
		CommandBar.Visible = not CommandBar.Visible
		if Toggle.Text == "-" then
			Toggle.Text = "+"
		else
			Toggle.Text = "-"
		end
	end)
	local FlyVariables = {
		["flying"] = false,
		["flySpeed"] = 50,
		["flyConnection"] = nil,
		["bv"] = nil,
		["bg"] = nil,
		["up"] = false,
		["down"] = false
	}
	function Functions:Flight(Toggle: boolean)
		if Toggle == false then
			FlyVariables["flying"] = false
			FlyVariables["up"] = false
			FlyVariables["down"] = false
			if FlyVariables["flyConnection"] then
				FlyVariables["flyConnection"]:Disconnect()
				FlyVariables["flyConnection"] = nil
			end
			if FlyVariables["bv"] then
				FlyVariables["bv"]:Destroy()
				FlyVariables["bv"] = nil
			end
			if FlyVariables["bg"] then
				FlyVariables["bg"]:Destroy()
				FlyVariables["bg"] = nil
			end
		elseif Toggle == true then
			local HumanoidRootPart: Part = Variables["My_"]["Character"]:FindFirstChild("HumanoidRootPart"); if not HumanoidRootPart then return end
			FlyVariables["flying"] = true
			FlyVariables["bv"] = HW_Main.new("BodyVelocity", HumanoidRootPart){
				["Name"] = "RedStarFlyVelocity",
				["MaxForce"] = Vector3.new(1000000, 1000000, 1000000),
				["P"] = 10000,
				["Velocity"] = Vector3.zero
			}
			FlyVariables["bg"] = HW_Main.new("BodyGyro", HumanoidRootPart){
				["Name"] = "RedStarFlyGyro",
				["MaxTorque"] = Vector3.new(1000000, 1000000, 1000000),
				["P"] = 90000,
				["D"] = 1000
			}
			FlyVariables["flyConnection"] = Services["RunService"].RenderStepped:Connect(function()
				if not FlyVariables["flying"] then return end; if not workspace.CurrentCamera then return end; local direction = Vector3.zero
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.W) then
					direction += workspace.CurrentCamera.CFrame.LookVector
				end
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.S) then
					direction -= workspace.CurrentCamera.CFrame.LookVector
				end
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.A) then
					direction -= workspace.CurrentCamera.CFrame.RightVector
				end
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.D) then
					direction += workspace.CurrentCamera.CFrame.RightVector
				end
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.Space) or FlyVariables["up"] then
					direction +=Vector3.new(0,1,0)
				end
				if Services["UserInputService"]:IsKeyDown(Enum.KeyCode.LeftControl) or FlyVariables["down"] then
					direction -= Vector3.new(0,1,0)
				end
				if direction.Magnitude > 0 then
					FlyVariables["bv"].Velocity = direction.Unit * FlyVariables["flySpeed"]
				else
					FlyVariables["bv"].Velocity = Vector3.zero
				end; FlyVariables["bg"].CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + workspace.CurrentCamera.CFrame.LookVector)
			end)
		end
	end
	local MobileFly = HW_Main.new("Frame", RedStarOS){
		["Name"] = "MobileFly",
		["Size"] = UDim2.fromOffset(155, 125),
		["AnchorPoint"] = Vector2.new(1, 1),
		["Position"] = UDim2.new(1, -15, 1, -75),
		["BackgroundTransparency"] = 1,
		["Visible"] = false,
		["ZIndex"] = 40
	}
	function Functions:MobileButton(text, x, y)
		local Button = HW_Main.new("TextButton", MobileFly){
			["Size"] = UDim2.fromOffset(65, 48),
			["Position"] = UDim2.fromOffset(x, y),
			["Text"] = text,
			["TextColor3"] = Color3.new(1, 1, 1),
			["TextSize"] = 18,
			["Font"] = Enum.Font.Code,
			["BackgroundColor3"] = Color3.new(0, 0, 0),
			["BackgroundTransparency"] = .25,
			["AutoButtonColor"] = true,
			["ZIndex"] = 41
		}; HW_Main.new("UICorner", Button){["CornerRadius"] = UDim.new(0, 8)}; return Button
	end
	local upButton: TextButton = Functions:MobileButton("▲", 80, 0)
	local downButton: TextButton = Functions:MobileButton("▼", 80, 55)
	local flyButton: TextButton = Functions:MobileButton("FLY", 5, 28)
	local function setUp(value)
		FlyVariables["up"] = value
	end
	local function setDown(value)
		FlyVariables["down"] =value
	end
	upButton.MouseButton1Down:Connect(function()
		setUp(true)
	end)
	upButton.MouseButton1Up:Connect(function()
		setUp(false)
	end)
	upButton.TouchLongPress:Connect(function(state)
		setUp(state == Enum.UserInputState.Begin)
	end)
	downButton.MouseButton1Down:Connect(function()
		setDown(true)
	end)
	downButton.MouseButton1Up:Connect(function()
		setDown(false)
	end)
	downButton.TouchLongPress:Connect(function(state)
		setDown(state == Enum.UserInputState.Begin)
	end)
	local function RunCommand(Command: string)
		local Args = {}; Command = tostring(Command or "")
		for Word in Command:gmatch("%S+") do
			table.insert(Args, Word)
		end; local CalculatedCommand = (Args[1] or ""):lower()
		if CalculatedCommand == prefix .. "fly" then
			FlyVariables["flySpeed"] = math.clamp(tonumber(Args[2]) or FlyVariables["flySpeed"], 1, 500); Functions:Flight(true)
			if FlyVariables["flying"] == true then
				MobileFly.Visible = false; flyButton.Text = "OFF"
			end
		elseif CalculatedCommand == prefix .. "flyspeed" then FlyVariables["flySpeed"] = math.clamp(Args[2] or FlyVariables["flySpeed"], 1, 500)
		elseif CalculatedCommand == prefix .. "unfly" then Functions:Flight(false); MobileFly.Visible = false; flyButton.Text = "FLY"
		elseif CalculatedCommand == prefix .. "tp" then Variables["My_"]["Character"]:FindFirstChild("HumanoidRootPart" :: Part).CFrame = Functions.getPlayer(Args[2]).Character:FindFirstChild("HumanoidRootPart" :: Part).CFrame * CFrame.new(0, 0, -3)
		elseif CalculatedCommand == prefix .. "view" or CalculatedCommand == prefix .. "spectate" then workspace.CurrentCamera.CameraSubject = Functions.getPlayer(Args[2]).Character:FindFirstChildOfClass("Humanoid")
		elseif CalculatedCommand == prefix .. "unview" or CalculatedCommand == prefix .. "unv" or CalculatedCommand == "unspectate" or CalculatedCommand == prefix .. "unspec" then workspace.CurrentCamera.CameraSubject = Variables["My_"]["Character"]:FindFirstChildOfClass("Humanoid")
		elseif Command == prefix .. "rejoin" or Command == prefix .. "rj" then
			local function missing(t, f, fallback)
				if type(f) == t then
					return f
				end; return fallback
			end; queueteleport = missing("function", queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport))
			queueteleport([[loadstring(game:HttpGet("https://raw.githubusercontent.com/TrickyOS/Ron-s-Admin-Panel/refs/heads/main/source/main.lua"))]])
		end
	end; CommandBox.FocusLost:Connect(RunCommand(CommandBox.Text))
end; Create_GUI()
