--[[

Aseprite script to export all layers as sprite sheets,
one file per layer per tag.

]]

local spr = app.activeSprite

if not spr then
   return print('No active sprite')
end

local path,title = spr.filename:match("^(.+[/\\])(.-).([^.]*)$")

local tags = { "idle", "walk" }

for i,layer in ipairs(spr.layers) do
   -- Ignore layers starting with "xxx":
   if layer.name:find("^" .. "xxx") then
      goto continue
   end

   for _, tag in ipairs(tags) do
      local fn = path .. title .. '-' .. tag .. '-' .. layer.name

      app.command.ExportSpriteSheet{
         ui=false,
         recent=false,
         askOverwrite=false,
         type=SpriteSheetType.HORIZONTAL,
         textureFilename=fn .. '.png',
         layer=layer.name,
         tag=tag,
      }
   end

   ::continue::
end
