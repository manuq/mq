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

-- Whether the layer has any cel in the frames of the tag with that name.
local function has_cels_in_tag(layer, tag_name)
   for _, tag in ipairs(spr.tags) do
      if tag.name == tag_name then
         for frame = tag.fromFrame.frameNumber, tag.toFrame.frameNumber do
            if layer:cel(frame) then
               return true
            end
         end
      end
   end
   return false
end

for i,layer in ipairs(spr.layers) do
   -- Ignore layers starting with "xxx":
   if layer.name:find("^" .. "xxx") then
      goto continue
   end

   for _, tag in ipairs(tags) do
      -- Skip tags without cels in this layer, which would export an empty sheet.
      if not has_cels_in_tag(layer, tag) then
         goto next_tag
      end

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

      ::next_tag::
   end

   ::continue::
end
