-- LocalScript em StarterPlayerScripts, com o ModuleScript PapoiUI ao lado.
local player = game:GetService("Players").LocalPlayer
local Papoi = require(script.Parent:WaitForChild("PapoiUI"))
local ui = Papoi.new({title = "papoi.lol", status = "Prévia da interface"})
local home = ui:Tab("Início", "home")
local display = ui:Tab("Aparência", "settings")

local user = home:group("Jogador")
user:profile(player.DisplayName, "@" .. player.Name, player.UserId)
local screen = home:group("Tela")
screen:metric("Escala efetiva", function()
    return math.floor(ui.ScaleObj.Scale * 100 + 0.5) .. "%"
end)
screen:metric("Colunas", function() return ui.Single and 1 or 2 end)
ui:Connect(ui.Root:GetPropertyChangedSignal("Size"), function()
    ui:Refresh(true)
end)
home:performance()
local tools = home:group("Janela")
tools:buttonRow({
    {label = "Aparência", primary = true, onClick = function() display:select() end},
    {label = "Minimizar", onClick = function() ui:SetVisible(false) end},
})
local colors = display:group("Tema")
colors:themes({"Papoi","Claro","Carvao","Mar","Areia","Sakura"},
    function() return ui.ThemeName end,
    function(key) ui:SetTheme(key) end)
local motion = display:group("Movimento e tamanho")
motion:toggle("Reduzir movimento", function() return ui.ReducedMotion end,
    function(value) ui:SetReducedMotion(value) end)
local scale = 1
motion:slider("Escala", 0.8, 1.2, 0.05,
    function() return scale end,
    function(value) scale = value end,
    {format = function(v) return string.format("%.0f%%", v * 100) end,
     onRelease = function() ui:SetScale(scale) ui:Refresh(true) end})
motion:buttonRow({{label = "Centralizar", onClick = function() ui:Align("center") end}})
