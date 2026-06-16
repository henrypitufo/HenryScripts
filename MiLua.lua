script_name("TouchCmd PRO")
script_author("Henry_Traxx")

local imgui = require 'mimgui'
local encoding = require 'encoding'
local inicfg = require 'inicfg'
local ffi = require 'ffi'

encoding.default = "UTF-8"
local u8 = encoding.UTF8

--------------------------------------------------
-- CONFIG
--------------------------------------------------
local config = inicfg.load({
    main = {
        width = 80,
        height = 80,
        alpha = 0.8,
        total = 1
    },
    colors = {
        bg = {0.1, 0.3, 0.8, 0.8},
        text = {1, 1, 1, 1}
    }
}, "touchcmd")

--------------------------------------------------
-- VARIABLES
--------------------------------------------------
local width = imgui.new.float(config.main.width or 80)
local height = imgui.new.float(config.main.height or 80)
local alpha = imgui.new.float(config.main.alpha)
local totalButtons = config.main.total

local btnText, btnCmd = {}, {}
local btnX, btnY = {}, {}
local btnEnabled = {}

for i = 1, 50 do
    local data = config["btn"..i] or {}

    btnText[i] = imgui.new.char[64](data.text or "")
    btnCmd[i]  = imgui.new.char[64](data.cmd or "")

    btnX[i] = imgui.new.float(data.x or 300)
    btnY[i] = imgui.new.float(data.y or 900)
    btnEnabled[i] = imgui.new.bool(data.enabled ~= false)
end

--------------------------------------------------
-- COLORES FIX
--------------------------------------------------
function fixColor(c)
    if type(c) == "table" then
        return imgui.new.float[4](c)
    end

    local t = {}
    for num in tostring(c):gmatch("[%d%.]+") do
        table.insert(t, tonumber(num))
    end

    return imgui.new.float[4]({
        t[1] or 0.1,
        t[2] or 0.3,
        t[3] or 0.8,
        t[4] or 0.8
    })
end

local bgColor = fixColor(config.colors.bg)
local textColor = fixColor(config.colors.text)

local menu = imgui.new.bool(false)
local tab = 0
local currentButton = 1

--------------------------------------------------
-- GUARDAR
--------------------------------------------------
function saveConfig()
    local newConfig = {
        main = {
            width = width[0],
            height = height[0],
            alpha = alpha[0],
            total = totalButtons
        },
        colors = {
    bg = string.format("%.3f,%.3f,%.3f,%.3f",
        bgColor[0], bgColor[1], bgColor[2], bgColor[3]),

    text = string.format("%.3f,%.3f,%.3f,%.3f",
        textColor[0], textColor[1], textColor[2], textColor[3])
}
    }

    for i = 1, totalButtons do
        newConfig["btn"..i] = {
            text = ffi.string(btnText[i]),
            cmd  = ffi.string(btnCmd[i]),
            x = btnX[i][0],
            y = btnY[i][0],
           enabled = btnEnabled[i][0]
        }
    end

    inicfg.save(newConfig, "touchcmd")
    sampAddChatMessage("[TouchCmd] Config guardada ✔", -1)
end

--------------------------------------------------
-- BORRAR BOTÓN
--------------------------------------------------
function removeButton(id)
    if totalButtons > 1 then
        for i = id, totalButtons - 1 do
            btnText[i] = btnText[i+1]
            btnCmd[i] = btnCmd[i+1]
            btnX[i] = btnX[i+1]
            btnY[i] = btnY[i+1]
            btnEnabled[i] = btnEnabled[i+1]
        end
        totalButtons = totalButtons - 1
if currentButton > totalButtons then
    currentButton = totalButtons
end
         
    end
end

--------------------------------------------------
-- MAIN
--------------------------------------------------
function main()
    while not isSampAvailable() do wait(100) end

    sampRegisterChatCommand("tcmd", function()
        menu[0] = not menu[0]
    end)
end

--------------------------------------------------
-- INIT
--------------------------------------------------
imgui.OnInitialize(function()
    imgui.GetIO().IniFilename = nil
end)

