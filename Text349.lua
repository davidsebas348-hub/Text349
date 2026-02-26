repeat task.wait() until game:IsLoaded()

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

-- =========================
-- TOGGLE REAL
-- =========================
if _G.TrapFollowSystem then
	
	_G.TrapFollowSystem.Enabled = false
	
	for _, conn in pairs(_G.TrapFollowSystem.Connections) do
		conn:Disconnect()
	end
	
	_G.TrapFollowSystem = nil
	
	return
end

-- =========================
-- CREAR SISTEMA
-- =========================
_G.TrapFollowSystem = {
	Enabled = true,
	Connections = {}
}

local guard = Workspace:WaitForChild("Guard")

-- Detectar parte del pecho automáticamente
local function getChest()
	return guard:FindFirstChild("UpperTorso")
		or guard:FindFirstChild("Torso")
		or guard:FindFirstChild("HumanoidRootPart")
end

local function makeTrapFollowChest(trap)
	if not trap:IsA("Model") then return end
	
	local chest = getChest()
	if not chest then return end

	if not trap.PrimaryPart then
		local hitbox = trap:FindFirstChild("HitBox")
		if hitbox and hitbox:IsA("BasePart") then
			trap.PrimaryPart = hitbox
		else
			return
		end
	end

	local heartbeatConn
	heartbeatConn = RunService.Heartbeat:Connect(function()
		if not _G.TrapFollowSystem or not _G.TrapFollowSystem.Enabled then
			heartbeatConn:Disconnect()
			return
		end
		
		if trap.Parent and chest.Parent then
			trap:SetPrimaryPartCFrame(chest.CFrame)
		end
	end)

	table.insert(_G.TrapFollowSystem.Connections, heartbeatConn)
end

-- Detectar nuevos TrapModel
local workspaceConn = Workspace.ChildAdded:Connect(function(obj)
	if not _G.TrapFollowSystem or not _G.TrapFollowSystem.Enabled then return end
	
	if obj.Name == "TrapModel" and obj:IsA("Model") then
		makeTrapFollowChest(obj)
	end
end)

table.insert(_G.TrapFollowSystem.Connections, workspaceConn)

-- Aplicar a los existentes
for _, obj in ipairs(Workspace:GetChildren()) do
	if obj.Name == "TrapModel" and obj:IsA("Model") then
		makeTrapFollowChest(obj)
	end
end
