--[[

Aseprite script to make every layer with the _001 suffix visible, and hide
every other layer.

Run it before saving a file with layer variants, like the Threadbare
threadling.aseprite, so the layers visibility is always the same when saved,
and the file doesn't get a binary diff only because of it.

The suffix can be followed by more dot-separated parts, like the offsets in
body_001.dx_-4.dy_-16. A group is visible if any layer inside it is visible.

]]

local spr = app.activeSprite

if not spr then
   return print('No active sprite')
end

local function has_001_suffix(name)
   return name:find("_001$") ~= nil or name:find("_001%.") ~= nil
end

-- Set the visibility of the layers, and return if any of them is visible.
local function set_visibility(layers)
   local any_visible = false
   for _, layer in ipairs(layers) do
      local visible
      if layer.isGroup then
         visible = set_visibility(layer.layers)
      else
         visible = has_001_suffix(layer.name)
      end
      layer.isVisible = visible
      any_visible = any_visible or visible
   end
   return any_visible
end

app.transaction("Show only _001 layers", function()
   if not set_visibility(spr.layers) then
      app.alert("No layers found with the _001 suffix.")
   end
end)

app.refresh()
