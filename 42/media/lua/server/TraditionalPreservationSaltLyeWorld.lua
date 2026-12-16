-- Traditional Preservation (Salt & Lime): records the weather into lye's settling ledger (TraditionalPreservationSaltLye),
-- so limed Potash Liquor settles by the place it stands in, as TP Core's Milk of Lime does (its LimeWorld).
if isClient() then return end

require "TraditionalPreservationSaltLye"
local Weather = require "TraditionalPreservationCore/Weather"
local S = TraditionalPreservationSalt

Weather.onReading(function(now, climate)
    S.recordLyeWeather(now, climate:getTemperature())
end)
