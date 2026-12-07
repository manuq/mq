--[[

Aseprite script to make all layers with a given prefix visible.

]]

local spr = app.activeSprite

if not spr then
   return print('No active sprite')
end

local dlg = Dialog("Show Layers by Prefix")
dlg:entry{ id="prefix", label="Layer prefix:", text="" }
dlg:button{ id="ok", text="Show" }
dlg:button{ id="cancel", text="Cancel" }
dlg:show()

if not dlg.data.ok then return end

local prefix = dlg.data.prefix
if prefix == "" then
   return app.alert("No prefix entered.")
end

local function show_layers(layers, prefix)
   local count = 0
   for _, layer in ipairs(layers) do
      if layer.isGroup then
         count = count + show_layers(layer.layers, prefix)
      end
      if layer.name:find("^" .. prefix) then
         layer.isVisible = true
         count = count + 1
      end
   end
   return count
end

app.transaction("Show layers by prefix", function()
   local count = show_layers(spr.layers, prefix)
   if count == 0 then
      app.alert('No layers found with prefix "' .. prefix .. '"')
   end
end)

app.refresh()
