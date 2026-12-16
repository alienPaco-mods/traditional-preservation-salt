-- Traditional Preservation (Salt & Lime): records the weather into soap's ledgers: lye's settling
-- (TraditionalPreservationSaltLye), so limed Potash Liquor settles by the place it stands in, as TP Core's Milk of Lime
-- does (its LimeWorld), and the bars' curing on the Drying Frame, which minds the damp and the rain too
-- (TraditionalPreservationSaltCuring).
if isClient() then return end

require "TraditionalPreservationSaltLye"
require "TraditionalPreservationSaltCuring"
local Weather = require "TraditionalPreservationCore/Weather"
local S = TraditionalPreservationSalt

Weather.onReading(function(now, climate)
    S.recordLyeWeather(now, climate:getTemperature())
    S.recordSoapWeather(now, climate:getTemperature(), climate:getHumidity(),
        climate:getPrecipitationIntensity() > 0 and not climate:getPrecipitationIsSnow())
end)
