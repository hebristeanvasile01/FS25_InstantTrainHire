InstantTrainHire = {}

function InstantTrainHire.stopTrain(self)
    local spec = self.spec_trainSystem
    spec.splinePositionSpeed = 0
    spec.splinePositionSpeedReal = 0
    for _, vehicle in ipairs(spec.railroadVehicles) do
        local loco = vehicle.spec_locomotive
        if loco ~= nil then
            for key, value in pairs(loco) do
                if type(value) == "number" and type(key) == "string" and string.find(string.lower(key), "speed", 1, true) ~= nil then
                    loco[key] = 0
                end
            end
            if vehicle.setLocomotiveState ~= nil and Locomotive ~= nil and Locomotive.STATE_MANUAL_TRAVEL_INACTIVE ~= nil then
                vehicle:setLocomotiveState(Locomotive.STATE_MANUAL_TRAVEL_INACTIVE)
            end
        end
        if vehicle.setSplineSpeed ~= nil then
            vehicle:setSplineSpeed(0, 0)
        end
    end
end

function InstantTrainHire.afterRent(self, farmId, position, noEventSend)
    if not self.isServer then
        return
    end
    local spec = self.spec_trainSystem
    if spec == nil or spec.rootLocomotive == nil or not spec.isRented then
        return
    end
    if type(position) == "number" then
        self:updateTrainPositionByLocomotiveSplinePosition(position)
        InstantTrainHire.stopTrain(self)
        self:raiseDirtyFlags(spec.dirtyFlag)
    end
end

if PlaceableTrainSystem ~= nil and PlaceableTrainSystem.rentRailroad ~= nil then
    PlaceableTrainSystem.rentRailroad = Utils.appendedFunction(PlaceableTrainSystem.rentRailroad, InstantTrainHire.afterRent)
end
