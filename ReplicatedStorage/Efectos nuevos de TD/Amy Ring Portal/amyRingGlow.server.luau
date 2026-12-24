 local ring = script.Parent
local light = ring:FindFirstChild("light")
local attachment = ring:FindFirstChild("attachment")
local sparkles = attachment and attachment:FindFirstChild("sparkles")

-- Also change the ring body color (MeshPart.Color)
local isMeshPart = ring:IsA("BasePart")

-- Amy Rose pink palette for smooth cycling
local pinkColors = {
    Color3.fromRGB(255, 20, 147),   -- Hot pink (signature)
    Color3.fromRGB(255, 105, 180),  -- Soft pink
    Color3.fromRGB(255, 150, 200),  -- Light rose
    Color3.fromRGB(255, 80, 160),   -- Deep rose
    Color3.fromRGB(255, 182, 220),  -- Pastel pink
    Color3.fromRGB(255, 50, 130),   -- Vibrant pink
}

local currentIndex = 1
local nextIndex = 2
local transitionTime = 2.5  -- seconds per transition
local holdTime = 1.5       -- seconds to hold each color

-- Lerp helper
local function lerpColor(a, b, t)
    return Color3.new(
        a.R + (b.R - a.R) * t,
        a.G + (b.G - a.G) * t,
        a.B + (b.B - a.B) * t
    )
end

-- Smooth pulse for brightness (breathing effect)
local function getPulseBrightness(time)
    return 2.5 + math.sin(time * 1.8) * 1.5  -- oscillates between 1 and 4
end

while true do
    local currentColor = pinkColors[currentIndex]
    local targetColor = pinkColors[nextIndex]

    -- Hold current color
    if isMeshPart then
        ring.Color = currentColor
    end
    if light then
        light.Color = currentColor
        light.Brightness = getPulseBrightness(tick())
    end
    if sparkles then
        sparkles.Color = ColorSequence.new(currentColor)
    end

    task.wait(holdTime)

    -- Smooth transition to next color
    local elapsed = 0
    while elapsed < transitionTime do
        local t = elapsed / transitionTime
        -- Smooth easing (ease in-out)
        t = t * t * (3 - 2 * t)

        local lerpedColor = lerpColor(currentColor, targetColor, t)

        if isMeshPart then
            ring.Color = lerpedColor
        end
        if light then
            light.Color = lerpedColor
            light.Brightness = getPulseBrightness(tick())
        end
        if sparkles then
            sparkles.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, lerpedColor),
                ColorSequenceKeypoint.new(0.5, Color3.new(
                    math.min(1, lerpedColor.R + 0.1),
                    math.min(1, lerpedColor.G + 0.05),
                    math.min(1, lerpedColor.B + 0.08)
                )),
                ColorSequenceKeypoint.new(1, lerpedColor)
            })
        end

        elapsed += task.wait(0.05)
    end

    -- Move to next color in cycle
    currentIndex = nextIndex
    nextIndex = (nextIndex % #pinkColors) + 1
end