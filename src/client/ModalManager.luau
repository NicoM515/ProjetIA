--!strict
-- Centralized Anti-Superposition, Click-Outside-to-Close & ESC Shortcut Modal Manager

local UserInputService = game:GetService("UserInputService")
local AudioFeedback = require(script.Parent.AudioFeedback)

local ModalManager = {}

local registry: { [string]: () -> () } = {}
local activeId: string? = nil
local activeNavTab: string? = nil
local listeners: { (string?, string?) -> () } = {}
local inputBound = false

local function emitState()
	for _, cb in listeners do
		cb(activeId, activeNavTab)
	end
end

function ModalManager.onStateChanged(cb: (activeId: string?, activeNavTab: string?) -> ())
	table.insert(listeners, cb)
end

function ModalManager.setActiveNavTab(tab: string?)
	activeNavTab = tab
	emitState()
end

function ModalManager.register(id: string, closeFn: () -> ())
	registry[id] = closeFn
	if not inputBound then
		inputBound = true
		UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if gameProcessed then
				return
			end
			if input.KeyCode == Enum.KeyCode.Escape and not UserInputService:GetFocusedTextBox() then
				ModalManager.closeAll()
			end
		end)
	end
end

function ModalManager.openExclusive(id: string)
	activeId = id
	activeNavTab = nil
	for k, fn in registry do
		if k ~= id then
			fn()
		end
	end
	emitState()
end

function ModalManager.notifyClosed(id: string)
	if activeId == id then
		activeId = nil
		activeNavTab = nil
		emitState()
	end
end

function ModalManager.isAnyOpen(): boolean
	return activeId ~= nil
end

function ModalManager.closeAll()
	activeId = nil
	activeNavTab = nil
	for _, fn in registry do
		fn()
	end
	emitState()
end

function ModalManager.makeDismissBackdrop(
	parent: Instance,
	name: string,
	zIndex: number,
	bgColor: Color3,
	transparency: number,
	onClose: () -> ()
): Frame
	local backdrop = Instance.new("Frame")
	backdrop.Name = name
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = bgColor
	backdrop.BackgroundTransparency = transparency
	backdrop.Active = true
	backdrop.Visible = false
	backdrop.ZIndex = zIndex
	backdrop.Parent = parent

	local dismissBtn = Instance.new("TextButton")
	dismissBtn.Name = "DismissArea"
	dismissBtn.Size = UDim2.fromScale(1, 1)
	dismissBtn.BackgroundTransparency = 1
	dismissBtn.Text = ""
	dismissBtn.AutoButtonColor = false
	dismissBtn.ZIndex = zIndex
	dismissBtn.Parent = backdrop
	dismissBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		onClose()
	end)

	return backdrop
end

return ModalManager
