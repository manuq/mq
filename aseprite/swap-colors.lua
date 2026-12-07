--[[

Aseprite script to swap two colors across all layers and cels.

]]

local spr = app.activeSprite

if not spr then
   return print('No active sprite')
end

local dlg = Dialog("Swap Colors")
dlg:color{ id="colorA", label="Color A:", color=app.fgColor }
dlg:color{ id="colorB", label="Color B:", color=app.bgColor }
dlg:button{ id="ok", text="Swap" }
dlg:button{ id="cancel", text="Cancel" }
dlg:show()

if not dlg.data.ok then return end

local colorA = dlg.data.colorA
local colorB = dlg.data.colorB

if colorA == colorB then
   return app.alert("Both colors are the same, nothing to swap.")
end

local pixelA, pixelB

if spr.colorMode == ColorMode.RGB then
   pixelA = app.pixelColor.rgba(colorA.red, colorA.green, colorA.blue, colorA.alpha)
   pixelB = app.pixelColor.rgba(colorB.red, colorB.green, colorB.blue, colorB.alpha)
elseif spr.colorMode == ColorMode.GRAY then
   pixelA = app.pixelColor.graya(colorA.gray, colorA.alpha)
   pixelB = app.pixelColor.graya(colorB.gray, colorB.alpha)
elseif spr.colorMode == ColorMode.INDEXED then
   -- For indexed mode, find palette indices
   local pal = spr.palettes[1]
   local idxA, idxB = nil, nil
   for i = 0, #pal - 1 do
      local c = pal:getColor(i)
      if c.red == colorA.red and c.green == colorA.green and c.blue == colorA.blue and c.alpha == colorA.alpha then
         idxA = i
      end
      if c.red == colorB.red and c.green == colorB.green and c.blue == colorB.blue and c.alpha == colorB.alpha then
         idxB = i
      end
   end
   if not idxA or not idxB then
      return app.alert("One or both colors not found in the palette.")
   end
   pixelA = idxA
   pixelB = idxB
end

local function swap_in_cel(cel)
   local img = cel.image:clone()
   local changed = false
   for pixel in img:pixels() do
      if pixel() == pixelA then
         pixel(pixelB)
         changed = true
      elseif pixel() == pixelB then
         pixel(pixelA)
         changed = true
      end
   end
   if changed then
      cel.image = img
   end
end

local function process_layers(layers)
   for _, layer in ipairs(layers) do
      if layer.isGroup then
         process_layers(layer.layers)
      elseif layer.isImage then
         for _, cel in ipairs(layer.cels) do
            swap_in_cel(cel)
         end
      end
   end
end

app.transaction("Swap colors", function()
   process_layers(spr.layers)
end)

app.refresh()
app.alert("Swapped colors successfully.")