--------------------------------------------------
-- BOTONES EN PANTALLA
--------------------------------------------------
imgui.OnFrame(function() return true end, function()

    for i = 1, totalButtons do

    if btnEnabled[i][0] then

        imgui.SetNextWindowPos(imgui.ImVec2(btnX[i][0], btnY[i][0]))
        imgui.SetNextWindowBgAlpha(alpha[0])

        imgui.Begin("btn"..i, nil,
            imgui.WindowFlags.NoTitleBar +
            imgui.WindowFlags.NoResize +
            imgui.WindowFlags.AlwaysAutoResize +
            imgui.WindowFlags.NoMove
        )

        imgui.PushStyleColor(imgui.Col.Button,
            imgui.ImVec4(bgColor[0], bgColor[1], bgColor[2], alpha[0]))

        imgui.PushStyleColor(imgui.Col.Text,
            imgui.ImVec4(textColor[0], textColor[1], textColor[2], 1))

        if imgui.Button(
            u8:decode(ffi.string(btnText[i])),
            imgui.ImVec2(width[0], height[0])
        ) then

            local cmd = ffi.string(btnCmd[i])

            if cmd ~= "" then
                sampProcessChatInput(cmd)
            end
        end

        imgui.PopStyleColor(2)
        imgui.End()

    end

end
end)

--------------------------------------------------
-- MENÚ
--------------------------------------------------
imgui.OnFrame(function() return menu[0] end, function()

    imgui.SetNextWindowSize(imgui.ImVec2(1050, 670), imgui.Cond.FirstUseEver)
    imgui.Begin(u8"TouchCmd PRO by Henry_Traxx", menu, imgui.WindowFlags.NoResize)

    -- TABS
    if imgui.Button("General", imgui.ImVec2(120,40)) then tab = 0 end
    imgui.SameLine()
    if imgui.Button("Botones", imgui.ImVec2(120,40)) then tab = 1 end
    imgui.SameLine()
    if imgui.Button("Colores", imgui.ImVec2(120,40)) then tab = 2 end

    imgui.Separator()

    --------------------------------------------------
    if tab == 0 then

        imgui.Text("Ancho")
        imgui.SliderFloat("##width", width, 40, 200)

        imgui.Text("Alto")
        imgui.SliderFloat("##height", height, 40, 200)

        imgui.Text("Opacidad")
        imgui.SliderFloat("##alpha", alpha, 0, 1)

        imgui.Spacing()

        if imgui.Button("Guardar config", imgui.ImVec2(200,50)) then
            saveConfig()
        end

    --------------------------------------------------
    elseif tab == 1 then

        imgui.Text("Cantidad")
        if imgui.Button("-", imgui.ImVec2(50,40)) then
    if totalButtons > 1 then
        totalButtons = totalButtons - 1

        if currentButton > totalButtons then
            currentButton = totalButtons
        end
    end
end
        imgui.SameLine()
        if imgui.Button("+", imgui.ImVec2(50,40)) then
    totalButtons = totalButtons + 1

    btnText[totalButtons] = imgui.new.char[64]("")
    btnCmd[totalButtons] = imgui.new.char[64]("")
    btnX[totalButtons] = imgui.new.float(300)
    btnY[totalButtons] = imgui.new.float(900)
    btnEnabled[totalButtons] = imgui.new.bool(true)
end

        imgui.Spacing()

for i = 1, totalButtons do

    local nombre = tostring(i)

    if not btnEnabled[i][0] then
        nombre = nombre .. " OFF"
    end

    if imgui.Button(nombre, imgui.ImVec2(100,40)) then
        currentButton = i
    end

    -- 8 botones por fila
    if i % 8 ~= 0 and i < totalButtons then
        imgui.SameLine()
    end
end

        imgui.NewLine()

        imgui.InputText("Texto", btnText[currentButton], 64)
        imgui.InputText("Comando", btnCmd[currentButton], 64)

        imgui.Text("Posicion")
        imgui.SliderFloat("X", btnX[currentButton], 0, 2000)
        imgui.SliderFloat("Y", btnY[currentButton], 0, 2000)
        imgui.Checkbox("Activado", btnEnabled[currentButton])

        if imgui.Button("Eliminar", imgui.ImVec2(150,40)) then
            removeButton(currentButton)
        end

    --------------------------------------------------
    elseif tab == 2 then

        imgui.Text("Color fondo")
        imgui.ColorEdit4("##bg", bgColor)

        imgui.Text("Color texto")
        imgui.ColorEdit4("##text", textColor)

    end

    imgui.End()
end)
